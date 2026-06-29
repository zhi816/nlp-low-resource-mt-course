# 從 Python 到低資源語言機器翻譯

這是一套給零基礎學習者的繁體中文專案教材。你會從 Python 語法開始，依序理解傳統 NLP、PyTorch、Seq2Seq、Attention、Transformer、子詞切分與多語模型，最後完成一個可設定語言對、可評估、可提供 API 與網頁介面的翻譯系統。

> 版本基線：2026-06-23；Python 3.12。直接依賴的查核版本記錄於 `requirements-2026-06-23.txt`，可重現安裝快照為 `requirements.lock`。教學選擇穩定相容組合，而不是盲目升級。

## 你會做出什麼

- 清理、去重與切分平行語料，並檢查資料洩漏。
- 建立 TF-IDF、Seq2Seq 與 Transformer 的知識階梯。
- 使用 OPUS-MT 或 NLLB 推論，並在 Colab 微調模型。
- 以 BLEU、chrF、TER 與人工檢查評估翻譯。
- 使用 `prepare`、`train`、`evaluate`、`translate`、`serve` 完成工程流程。
- 將模型包裝成 FastAPI `/health`、`/translate` 與 Gradio 介面。

## 建議學習路線

| 階段 | 章節 | 內容 | 建議時間 |
|---|---:|---|---:|
| Python 基礎 | 00–05 | 環境、語法、容器、函式、檔案、NumPy/pandas | 12–18 小時 |
| ML 與 NLP | 06–09 | 切分、洩漏、清理、TF-IDF、Embedding | 10–14 小時 |
| 深度學習 | 10–13 | PyTorch、Seq2Seq、Attention、Transformer、BPE | 16–24 小時 |
| 現代翻譯 | 14–17 | Hugging Face、低資源策略、評估、端到端實戰 | 18–30 小時 |
| 交付 | 18 | API、Gradio、測試、資料卡與模型卡 | 6–10 小時 |

每章 Notebook 都有目標、先備知識、核心概念、方法／參數字典、可執行範例、逐行說明、預期觀察、常見錯誤、深入練習與章末任務。逐行表格會解釋每個名稱、shape、回傳值與副作用；請依檔名順序學習，不建議直接跳到模型微調。

## Windows 安裝

1. 安裝 64 位元 Python 3.12，安裝時勾選「Add Python to PATH」。
2. 在專案根目錄開啟 PowerShell：

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -e ".[dev]"
jupyter lab
```

若 PowerShell 阻擋啟用腳本，可在目前視窗執行：

```powershell
Set-ExecutionPolicy -Scope Process Bypass
```

## 五個主要命令

```powershell
low-resource-mt prepare --input data/sample/en_sw.tsv --output data/processed
low-resource-mt translate "Where is the station?"
low-resource-mt train --smoke
low-resource-mt evaluate --predictions outputs/predictions.txt --references outputs/references.txt
low-resource-mt serve --host 127.0.0.1 --port 8000
```

`translate`、`train` 第一次執行會從 Hugging Face 下載模型。健康檢查不會下載模型：開啟 `http://127.0.0.1:8000/health`；互動 API 文件在 `/docs`。

## CPU 與 Colab

- `00`–`10` 章與資料處理、測試可使用 CPU。
- `train --smoke` 只驗證五個步驟，不代表模型品質。
- 真正微調建議使用 Colab GPU；依 [COLAB.md](COLAB.md) 操作。
- NLLB 600M 與 COMET 記憶體需求較高，是選修內容；主線使用較小的 OPUS-MT。

## 更換語言對

複製 `configs/language_pairs/template.yaml`，填入資料欄位、模型與語言代碼，再以 `--config` 指定。程式不會把 `en`、`sw` 寫死在資料與訓練流程內。使用台語、客語或族語資料前，請先確認資料授權、書寫系統、語言代碼及模型是否真的支援。

## 驗證

```powershell
pytest
python -m compileall src tests app
```

大型資料、權重、輸出與金鑰已由 `.gitignore` 排除。發布成果前，請完成 `docs/DATA_CARD.md` 與 `docs/MODEL_CARD.md`。

## 重要觀念

- BLEU 高不等於翻譯必然正確；低資源資料的代表性與標註品質通常比多跑幾輪更重要。
- 測試集不可拿來選模型，重複句不可跨資料切分。
- 回譯產生的是合成資料，必須保留來源並檢查污染。
- 語言不是單純代碼：方言、字形、領域與文化脈絡都會改變系統表現。
