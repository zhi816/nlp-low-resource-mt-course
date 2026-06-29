# Colab GPU 路線

1. 將專案上傳到自己的 Git 儲存庫或壓縮後上傳至 Colab。
2. 在「執行階段 → 變更執行階段類型」選擇 GPU。
3. 執行 `!nvidia-smi`，確認 GPU 可見。
4. 在專案根目錄執行 `!pip install -e .`。
5. 先跑 `!low-resource-mt train --smoke`，確認資料、模型與輸出路徑正常。
6. 再移除 `--smoke`。開始前調低 `max_samples`、`batch_size`，逐步增加，避免一次耗盡顯存。
7. 將 `outputs/` 複製到 Google Drive；Colab 執行階段中斷後，本機磁碟會消失。

免費 GPU 型號與可用時間會變動，因此教材不保證固定顯存。遇到 OOM 時依序縮短 `max_length`、降低 `batch_size`、減少樣本，最後才更換模型。

