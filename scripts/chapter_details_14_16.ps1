# 回傳第 14–16 章的深化內容。
@{
  '14' = @{
    Prerequisites = @'
## 模型、Tokenizer 與語言代碼必須成套

預訓練翻譯系統至少包含 model weights、architecture config、tokenizer model、special tokens 與 generation config。OPUS-MT 通常是一個固定方向的小型 Marian 模型；NLLB 是單一多語模型，必須指定來源與目標的 FLORES-style 代碼，例如 `eng_Latn`、`swh_Latn`。

「模型支援某語言」不等於在你的方言、字形與領域上可靠。先做零樣本基準，保存輸入、輸出、模型 revision 與錯誤類型，再決定是否微調。
'@
    Methods = @'
## 專案類別與 Hugging Face 概念

| 介面 | 意義 |
|---|---|
| `LanguagePairConfig.from_yaml(path)` | 以 UTF-8 讀 YAML、建立 frozen dataclass 並驗證語言與數值欄位。 |
| `Translator(config)` | 保存設定與模型名稱；採 lazy loading，建構時不下載權重。 |
| `translator.model_name` | 實際要載入的 Hub ID 或本地目錄；應保存於實驗紀錄。 |
| `translator.translate(text)` | 驗證空值／長度、必要時載入 pipeline、生成譯文與耗時。 |
| `transformers.pipeline("translation", ...)` | 高階推論包裝器，自動串 tokenizer、model、device 與後處理。方便入門，但精細批次與 NLLB 語言控制通常改用 Auto 類別。 |
| `AutoTokenizer.from_pretrained(...)` | 依 repository config 選正確 tokenizer class 並下載／讀快取。 |
| `AutoModelForSeq2SeqLM.from_pretrained(...)` | 依 config 建構 seq2seq 架構並載入 checkpoint。 |
| `forced_bos_token_id` | NLLB generation 常用來強制第一個輸出語言 token，選錯會生成錯誤語言。 |

`from_pretrained` 會執行網路／快取 I/O，並可能占用大量 RAM。正式服務應固定 revision、離線預載、檢查授權與模型檔雜湊。
'@
    Walkthrough = @'
## 程式逐行說明

1. 從 config 模組匯入設定 dataclass，從 translator 模組匯入推論類別。
2. `from_yaml("../configs/...")`：classmethod 由檔案直接產生物件；相對路徑取決於 kernel 工作目錄。
3. `Translator(config)`：只建立包裝器，內部 `_pipeline` 仍是 None，因此這一行快速且不需網路。
4. `print("將載入：", translator.model_name)`：在昂貴操作前先讓使用者確認模型，這也是可觀測性的一部分。
5. 被註解的 `translate` 才會觸發下載與生成；移除 `#` 前先確認網路、磁碟與模型授權。

### OPUS-MT 與 NLLB 的選擇

先以 OPUS-MT 做 CPU 可行基準；語言方向不存在或要做多語共享時再考慮 NLLB。NLLB 600M 並不適合每台新手筆電直接載入，且其研究模型授權／用途限制需閱讀原模型卡。
'@
    Practice = @'
### 動手確認

先只建立 Translator 並檢查 `loaded` 為 False。若可下載模型，翻譯 10 句包含名稱、數字、否定與長句的固定測試集，記錄首次載入時間和後續推論時間，勿只挑看起來成功的例句。
'@
  }
  '15' = @{
    Prerequisites = @'
## 低資源策略的優先順序

1. 確認語言、字形、授權與切分，人工抽查對齊。
2. 建立可重現零樣本／傳統基準。
3. 使用多語預訓練模型做 transfer learning。
4. 有可信單語資料時才做 back-translation，並標記來源。
5. 算力受限時使用 LoRA／adapter 等 PEFT。

資料品質問題不能靠更多 epoch 修好。合成資料也不等於免費真實資料：模型錯誤會被複製，並可能放大高資源語言風格。
'@
    Methods = @'
## dataclass、來源追蹤與 PEFT 名詞

| 名詞／寫法 | 意義 |
|---|---|
| `@dataclass` | 由欄位產生初始化、表示與比較方法，讓 provenance 不再是位置不明的 tuple。 |
| `origin: str` | 型別提示來源標籤；正式版宜改為 `Literal` 或 Enum，避免拼字產生新類別。 |
| list comprehension | 逐筆評估 `item.origin == "human"`，bool 在加總時可視為 1/0。 |
| `sum(...) / len(...)` | 人工資料筆數除以總數；空 list 會 ZeroDivisionError，正式函式需先驗證。 |
| back-translation | 用 target→source 模型把 target 單語資料翻成合成 source，再訓練 source→target。 |
| domain adaptation | 讓通用模型適應醫療、新聞等特定分布；要防止災難性遺忘。 |
| LoRA | 凍結原權重，為選定線性層訓練低秩更新 `ΔW = BA`，減少可訓練參數與 optimizer state。 |
| PEFT | Parameter-Efficient Fine-Tuning 的方法集合；節省訓練資源，不保證品質或推論延遲必然更佳。 |
'@
    Walkthrough = @'
## 程式逐行說明

1. 匯入 `dataclass` 裝飾器。
2. `@dataclass` 加工下一個 `Example` class，自動產生需三個參數的 `__init__`。
3. 三個欄位提示都是 str；註解列出允許概念，但 Python 不會自動限制值。
4. `examples` 保存兩個物件，一筆人工、一筆回譯；真實專案還應記錄 dataset、license、模型 revision 與產生日期。
5. comprehension 對每筆比較來源，產生 True/False；`sum` 得人工筆數，除以 list 長度得比例 0.5。
6. print 顯示比例。若要百分比可用 f-string `{human_ratio:.1%}`，只改格式。

### 防止合成資料污染

合成資料必須和人工資料可分離、可加權、可刪除；產生模型不得以測試答案為訓練來源。比較「只用人工」與「人工＋合成」，並分別報告原生與合成領域結果。
'@
    Practice = @'
### 動手確認

把 `origin` 改成 Enum；新增 `weight` 與 `license` 欄位。寫函式按來源計算筆數、比例及加權總量，並對空資料與未知來源拋出中文錯誤。
'@
  }
  '16' = @{
    Prerequisites = @'
## 三種自動指標看的是不同東西

- **BLEU**：比較 word/subword n-gram precision，加入 brevity penalty 防止只輸出短片段；越高越好。
- **chrF**：比較 character n-gram precision/recall 的 F-score；對詞形豐富與斷詞不穩定語言較有韌性；越高越好。
- **TER**：把候選改成參考所需的 edit 數相對化，可包含片段位移；越低越好。

單一參考譯文不代表唯一正確答案。自動指標需搭配母語者人工評估：adequacy、fluency、terminology、names/numbers、harm。COMET 是模型式指標，依賴 checkpoint、語言覆蓋與算力，也不是人類判斷替代品。
'@
    Methods = @'
## 評估方法字典

| 方法 | 意義 |
|---|---|
| `evaluate_translation(predictions, references)` | 驗證非空與等長，呼叫 SacreBLEU 計算 BLEU/chrF/TER，另算 exact match。 |
| `sacrebleu.corpus_bleu(sys, [refs])` | corpus-level BLEU；參考譯文外層 list 代表可有多組 references。 |
| `corpus_chrf(...)` | character n-gram F-score；仍需記錄設定與版本。 |
| `corpus_ter(...)` | translation edit rate；可能高於 100，不能當機率。 |
| `zip(a,b, strict=True)` | Python 3.10+ 在長度不同時拋 ValueError，避免靜默截斷。 |
| `error_rows(...)` | 只保留非完全相同案例，產生 index/prediction/reference dict 供人工檢查。 |

`exact_match` 對翻譯非常嚴格，標點差異也算錯；它適合資料管線 sanity check，不適合作為主要品質指標。
'@
    Walkthrough = @'
## 程式逐行與結果閱讀

1. 匯入兩個專案函式；它們把指標計算與 Notebook 顯示分離，方便測試。
2. `references` 有兩筆人工參考，索引必須和 predictions 對齊。
3. 第一筆完全相同，第二筆少了 `sana`；這是刻意建立的錯誤。
4. `evaluate_translation` 回傳 dict。BLEU/chrF 越高越好、TER 越低越好、exact_match 此例為 0.5。
5. `error_rows` 回傳一列 index=1；它只篩完全差異，不會自動分類漏譯或語法錯誤。

小型兩句 corpus 的 BLEU 波動極大，不可拿來排名模型。正式比較要使用固定且足夠大的 test set，保存 SacreBLEU signature，並以 paired bootstrap 等方法估計不確定性。
'@
    Practice = @'
### 動手確認

設計至少 12 句錯誤集，分成漏譯、增譯、否定反轉、名稱、數字、詞序六類；建立人工評估 CSV 欄位與 1–5 分準則，讓兩位評估者獨立標記並討論不一致案例。
'@
  }
}
