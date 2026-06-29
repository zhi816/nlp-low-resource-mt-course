"""讀取與驗證語言對設定。"""

from dataclasses import dataclass
from pathlib import Path
from typing import Any

import yaml


@dataclass(frozen=True, slots=True)
class LanguagePairConfig:
    source_lang: str
    target_lang: str
    source_name: str
    target_name: str
    dataset_name: str
    dataset_config: str | None
    source_column: str
    target_column: str
    model_name: str
    nllb_model_name: str
    nllb_source_code: str
    nllb_target_code: str
    max_samples: int = 2000
    max_length: int = 128
    seed: int = 42
    batch_size: int = 8
    epochs: int = 1
    output_dir: str = "outputs/default"

    @classmethod
    def from_yaml(cls, path: str | Path) -> "LanguagePairConfig":
        config_path = Path(path)
        if not config_path.exists():
            raise FileNotFoundError(f"找不到設定檔：{config_path}")
        raw: dict[str, Any] = yaml.safe_load(config_path.read_text(encoding="utf-8")) or {}
        try:
            config = cls(**raw)
        except TypeError as exc:
            raise ValueError(f"設定欄位缺漏或名稱錯誤：{exc}") from exc
        config.validate()
        return config

    def validate(self) -> None:
        if not self.source_lang or not self.target_lang:
            raise ValueError("來源與目標語言代碼不可為空。")
        if self.source_lang == self.target_lang:
            raise ValueError("來源語言與目標語言不可相同。")
        if min(self.max_samples, self.max_length, self.batch_size, self.epochs) <= 0:
            raise ValueError("樣本數、長度、批次與訓練輪數必須大於 0。")

