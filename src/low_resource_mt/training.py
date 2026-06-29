"""使用 Seq2SeqTrainer 微調翻譯模型。"""

from __future__ import annotations

from pathlib import Path
from typing import Any

from .config import LanguagePairConfig


def load_parallel_dataset(config: LanguagePairConfig) -> Any:
    try:
        from datasets import load_dataset
    except ImportError as exc:
        raise RuntimeError("尚未安裝 datasets。") from exc
    if config.dataset_name == "local":
        files = {name: str(Path("data/processed") / f"{name}.tsv") for name in ("train", "validation", "test")}
        return load_dataset("csv", data_files=files, delimiter="\t")
    return load_dataset(config.dataset_name, config.dataset_config)


def train(config: LanguagePairConfig, *, smoke: bool = False) -> dict[str, Any]:
    """微調並儲存模型；smoke 模式只跑少量步驟，用來驗證管線。"""
    try:
        from transformers import (
            AutoModelForSeq2SeqLM,
            AutoTokenizer,
            DataCollatorForSeq2Seq,
            Seq2SeqTrainer,
            Seq2SeqTrainingArguments,
        )
    except ImportError as exc:
        raise RuntimeError("尚未安裝 Transformers 與 PyTorch。") from exc

    dataset = load_parallel_dataset(config)
    tokenizer = AutoTokenizer.from_pretrained(config.model_name)
    model = AutoModelForSeq2SeqLM.from_pretrained(config.model_name)

    def tokenize(batch: dict[str, list[Any]]) -> dict[str, Any]:
        # OPUS-100 使用 translation 字典；自備 TSV 則使用兩個獨立欄位。
        if "translation" in batch:
            sources = [item[config.source_column] for item in batch["translation"]]
            targets = [item[config.target_column] for item in batch["translation"]]
        else:
            sources = batch[config.source_column]
            targets = batch[config.target_column]
        return tokenizer(
            sources,
            text_target=targets,
            max_length=config.max_length,
            truncation=True,
        )

    tokenized = dataset.map(tokenize, batched=True, remove_columns=dataset["train"].column_names)
    max_steps = 5 if smoke else -1
    arguments = Seq2SeqTrainingArguments(
        output_dir=config.output_dir,
        learning_rate=2e-5,
        per_device_train_batch_size=2 if smoke else config.batch_size,
        per_device_eval_batch_size=2 if smoke else config.batch_size,
        num_train_epochs=config.epochs,
        max_steps=max_steps,
        eval_strategy="steps" if smoke else "epoch",
        save_strategy="no" if smoke else "epoch",
        predict_with_generate=True,
        fp16=False,
        report_to="none",
        seed=config.seed,
    )
    trainer = Seq2SeqTrainer(
        model=model,
        args=arguments,
        train_dataset=tokenized["train"].select(range(min(len(tokenized["train"]), config.max_samples))),
        eval_dataset=tokenized["validation"],
        data_collator=DataCollatorForSeq2Seq(tokenizer=tokenizer, model=model),
        processing_class=tokenizer,
    )
    result = trainer.train()
    trainer.save_model(config.output_dir)
    tokenizer.save_pretrained(config.output_dir)
    return dict(result.metrics)
