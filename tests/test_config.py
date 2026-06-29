from pathlib import Path

from low_resource_mt.config import LanguagePairConfig


def test_load_config() -> None:
    config = LanguagePairConfig.from_yaml(Path("configs/language_pairs/en_sw.yaml"))
    assert config.source_lang == "en"
    assert config.target_lang == "sw"
    assert config.max_samples > 0

