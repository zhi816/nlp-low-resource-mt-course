"""翻譯評估指標與錯誤報告。"""

from __future__ import annotations

from collections.abc import Sequence


def evaluate_translation(predictions: Sequence[str], references: Sequence[str]) -> dict[str, float]:
    if not predictions or len(predictions) != len(references):
        raise ValueError("預測與參考譯文必須非空且筆數相同。")
    try:
        import sacrebleu
    except ImportError as exc:
        raise RuntimeError("尚未安裝 sacrebleu，請執行 pip install -e .") from exc
    bleu = sacrebleu.corpus_bleu(list(predictions), [list(references)])
    chrf = sacrebleu.corpus_chrf(list(predictions), [list(references)])
    ter = sacrebleu.corpus_ter(list(predictions), [list(references)])
    exact = sum(p.strip() == r.strip() for p, r in zip(predictions, references, strict=True)) / len(predictions)
    return {"bleu": bleu.score, "chrf": chrf.score, "ter": ter.score, "exact_match": exact}


def error_rows(predictions: Sequence[str], references: Sequence[str]) -> list[dict[str, str | int]]:
    return [
        {"index": index, "prediction": prediction, "reference": reference}
        for index, (prediction, reference) in enumerate(zip(predictions, references, strict=True))
        if prediction.strip() != reference.strip()
    ]
