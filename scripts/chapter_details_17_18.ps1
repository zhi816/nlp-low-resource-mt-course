# 回傳第 17–18 章的深化內容。
@{
  '17' = @{
    Prerequisites = @'
## 端到端不是「把函式排在一起」

完整 pipeline 的資料流是：設定檔 → 原始平行語料 → 正規化／去重 → group-aware split → tokenizer → model batch → forward/loss/backward → checkpoint → generation → metrics → error report/model card。每一步都要保存輸入版本、參數、輸出位置與失敗原因。

Smoke test 只用極少資料／步驟確認介面、shape、權限與儲存流程。它不證明收斂、泛化、翻譯品質或沒有資料偏誤。正式訓練必須另設 acceptance criteria。
'@
    Methods = @'
## 端到端方法與設定欄位

| 介面／欄位 | 意義 |
|---|---|
| `LanguagePairConfig.from_yaml` | 將外部設定轉成單一真實來源，避免 notebook、CLI、API 各自寫死語言與模型。 |
| `load_tsv` | 載入本地小型資料並執行基礎清理；大型 Hub dataset 由 training 模組另行載入。 |
| `split_pairs(..., seed=...)` | 可重現切分；真實專案應先依文件／說話者群組。 |
| `assert_no_leakage` | fail-fast guard：有完全重複就停止，不讓錯誤分數一路流到報告。 |
| `config.seed` | dataclass 屬性；由 YAML 讀入並通過正整數等驗證。 |
| `train(config, smoke=True)` | 建立 tokenizer/model/dataset/Trainer；smoke 時限制少量步驟後保存產物。 |
| `output_dir` | checkpoint、tokenizer、trainer state 的輸出根目錄；不可提交大型權重到 Git。 |
| model card | 記錄 intended use、資料、參數、指標、限制與倫理風險，使模型能被審查。 |

CLI 的 `prepare → train → evaluate → translate → serve` 是五個可獨立重跑的階段。不要把它們綁成每次都重新下載與訓練的單一腳本。
'@
    Walkthrough = @'
## 程式逐行與資料流

1. 第一個 import 取得設定類別；第二個 import 取得資料層的三個公開函式。Notebook 不直接複製函式內容，避免教材與正式模組產生兩份邏輯。
2. `from_yaml` 讀取 en/sw YAML，回傳 frozen config；後續所有步驟共享 seed、欄名與路徑。
3. 最內層 `load_tsv` 先回傳乾淨 pairs；外層 `split_pairs` 使用 config.seed 切分；最後結果綁定 `splits`。巢狀呼叫由內向外執行。
4. `assert_no_leakage` 是沒有回傳值的 guard。若拋例外，後面 print 不會執行。
5. dict comprehension 把每個 split 的 list 換成筆數；只顯示摘要，不洩漏整份資料。
6. 最後 print 是操作提示，不會真的啟動訓練。終端命令與 Python API 是兩個入口，最後呼叫同一 training 模組。

### 正式實驗的完成條件

- 測試集在所有選模完成前保持封存。
- 至少比較零樣本基準、只用人工資料、加入合成資料三組。
- 保存 seed、資料 revision、模型 revision、套件版本、GPU、訓練時間與 SacreBLEU signature。
- 對名稱、數字、否定、長句與領域詞做分群錯誤分析。
'@
    Practice = @'
### 動手確認

先執行 `prepare` 並人工打開三個 TSV；再執行 `train --smoke`。為每階段寫出「輸入、輸出、成功證據、可恢復失敗」，最後把一次實驗填入 DATA_CARD 與 MODEL_CARD。
'@
  }
  '18' = @{
    Prerequisites = @'
## API 的生命週期與信任邊界

HTTP request 是外部不可信輸入，必須限制型別、長度、語言對與錯誤內容。FastAPI 由 Pydantic 驗證 JSON，再呼叫共享 Translator。健康檢查要快速回答「程序是否活著」，不應因下載數 GB 模型而卡住；模型 readiness 可另設端點或欄位。

Gradio 適合展示與人工試用，不等於正式安全部署。公開服務還需 authentication、rate limit、timeout、batch queue、observability、模型預熱、資源上限與隱私政策。
'@
    Methods = @'
## FastAPI／測試方法字典

| 方法／屬性 | 意義 |
|---|---|
| `create_app()` | application factory，建立 FastAPI instance 與 routes，方便測試或不同環境設定。 |
| `@app.get("/health")` | decorator，把下一個函式註冊成 GET route。 |
| `@app.post("/translate")` | 註冊 POST route；request body 由 Pydantic model 驗證。 |
| `Field(min_length=1, max_length=5000)` | schema 與執行時驗證限制；超限通常由 FastAPI 回 422。 |
| `@lru_cache(maxsize=1)` | 快取 Translator singleton，避免每個 request 重建；多程序部署時每個 process 各有一份。 |
| `TestClient(app)` | 在同一 Python process 模擬 ASGI HTTP 呼叫，不需真正開 port。 |
| `client.get(path)` | 建立 GET request 並回傳 Response。 |
| `response.status_code` | HTTP 狀態整數；200 成功、4xx 用戶端輸入問題、5xx 服務端失敗。 |
| `response.json()` | 解析 response body JSON 成 Python dict/list；非 JSON body 會失敗。 |
| `assert condition` | 測試中的必要條件；失敗讓 pytest 標記案例失敗。 |

不要把內部 traceback、磁碟路徑、token 或模型服務憑證直接回給用戶。可公開錯誤與詳細內部 log 應分離。
'@
    Walkthrough = @'
## 程式逐行與 request flow

1. 從 FastAPI 測試工具匯入 `TestClient`；它底層透過 httpx 與 ASGI app 溝通。
2. 從專案 API 模組匯入全域 `app`。import 會建立 routes，但 lazy Translator 不會下載模型。
3. `client = TestClient(app)` 建立測試用客戶端，後續呼叫不綁真實網路介面。
4. `client.get("/health")` 發送 GET；router 找到 health handler，序列化 dict 後回 Response。
5. `print(response.json())` 只為教學觀察；正式測試不能只看畫面，必須 assert。
6. 第一個 assert 證明 endpoint 成功回 200。
7. 第二個 assert 證明 health 沒有副作用載入模型；這正是測試要保護的架構決策。

### `/translate` 還要測什麼

正常請求、空文字、超長文字、錯誤語言、模型不存在、下載失敗、推論 timeout、記憶體不足與 fake translator 成功回應。單元測試應注入 fake，不要每次 CI 都下載真實模型；另設少量 integration test 驗證真實 checkpoint。
'@
    Practice = @'
### 動手確認

用 TestClient POST `/translate` 一組不支援語言，assert 422 與中文 detail。再 monkeypatch `get_translator` 回傳 fake，驗證 response 必含 translation、model、elapsed_ms，且不需網路。
'@
  }
}
