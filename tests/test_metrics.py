import pytest

from low_resource_mt.metrics import evaluate_translation


def test_perfect_translation() -> None:
    result = evaluate_translation(["Habari dunia"], ["Habari dunia"])
    assert result["chrf"] == pytest.approx(100.0)
    assert result["exact_match"] == 1.0


def test_length_mismatch() -> None:
    with pytest.raises(ValueError):
        evaluate_translation(["a"], ["a", "b"])

