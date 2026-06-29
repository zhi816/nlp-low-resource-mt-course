"""平行語料的清理、驗證與切分。"""

from __future__ import annotations

import csv
import random
import re
import unicodedata
from pathlib import Path
from typing import Iterable

Pair = tuple[str, str]


def normalize_text(text: str) -> str:
    """統一 Unicode 與空白；保留語言本身的標點及大小寫。"""
    text = unicodedata.normalize("NFC", str(text))
    return re.sub(r"\s+", " ", text).strip()


def clean_pairs(rows: Iterable[Pair], *, max_chars: int = 500) -> list[Pair]:
    cleaned: list[Pair] = []
    seen: set[Pair] = set()
    for source, target in rows:
        pair = (normalize_text(source), normalize_text(target))
        if not all(pair) or max(map(len, pair)) > max_chars or pair in seen:
            continue
        seen.add(pair)
        cleaned.append(pair)
    return cleaned


def load_tsv(path: str | Path) -> list[Pair]:
    with Path(path).open("r", encoding="utf-8", newline="") as handle:
        reader = csv.DictReader(handle, delimiter="\t")
        required = {"source", "target"}
        if not reader.fieldnames or not required.issubset(reader.fieldnames):
            raise ValueError("TSV 必須包含 source 與 target 欄位。")
        return clean_pairs((row["source"], row["target"]) for row in reader)


def split_pairs(
    pairs: Iterable[Pair], *, seed: int = 42, train_ratio: float = 0.8, valid_ratio: float = 0.1
) -> dict[str, list[Pair]]:
    values = list(pairs)
    if len(values) < 3:
        raise ValueError("至少需要 3 組平行句才能切分資料。")
    if train_ratio <= 0 or valid_ratio <= 0 or train_ratio + valid_ratio >= 1:
        raise ValueError("切分比例不合法。")
    random.Random(seed).shuffle(values)
    train_end = max(1, int(len(values) * train_ratio))
    valid_end = max(train_end + 1, int(len(values) * (train_ratio + valid_ratio)))
    return {"train": values[:train_end], "validation": values[train_end:valid_end], "test": values[valid_end:]}


def save_splits(splits: dict[str, list[Pair]], output_dir: str | Path) -> None:
    root = Path(output_dir)
    root.mkdir(parents=True, exist_ok=True)
    for name, rows in splits.items():
        with (root / f"{name}.tsv").open("w", encoding="utf-8", newline="") as handle:
            writer = csv.writer(handle, delimiter="\t")
            writer.writerow(["source", "target"])
            writer.writerows(rows)


def assert_no_leakage(splits: dict[str, list[Pair]]) -> None:
    groups = {name: set(rows) for name, rows in splits.items()}
    names = list(groups)
    for index, left in enumerate(names):
        for right in names[index + 1 :]:
            overlap = groups[left] & groups[right]
            if overlap:
                raise ValueError(f"資料洩漏：{left} 與 {right} 有 {len(overlap)} 筆重複。")

