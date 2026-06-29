"""只使用標準函式庫驗證教材結構、UTF-8 與 Python 語法。"""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REQUIRED_SECTIONS = ("## 學習目標", "## 程式逐行", "## 小練習", "## 常見錯誤")
TEXT_SUFFIXES = {".md", ".py", ".toml", ".yaml", ".txt", ".tsv", ".ipynb", ".ps1"}


def validate_utf8() -> list[str]:
    errors: list[str] = []
    for path in ROOT.rglob("*"):
        if not path.is_file() or ".tmp_python312" in path.parts or path.suffix not in TEXT_SUFFIXES:
            continue
        try:
            text = path.read_text(encoding="utf-8-sig")
        except UnicodeDecodeError as exc:
            errors.append(f"UTF-8 無法解碼：{path.relative_to(ROOT)}：{exc}")
            continue
        if "\ufffd" in text:
            errors.append(f"含 Unicode 替代字元：{path.relative_to(ROOT)}")
    return errors


def validate_notebooks() -> list[str]:
    errors: list[str] = []
    paths = sorted((ROOT / "notebooks").glob("*.ipynb"))
    if len(paths) != 19:
        errors.append(f"Notebook 應為 19 章，實際為 {len(paths)}")
    for expected, path in enumerate(paths):
        notebook = json.loads(path.read_text(encoding="utf-8"))
        if not path.name.startswith(f"{expected:02d}_"):
            errors.append(f"章節編號不連續：{path.name}")
        if notebook.get("nbformat") != 4:
            errors.append(f"nbformat 不是 4：{path.name}")
        cells = notebook.get("cells", [])
        if len(cells) < 8:
            errors.append(f"教學儲存格少於 8：{path.name}")
        elif cells[3].get("cell_type") != "markdown" or "|---" not in "".join(cells[3].get("source", [])):
            errors.append(f"第 4 格缺少方法／參數表格：{path.name}")
        markdown = "\n".join("".join(cell.get("source", [])) for cell in cells if cell.get("cell_type") == "markdown")
        for section in REQUIRED_SECTIONS:
            if section not in markdown:
                errors.append(f"缺少章節區塊 {section}：{path.name}")
        for cell_index, cell in enumerate(cells):
            if cell.get("cell_type") != "code":
                continue
            source = "".join(cell.get("source", []))
            try:
                compile(source, f"{path.name}:cell-{cell_index}", "exec")
            except SyntaxError as exc:
                errors.append(f"程式語法錯誤：{path.name} cell {cell_index}：{exc}")
    return errors


def validate_python_files() -> list[str]:
    errors: list[str] = []
    for folder in ("src", "tests", "app", "scripts"):
        for path in (ROOT / folder).rglob("*.py"):
            try:
                compile(path.read_text(encoding="utf-8"), str(path), "exec")
            except SyntaxError as exc:
                errors.append(f"Python 語法錯誤：{path.relative_to(ROOT)}：{exc}")
    return errors


def main() -> int:
    errors = validate_utf8() + validate_notebooks() + validate_python_files()
    if errors:
        print("教材驗證失敗：")
        for error in errors:
            print(f"- {error}")
        return 1
    print("教材驗證通過：19 章、必要教學區塊、UTF-8 與 Python 語法皆正常。")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
