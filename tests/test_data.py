import pytest

from low_resource_mt.data import assert_no_leakage, clean_pairs, normalize_text, split_pairs


def test_unicode_and_whitespace() -> None:
    assert normalize_text("  繁體  中文\n測試 ") == "繁體 中文 測試"


def test_clean_deduplicates() -> None:
    assert clean_pairs([(" hi ", " habari "), ("hi", "habari"), ("", "x")]) == [("hi", "habari")]


def test_split_is_reproducible_and_disjoint() -> None:
    pairs = [(f"source {i}", f"target {i}") for i in range(30)]
    first = split_pairs(pairs, seed=42)
    second = split_pairs(pairs, seed=42)
    assert first == second
    assert_no_leakage(first)


def test_leakage_is_rejected() -> None:
    with pytest.raises(ValueError, match="資料洩漏"):
        assert_no_leakage({"train": [("a", "b")], "validation": [("a", "b")], "test": []})

