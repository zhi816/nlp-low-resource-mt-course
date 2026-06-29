"""專案命令列入口。"""

from __future__ import annotations

import argparse
import json
from pathlib import Path

from .config import LanguagePairConfig
from .data import assert_no_leakage, load_tsv, save_splits, split_pairs
from .metrics import evaluate_translation
from .translator import Translator


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="低資源語言機器翻譯教學工具")
    parser.add_argument("--config", default="configs/language_pairs/en_sw.yaml", help="語言對 YAML 設定檔")
    commands = parser.add_subparsers(dest="command", required=True)
    prepare = commands.add_parser("prepare", help="清理並切分本地 TSV")
    prepare.add_argument("--input", default="data/sample/en_sw.tsv")
    prepare.add_argument("--output", default="data/processed")
    train_parser = commands.add_parser("train", help="微調模型")
    train_parser.add_argument("--smoke", action="store_true")
    translate = commands.add_parser("translate", help="翻譯單句")
    translate.add_argument("text")
    evaluate = commands.add_parser("evaluate", help="評估兩份逐行文字")
    evaluate.add_argument("--predictions", required=True)
    evaluate.add_argument("--references", required=True)
    serve = commands.add_parser("serve", help="啟動 FastAPI")
    serve.add_argument("--host", default="127.0.0.1")
    serve.add_argument("--port", type=int, default=8000)
    return parser


def main(argv: list[str] | None = None) -> None:
    args = build_parser().parse_args(argv)
    config = LanguagePairConfig.from_yaml(args.config)
    if args.command == "prepare":
        splits = split_pairs(load_tsv(args.input), seed=config.seed)
        assert_no_leakage(splits)
        save_splits(splits, args.output)
        print(json.dumps({name: len(rows) for name, rows in splits.items()}, ensure_ascii=False))
    elif args.command == "train":
        from .training import train
        print(json.dumps(train(config, smoke=args.smoke), ensure_ascii=False, indent=2))
    elif args.command == "translate":
        print(Translator(config).translate(args.text).translation)
    elif args.command == "evaluate":
        predictions = Path(args.predictions).read_text(encoding="utf-8").splitlines()
        references = Path(args.references).read_text(encoding="utf-8").splitlines()
        print(json.dumps(evaluate_translation(predictions, references), ensure_ascii=False, indent=2))
    elif args.command == "serve":
        import uvicorn
        uvicorn.run("low_resource_mt.api:app", host=args.host, port=args.port)


if __name__ == "__main__":
    main()

