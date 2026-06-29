"""不安裝 CLI 時也能執行：python scripts/prepare_data.py"""

from low_resource_mt.cli import main

if __name__ == "__main__":
    main(["prepare"])

