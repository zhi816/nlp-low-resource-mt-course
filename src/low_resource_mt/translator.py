"""延遲載入的 Hugging Face 翻譯器。"""

from __future__ import annotations

import time
from dataclasses import dataclass
from typing import Any

from .config import LanguagePairConfig


@dataclass(frozen=True, slots=True)
class TranslationResult:
    translation: str
    model: str
    elapsed_ms: float


class Translator:
    """直到第一次翻譯才載入權重，讓 API 健康檢查保持輕量。"""

    def __init__(self, config: LanguagePairConfig, model_name: str | None = None) -> None:
        self.config = config
        self.model_name = model_name or config.model_name
        self._pipeline: Any | None = None

    @property
    def loaded(self) -> bool:
        return self._pipeline is not None

    def load(self) -> None:
        if self.loaded:
            return
        try:
            from transformers import pipeline
        except ImportError as exc:
            raise RuntimeError("尚未安裝 Transformers，請先執行 pip install -e .") from exc
        try:
            self._pipeline = pipeline("translation", model=self.model_name, device=-1)
        except OSError as exc:
            raise RuntimeError(f"無法載入模型 {self.model_name}；請檢查網路、名稱與磁碟空間。") from exc

    def translate(self, text: str) -> TranslationResult:
        normalized = text.strip()
        if not normalized:
            raise ValueError("翻譯文字不可為空。")
        if len(normalized) > 5000:
            raise ValueError("文字過長；教學 API 單次最多接受 5000 個字元。")
        self.load()
        started = time.perf_counter()
        try:
            output = self._pipeline(normalized, max_length=self.config.max_length)
        except MemoryError as exc:
            raise RuntimeError("記憶體不足；請縮短文字、減少批次或改用 Colab GPU。") from exc
        elapsed = (time.perf_counter() - started) * 1000
        return TranslationResult(output[0]["translation_text"], self.model_name, round(elapsed, 2))

