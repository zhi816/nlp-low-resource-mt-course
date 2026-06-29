from low_resource_mt.config import LanguagePairConfig
from low_resource_mt.translator import Translator


def test_translation_with_fake_pipeline() -> None:
    config = LanguagePairConfig.from_yaml("configs/language_pairs/en_sw.yaml")
    translator = Translator(config)
    translator._pipeline = lambda text, max_length: [{"translation_text": "Habari"}]
    result = translator.translate("Hello")
    assert result.translation == "Habari"
    assert result.model == config.model_name

