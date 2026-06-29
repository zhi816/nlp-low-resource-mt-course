"""FastAPI 服務；健康檢查不觸發模型下載。"""

from __future__ import annotations

import os
from functools import lru_cache

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field

from .config import LanguagePairConfig
from .translator import Translator

DEFAULT_CONFIG = os.getenv("MT_CONFIG", "configs/language_pairs/en_sw.yaml")


class TranslationRequest(BaseModel):
    text: str = Field(min_length=1, max_length=5000)
    source_lang: str = "en"
    target_lang: str = "sw"


class TranslationResponse(BaseModel):
    translation: str
    model: str
    elapsed_ms: float


@lru_cache(maxsize=1)
def get_translator() -> Translator:
    return Translator(LanguagePairConfig.from_yaml(DEFAULT_CONFIG))


def create_app() -> FastAPI:
    app = FastAPI(title="低資源語言翻譯 API", version="1.0.0")

    @app.get("/health")
    def health() -> dict[str, str | bool]:
        translator = get_translator()
        return {"status": "ok", "model": translator.model_name, "model_loaded": translator.loaded}

    @app.post("/translate", response_model=TranslationResponse)
    def translate(request: TranslationRequest) -> TranslationResponse:
        translator = get_translator()
        config = translator.config
        if (request.source_lang, request.target_lang) != (config.source_lang, config.target_lang):
            raise HTTPException(status_code=422, detail="目前設定不支援這組語言；請更換語言對設定檔。")
        try:
            result = translator.translate(request.text)
        except (ValueError, RuntimeError) as exc:
            raise HTTPException(status_code=400, detail=str(exc)) from exc
        return TranslationResponse(
            translation=result.translation,
            model=result.model,
            elapsed_ms=result.elapsed_ms,
        )

    return app


app = create_app()
