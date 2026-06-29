# 回傳第 06–09 章的深化內容。
@{
  '06' = @{
    Prerequisites = @'
## 三份資料各自負責什麼

| 切分 | 可以做的事 | 絕對不要做的事 |
|---|---|---|
| train | 學習模型參數、建立 tokenizer 詞彙 | 用重複句灌大資料量 |
| validation | 選模型、調 learning rate、決定何時停止 | 反覆調到「背熟」後還宣稱是未知資料 |
| test | 專案最後一次無偏估計 | 看答案後再改規則或超參數 |

「資料洩漏」是測試階段看到了訓練時可取得的資訊。翻譯任務常見來源包括：完全重複句跨切分、同一文件被拆散、先用全資料訓練 tokenizer、回譯模型曾看過測試集，以及近似重複句只靠完全相同比對而漏掉。
'@
    Methods = @'
## 專案方法字典

| 方法 | 介面 | 意義 |
|---|---|---|
| `load_tsv(path)` | path → `list[tuple[str, str]]` | 讀取含 source/target 標題的 UTF-8 TSV，並執行正規化、空值過濾與完全去重。 |
| `split_pairs(pairs, seed=42)` | pairs → dict | 複製資料後以區域 RNG 洗牌，預設切成 80%/10%/10%。 |
| `assert_no_leakage(splits)` | splits → None | 用 set 兩兩比較切分；有完全重複 pair 就拋出 ValueError。 |
| `random.Random(seed)` | seed → RNG | 建立專用亂數產生器，不污染程式其他地方的全域隨機狀態。 |
| dict comprehension | iterable → dict | 以一行建立 key/value 對；適合簡短、沒有副作用的轉換。 |

固定 seed 只保證相同程式與輸入下的洗牌可重現，不會讓 GPU 的所有運算自動完全確定，也不能修正有偏資料。
'@
    Walkthrough = @'
## 程式逐行說明

1. `from low_resource_mt.data import ...`：從專案模組只匯入三個公開函式；前提是已執行 `pip install -e .`。
2. `pairs = load_tsv(...)`：相對路徑由 Notebook 工作目錄解析；函式回傳已清理的 tuple list。
3. `splits = split_pairs(pairs, seed=42)`：`seed` 是具名參數，明確表達 42 不是比例或樣本數。
4. `assert_no_leakage(splits)`：成功時不回傳有意義的值；「沒有例外」就是檢查通過。
5. `print({...})`：comprehension 逐一取出 `name, rows`，把 list 長度映射成較容易閱讀的統計 dict。

### 這個範例尚未解決什麼

小範例只檢查完全相同 pair。正式資料還要先依來源文件、說話者或日期群組；用 MinHash、字元 n-gram 或 embedding 找近似重複；確保雙向翻譯不把反轉句放進另一切分。
'@
    Practice = @'
### 動手確認

1. 用相同 seed 執行兩次，確認三份資料完全相同。
2. 改 seed，觀察筆數不變但內容改變。
3. 手動把 train 第一筆加入 validation，確認 `assert_no_leakage` 的中文錯誤。
4. 思考新聞翻譯應如何依「文章 ID」而非句子隨機切分。
'@
  }
  '07' = @{
    Prerequisites = @'
## 正規化、斷詞與 n-gram 是三件事

1. **正規化**：把等價表示統一，例如 Unicode NFC、連續空白。
2. **斷詞／tokenization**：決定模型處理的基本單位，可以是字、詞、子詞或 byte。
3. **n-gram**：取連續 n 個單位，保留一小段局部順序。

不同語言不能套同一套規則。英文以空白切分勉強可當基準；中文沒有天然空白詞界；黏著語可能一個表面詞含許多語素。刪除標點、大小寫或變音符號前，必須先證明它們對任務沒有資訊。
'@
    Methods = @'
## 方法與 Regex 字典

| 寫法 | 意義 |
|---|---|
| `normalize_text(text)` | 專案函式：NFC 正規化、把一段以上空白壓成單一空格、去頭尾空白。 |
| `char.isspace()` | Unicode-aware 判斷；不只認 ASCII 空格，也認換行與多種空白字元。 |
| list comprehension | `[expr for x in items if condition]`，依序過濾並轉換成新 list。 |
| `zip(a, b)` | 懶惰地配對兩個 iterable；較短的一方結束時停止。 |
| `Counter(iterable)` | 計數每個可雜湊元素出現次數，行為類似有預設 0 的 dict。 |
| `.most_common(5)` | 回傳次數最高的前五個 `(元素, 次數)` tuple。 |
| `re.findall(pattern, text)` | 找出所有不重疊匹配，回傳 list；pattern 有捕捉群組時回傳形狀會改變。 |
| `r"..."` | raw string，讓反斜線主要交給 regex 解讀，避免 Python 先吃掉。 |

Regex `[\w]+|[^\w\s]` 的 `|` 是「或」：左側取連續 word characters，右側取單一非文字且非空白符號。Python 的 `\w` 具 Unicode 意識，但其「word」定義不等於語言學上的詞。
'@
    Walkthrough = @'
## 程式逐行說明

1. 匯入 `re` 標準模組與 `Counter` class，再匯入專案正規化函式。
2. `text = normalize_text(...)`：輸入有連續空白與頭尾空白，輸出會保留中文標點但統一空白。
3. comprehension 逐字迭代 Python 字串，`if not char.isspace()` 排除空白；結果是字元 list。
4. `zip(characters, characters[1:])`：第一份從索引 0 開始，第二份從 1 開始，因此形成相鄰 bigram；最後一個字不會單獨成對。
5. 第一個 `print` 顯示清理結果，讓資料轉換可被檢查。
6. `Counter(bigrams).most_common(5)` 先計數 tuple，再取高頻前五名。
7. `findall` 依 pattern 掃描文字，會把連續中文視為一段 `\w+`，把逗號與驚嘆號各自列出。

不要把這段 regex 當成通用 tokenizer；它的目的只是讓你看見「規則如何定義 token」。
'@
    Practice = @'
### 動手確認

分別輸入英文縮寫 `don't`、電子郵件、數字 `3.14`、emoji 與台羅拼音，列出規則切錯的位置；再為其中一種現象修改 pattern 並寫測試。
'@
  }
  '08' = @{
    Prerequisites = @'
## 從計數到 TF-IDF

Bag-of-Words 把文件轉成詞頻向量，忽略長距離詞序。TF-IDF 再降低「每篇都常見」的詞權重。直覺公式：

`TF-IDF(t,d) = TF(t,d) × log((1 + 文件總數) / (1 + 含詞 t 的文件數)) + 平滑項`

scikit-learn 預設還會對每個文件向量做 L2 normalization。確切公式受 `smooth_idf`、`sublinear_tf`、`norm` 等參數影響，報告實驗時要保存設定。

Logistic Regression 名稱雖有 regression，常用於分類。它先算 `w·x + b`，再透過 sigmoid 得到二元類別機率；訓練會尋找讓 regularized loss 較小的權重。
'@
    Methods = @'
## scikit-learn 方法字典

| 方法／參數 | 意義 |
|---|---|
| `TfidfVectorizer(...)` | 建立 estimator，此刻尚未從文本學到詞彙。 |
| `ngram_range=(1, 2)` | 同時建立 unigram 與 bigram；tuple 代表最小、最大 n。 |
| `.fit_transform(texts)` | `fit` 學詞彙與 IDF，`transform` 產生稀疏矩陣；只可對 train 使用 fit。 |
| `LogisticRegression(random_state=42)` | 建立分類器；seed 影響部分 solver 的隨機行為。 |
| `.fit(features, labels)` | 檢查 X/y 形狀並最佳化模型參數，回傳 self。 |
| `.transform(new_texts)` | 沿用既有詞彙與 IDF；未知詞被忽略，不得重新 fit。 |
| `.predict(X)` | 先算分數／機率，再回傳決策類別。要機率則用 `predict_proba`。 |

稀疏矩陣只保存非零項，不能因為想查看內容就對大型語料呼叫 `.toarray()`，那可能瞬間耗盡記憶體。
'@
    Walkthrough = @'
## 程式逐行說明

1. 從 `sklearn.feature_extraction.text` 匯入向量器，從 `sklearn.linear_model` 匯入線性分類器。
2. `texts` 是四份訓練文件；`labels` 以相同索引對齊，1/0 是示範類別。
3. 建立 vectorizer 物件，只保存設定，尚無 `vocabulary_`。
4. `fit_transform` 看過所有訓練文字後建立 `(4, 特徵數)` CSR sparse matrix。
5. `LogisticRegression(...).fit(...)` 先建物件再立刻訓練，回傳的已訓練物件綁定到 `model`。
6. 預測前只呼叫 `transform`。若改成 `fit_transform`，新資料會建立不同欄位空間，造成洩漏或維度錯誤。
7. `predict` 回傳 NumPy array；此例資料極小，結果只用來理解 API，不能當品質證據。

### 實務上還缺少

至少使用 `Pipeline` 綁定向量器與模型、以 stratified cross-validation 評估、觀察 confusion matrix，並和多數類別基準比較。
'@
    Practice = @'
### 動手確認

呼叫 `vectorizer.get_feature_names_out()` 查看每一欄；將 `model.coef_[0]` 與詞名配對，列出最正向／負向特徵，檢查模型是否只記住 `good`、`bad`。
'@
  }
  '09' = @{
    Prerequisites = @'
## 稠密向量與 cosine similarity

Embedding 是一串浮點數。訓練目標讓某種「相近」關係反映在空間中，但相近的定義由資料與 loss 決定。cosine similarity：

`cos(a,b) = (a·b) / (||a||₂ × ||b||₂)`

dot product 衡量同方向程度，也受向量長度影響；除以兩個 L2 norm 後主要比較方向，範圍通常在 -1 到 1。任何向量為全零時分母是 0，必須另行處理。
'@
    Methods = @'
## NumPy 運算字典

| 寫法 | 形狀與意義 |
|---|---|
| `np.array([...])` | 從 Python list 建立固定 dtype、固定維度的 ndarray。 |
| `documents @ query` | matrix-vector multiplication；`(2,3) @ (3,)` 得到 `(2,)` dot products。 |
| `np.linalg.norm(documents, axis=1)` | 沿每一列的欄方向計算 L2 norm，得到每份文件一個長度。 |
| `np.linalg.norm(query)` | 無 axis 時把整個一維 query 當一個向量。 |
| element-wise `*`、`/` | 依 NumPy broadcasting 規則逐元素乘除。 |
| `scores.argmax()` | 回傳最大元素第一次出現的扁平索引；不是最大分數本身。 |
| `int(np_scalar)` | 將 NumPy 整數 scalar 轉成 Python int，方便 JSON 序列化。 |
'@
    Walkthrough = @'
## 程式逐行與形狀追蹤

1. `import numpy as np`：使用社群慣例別名。
2. `query` 建立 shape `(3,)` 的一維 float64 array。
3. `documents` 由兩列三欄建立 shape `(2, 3)`；每列代表一份文件。
4. 分子 `documents @ query` shape 是 `(2,)`。分母左側每列 norm 也是 `(2,)`，乘上 query scalar norm 後仍是 `(2,)`，因此逐元素相除合法。
5. 第一個 print 顯示兩個相似度，不是機率，兩者不必加總為 1。
6. `argmax()` 找最大分數位置，`int()` 轉成標準整數；索引從 0 開始，因此 0 表示第一份文件。

### 跨語言時的關鍵

英文與史瓦希里語只有在模型接受多語／跨語對齊訓練時才可能落在可比較空間。不能把兩個單語模型各自輸出的向量直接做 cosine，因為座標系不同。
'@
    Practice = @'
### 動手確認

加入第三份與 query 完全反方向的文件、以及全零文件。先預測分數，再為零向量加入 epsilon 或明確拒絕，並解釋兩種策略的差異。
'@
  }
}
