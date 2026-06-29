# 回傳第 00–05 章的深化內容。此檔由 build_notebooks.ps1 載入。
@{
  '00' = @{
    Prerequisites = @'
## 開始前先懂三個名詞

| 名詞 | 意義 | 本章中的角色 |
|---|---|---|
| Python 直譯器 | 讀取並執行 `.py` 或 Notebook 程式的軟體 | 決定你使用哪個 Python 版本 |
| pip | Python 的套件安裝工具 | 安裝 pandas、PyTorch 等第三方工具 |
| 虛擬環境 | 專案專用的 Python 與套件目錄 | 避免不同專案的版本互相污染 |

Notebook 的「儲存格」可以分段執行，因此執行順序可能和畫面順序不同。看到奇怪結果時，先選擇 **Restart Kernel and Run All Cells**，確認結果能從乾淨狀態重現。
'@
    Methods = @'
## 模組、屬性與方法字典

| 寫法 | 類型 | 完整意義 |
|---|---|---|
| `import platform` | 匯入陳述式 | 載入 Python 標準函式庫的 `platform` 模組，用來查詢作業系統資訊，不需另外安裝。 |
| `import sys` | 匯入陳述式 | 載入與 Python 執行環境溝通的 `sys` 模組。 |
| `sys.version` | 模組屬性 | 一段描述 Python 版本、編譯器與建置資訊的字串。 |
| `platform.platform()` | 函式呼叫 | 回傳作業系統、版本與架構的描述字串；括號代表「現在執行此函式」。 |
| `sys.version_info` | 模組屬性 | 可比較的版本資料，例如 major=3、minor=12；比解析 `sys.version` 字串安全。 |
| `assert 條件, 訊息` | 斷言 | 條件為 False 時拋出 `AssertionError`。適合開發檢查，不應代替正式輸入驗證。 |
'@
    Walkthrough = @'
## 程式逐行說明

| 行 | 程式 | 為什麼這樣寫 |
|---:|---|---|
| 1 | `import platform` | 讓目前 Notebook 可以使用 `platform` 模組名稱。匯入只建立名稱，不會顯示輸出。 |
| 2 | `import sys` | 取得目前真正執行本儲存格的 Python 資訊，而不是猜測電腦安裝了哪個版本。 |
| 3 | 空行 | 將「匯入」和「工作程式」分組，只改善可讀性，不影響執行。 |
| 4 | `print("Python：", sys.version)` | `print` 可接多個參數，預設以一個空白連接後輸出。 |
| 5 | `print("作業系統：", platform.platform())` | 先呼叫 `platform()` 得到字串，再交給 `print` 顯示。 |
| 6 | `assert sys.version_info >= (3, 12), ...` | tuple 會由左到右比較；Python 3.13 也會通過，3.11 則失敗並顯示中文訊息。 |

### 預期觀察

版本文字會依電腦不同；最後一行沒有輸出代表斷言通過。若出現 `AssertionError`，不是 Python 壞掉，而是版本低於教材基線。
'@
    Practice = @'
### 動手確認

1. 顯示 `sys.executable`，找出目前核心使用的 Python 完整路徑。
2. 顯示 `platform.machine()`，確認是 `AMD64`、`x86_64` 或其他架構。
3. 把最低版本暫時改成 `(99, 0)`，閱讀完整錯誤後再改回來。
'@
  }
  '01' = @{
    Prerequisites = @'
## 值、名稱與型別

`source_lang = "繁體中文"` 不是把文字塞進箱子，而是讓名稱 `source_lang` 指向一個 `str` 物件。Python 是動態型別語言：名稱本身不固定型別，值有型別。可用 `type(value)` 查詢，`isinstance(value, str)` 做正式判斷。

常用基本型別：`str` 文字、`int` 整數、`float` 浮點數、`bool` 布林值、`None` 無值。浮點數是二進位近似值，金額不可直接依賴它做精確計算。
'@
    Methods = @'
## 方法與語法字典

| 寫法 | 意義 | 重要細節 |
|---|---|---|
| `unicodedata.normalize(form, text)` | 將 Unicode 正規化成指定形式 | `NFC` 會盡量合成字元；訓練與推論必須使用相同規則。 |
| `len(value)` | 回傳容器項目數 | 對 Python 字串計算 Unicode code point 數，不一定等於人眼字形數或 tokenizer token 數。 |
| `f"...{expression}..."` | f-string 格式化字串 | 大括號內先運算，再把結果轉成文字插入。 |
| `{temperature:.1f}` | 格式規格 | `f` 表示定點小數，`.1` 表示小數點後一位；只改顯示，不改原值。 |
| `type(x)` | 查詢型別 | 回傳型別物件，適合學習與除錯。 |
'@
    Walkthrough = @'
## 程式逐行說明

| 行 | 程式 | 說明 |
|---:|---|---|
| 1 | `import unicodedata` | 匯入標準函式庫，不需要 `pip install`。 |
| 2 | 空行 | 分隔匯入與變數宣告。 |
| 3 | `source_lang = "繁體中文"` | 建立 `str`；引號只標記字串邊界，不屬於內容。 |
| 4 | `sentence = ...` | Python 3 原生支援 Unicode，但檔案仍應以 UTF-8 儲存。 |
| 5 | `temperature = 24.5` | 含小數點的數值預設是 `float`。 |
| 6 | `normalized = ...` | 呼叫 `normalize`，第一個位置參數是形式，第二個是輸入字串；函式回傳新字串，原字串不被修改。 |
| 7 | `print(f"...")` | 先算三個大括號表達式，再組成一個完整字串輸出。`｜` 只是視覺分隔符。 |

### 容易誤解的地方

- `len("👨‍👩‍👧‍👦")` 不會是 1，因為畫面上的一個 emoji 可能由多個碼位組成。
- `NFC` 不等於「清掉髒資料」，也不會自動處理全形空白或錯字。
- `temperature:.1f` 的四捨五入只影響顯示，`temperature` 仍是原本的 float。
'@
    Practice = @'
### 動手確認

加入 `print(type(source_lang), type(temperature))`；再比較 `len("é")` 與由 `"e\u0301"` 組成的字串在正規化前後有何差異。
'@
  }
  '02' = @{
    Prerequisites = @'
## 四種容器怎麼選

| 容器 | 有順序 | 可修改 | 允許重複 | 典型用途 |
|---|---:|---:|---:|---|
| `list` | 是 | 是 | 是 | 依序保存所有平行句 |
| `tuple` | 是 | 否 | 是 | 表示一筆固定的 `(來源, 目標)` 配對 |
| `dict` | 是 | 是 | key 不重複 | 以欄位名稱表示一筆資料或設定 |
| `set` | 不應依賴 | 是 | 否 | 快速判斷某筆資料是否看過 |

`pair in seen` 平均是 O(1) 查找；若改成 `pair in unique_pairs`，資料越大就越慢，整體可能接近 O(n²)。
'@
    Methods = @'
## 方法字典

| 方法／語法 | 意義 | 是否原地修改 |
|---|---|---:|
| `set()` | 建立空集合 | 建立新物件 |
| `pair in seen` | 呼叫集合的成員查找邏輯，回傳 bool | 否 |
| `seen.add(pair)` | 將可雜湊的 pair 放入集合；已存在時不重複新增 | 是 |
| `unique_pairs.append(pair)` | 把一個完整 pair 加到 list 尾端 | 是 |
| `for pair in pairs` | 依 iterator 逐一取得元素 | 否 |
| `print(value)` | 將物件轉成可讀文字並輸出 | 否 |

注意：`append(pair)` 加入一個 tuple；`extend(pair)` 會把 tuple 內兩個字串分別加入，語意完全不同。
'@
    Walkthrough = @'
## 程式逐行說明

| 行 | 程式 | 狀態變化 |
|---:|---|---|
| 1 | `pairs = [...]` | list 有三筆資料，其中第 1 與第 3 筆內容相同。 |
| 2 | `seen = set()` | 建立空集合，專門做快速去重判斷。不能寫 `{}`，因為 `{}` 是空 dict。 |
| 3 | `unique_pairs = []` | 建立空 list，用來保留第一次出現的順序。 |
| 4 | `for pair in pairs:` | 迴圈執行三次；冒號表示接下來是縮排區塊。 |
| 5 | `if pair not in seen:` | 第一次遇到 pair 為 True；重複項則為 False。 |
| 6 | `seen.add(pair)` | 先登記已看過，避免後續重複。tuple 內容都是 str，因此可雜湊。 |
| 7 | `unique_pairs.append(pair)` | 只有新資料會加入結果；這一行與上一行都屬於 if 區塊。 |
| 8 | `print(unique_pairs)` | 位於迴圈外，所以只在全部處理完成後輸出一次。 |

預期結果只有 `Hello/Habari` 與 `Thanks/Asante` 兩筆，而且順序不變。
'@
    Practice = @'
### 動手確認

把 `append` 改成 `extend` 觀察錯誤結果；再把 pair 改成含 list 的 tuple，理解為何出現 `unhashable type: 'list'`。
'@
  }
  '03' = @{
    Prerequisites = @'
## 函式契約與例外

函式契約回答三件事：接受什麼、回傳什麼、什麼情況會失敗。`source: str` 與 `-> tuple[str, str]` 是型別提示，不會自動阻止錯誤型別；正式專案仍需測試或執行時驗證。

例外不是「程式一定寫壞」，而是把無法正常完成的原因傳給呼叫端。只捕捉你能處理的特定例外，未知錯誤應保留 traceback。
'@
    Methods = @'
## 方法與語法字典

| 寫法 | 意義 |
|---|---|
| `def name(...):` | 定義函式；函式本體要縮排。 |
| `str.strip()` | 回傳移除字串頭尾空白的新字串，不改原物件。 |
| `if not source` | 空字串的 truth value 是 False，因此 `not` 後為 True。 |
| `raise ValueError(message)` | 主動建立並拋出資料值不合法的例外。 |
| `return a, b` | 實際回傳 tuple `(a, b)`。 |
| `validate_pair(*pair)` | iterable unpacking，把 tuple 兩項拆成兩個位置參數。 |
| `try/except ValueError as error` | 只處理 ValueError，並以 `error` 名稱取得例外物件。 |
'@
    Walkthrough = @'
## 程式逐行說明

1. `def validate_pair(...)`：定義函式但此刻尚未執行本體；型別提示讓介面更清楚。
2. `source, target = ...`：右側兩個 `strip()` 先執行，再用 tuple unpacking 同時重新綁定兩個名稱。
3. `if not source or not target`：`or` 具短路特性，左側為 True 時不必再算右側。
4. `raise ValueError(...)`：立刻中止本次函式，不會繼續執行 return。
5. `return source, target`：成功時回傳清理過的兩個字串。
6. 外層 `for`：第一筆走成功路徑，第二筆觸發 ValueError。
7. `try`：只包住可能失敗而且我們知道怎麼處理的呼叫。
8. `print(validate_pair(*pair))`：`*` 把 pair 的兩個元素依序傳入 source、target。
9. `except ValueError as error`：成功時略過；發生 ValueError 才進入。
10. `print("略過：", error)`：把例外訊息轉成字串顯示，迴圈仍可處理下一筆。

如果 pair 有三個元素，會出現 TypeError；目前 except 不捕捉它，這是刻意的，因為資料結構錯誤不該被悄悄略過。
'@
    Practice = @'
### 動手確認

為函式新增 `max_length` 關鍵字參數；超長時拋出含實際長度的 ValueError，並用三個測試案例覆蓋正常、空字串、超長路徑。
'@
  }
  '04' = @{
    Prerequisites = @'
## 路徑與資料模型

相對路徑是相對於「目前工作目錄」，不一定是程式檔位置。Notebook 從不同資料夾啟動時最容易踩坑，因此範例同時顯示 `resolve()` 結果與 `exists()`。

`@dataclass` 會依欄位自動產生 `__init__`、`__repr__`、`__eq__` 等方法；`frozen=True` 阻止一般欄位重新賦值，適合不應被意外修改的資料記錄。
'@
    Methods = @'
## 方法與裝飾器字典

| 寫法 | 意義 |
|---|---|
| `@dataclass(frozen=True)` | 裝飾下一個 class，產生樣板方法並模擬不可變物件。 |
| `class Pair:` | 定義新型別；欄位提示會成為 dataclass 的建構參數。 |
| `Path(text)` | 把路徑文字轉成 Path 物件，不會立刻建立或檢查檔案。 |
| `Path.cwd()` | 回傳目前工作目錄的 Path。 |
| `.name` | 最末端路徑名稱，例如 `notebooks`。這是屬性，不加括號。 |
| `.resolve()` | 轉成絕對路徑並正規化 `..`。 |
| `.exists()` | 查詢檔案系統，回傳 bool。 |
| `A if condition else B` | 條件運算式，只會選擇並計算其中一個分支。 |
'@
    Walkthrough = @'
## 程式逐行說明

1. 從 `dataclasses` 只匯入 `dataclass` 名稱；從 `pathlib` 匯入 `Path`。
2. `@dataclass(frozen=True)` 在 class 建立後加工它；裝飾器不是註解。
3. `class Pair:` 建立自訂型別，縮排內兩行宣告欄位名稱與預期型別。
4. `path = ...` 先檢查工作目錄名稱；若核心從 notebooks 啟動就往上一層找，否則從專案根目錄找。
5. `print(path.resolve(), path.exists())` 分別顯示「最後會看哪裡」與「那裡是否存在」。
6. `Pair(...)` 呼叫 dataclass 自動產生的 `__init__`；print 再使用自動產生的 `__repr__`。

`frozen=True` 是防止意外變更，不代表深層不可變；若欄位本身是 list，list 內容仍可能被改。
'@
    Practice = @'
### 動手確認

加入 `domain: str = "general"` 預設欄位；建立時省略與傳入不同 domain，觀察 `__repr__`。再嘗試修改 `pair.source`，閱讀 `FrozenInstanceError`。
'@
  }
  '05' = @{
    Prerequisites = @'
## DataFrame 思考方式

DataFrame 是有列索引與欄名的二維表格。`df["source"]` 選出 Series；`.str` 是 Series 的向量化字串操作入口，不是 Python 單一字串的方法。向量化寫法通常比逐列 Python 迴圈更清楚且更快。

描述統計只能指出「哪裡值得檢查」。句長異常不必然是錯，仍需回到原句與資料來源判斷。
'@
    Methods = @'
## pandas／matplotlib 方法字典

| 方法 | 參數與回傳 |
|---|---|
| `pd.read_csv(path, sep="\t")` | 讀取分隔文字成 DataFrame；TSV 的分隔符是 tab `\t`。 |
| `series.str.len()` | 對每個非空字串計算長度，回傳新的 Series。 |
| `df.describe()` | 對數值欄回傳 count、mean、std、min、四分位與 max。 |
| `df[[a, b]]` | 用欄名 list 選出二欄 DataFrame；單層 `df[a]` 則是 Series。 |
| `.plot.hist(...)` | 透過 pandas 繪圖介面建立直方圖；回傳 Matplotlib Axes。 |
| `alpha=0.6` | 關鍵字參數，設定透明度，讓重疊分布仍可看見。 |
| `bins=8` | 把數值範圍切成八個區間；bin 過少會掩蓋分布，過多則顯得零碎。 |
| `plt.show()` | 要求 Matplotlib 顯示目前圖形；Notebook 有時可自動顯示，但明寫較清楚。 |
'@
    Walkthrough = @'
## 程式逐行說明

1. `import pandas as pd`：`pd` 是社群慣例別名，讓呼叫簡短但來源仍清楚。
2. `import matplotlib.pyplot as plt`：只匯入 pyplot 介面並命名為 plt。
3. `path = ...`：保存資料位置字串；它尚未讀取任何資料。
4. `pd.read_csv(path, sep="\t")`：開檔、解析標題列、推斷欄位型別，回傳 DataFrame 綁定到 df。
5. `df["source"].str.len()`：先選 source Series，再逐元素算長度，最後以新欄名保存。
6. target_length 同理；來源與目標分開保存才方便比較。
7. `df.describe()` 先產生新的摘要 DataFrame，`print` 再輸出文字表示。
8. 選兩個長度欄後呼叫 `plot.hist`；`alpha`、`bins` 都是具名參數，順序可交換。
9. `plt.show()` 顯示圖；在一般 `.py` 腳本若漏掉它，程式可能直接結束而看不到視窗。

資料含 `NaN` 時，`.str.len()` 也會產生缺值。應先用 `df.isna().sum()` 查數量，不要未思考就全部 `dropna()`。
'@
    Practice = @'
### 動手確認

新增 `length_ratio = target_length / source_length`，找出最大與最小的三筆；回看原句，判斷是合理語言差異還是對齊問題。
'@
  }
}
