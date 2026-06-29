# 回傳第 10–13 章的深化內容。
@{
  '10' = @{
    Prerequisites = @'
## Tensor、參數、梯度與 optimizer

Tensor 是多維數值陣列；shape 描述每一軸大小，dtype 描述元素型別，device 描述 CPU/GPU。神經網路的可訓練參數也是 Tensor，但 `requires_grad=True`。PyTorch 會在 forward 過程建立計算圖；`loss.backward()` 由 loss 反向套用 chain rule，把梯度累加到參數的 `.grad`。

線性層計算 `y = xWᵀ + b`。本例輸入與輸出特徵都是 1，因此 weight shape `(1,1)`、bias shape `(1,)`。三筆資料不是三個特徵：`x.shape == (3,1)` 的第一軸是樣本，第二軸是特徵。
'@
    Methods = @'
## PyTorch 方法字典

| 方法／屬性 | 意義 |
|---|---|
| `torch.tensor(data)` | 複製資料建立 Tensor；含小數時通常推斷 float32。 |
| `torch.nn.Linear(in, out)` | 建立 affine layer，自動初始化 weight/bias 並註冊為 Parameter。 |
| `model.parameters()` | 回傳參數 iterator，交給 optimizer 才知道要更新哪些值。 |
| `torch.optim.SGD(params, lr)` | stochastic gradient descent；更新約為 `param -= lr * grad`。 |
| `optimizer.zero_grad()` | 把上一輪累積梯度歸零；PyTorch 預設是累加而非覆蓋。 |
| `model(x)` | 呼叫 Module 的 `__call__`，其內再執行 forward；不要直接手動呼叫 `forward`。 |
| `mse_loss(pred, y)` | mean squared error，先平方每項誤差再取平均。 |
| `loss.backward()` | 從 scalar loss 反向傳播並填入 leaf parameter 的 `.grad`。 |
| `optimizer.step()` | 依目前 gradient 更新參數；不會自動清 gradient。 |
| `.item()` | 把只有一個元素的 Tensor 轉成 Python scalar；多元素 Tensor 不能用。 |
'@
    Walkthrough = @'
## 程式逐行與訓練循環

1. 匯入 torch。`x` shape `(3,1)`；`y = 2*x+1` 使用逐元素 broadcasting，shape 不變。
2. `Linear(1,1)` 建立待學的斜率與截距；初值是隨機的，所以每次最終小數可能略異。
3. SGD 保存參數 reference 與 learning rate；建立 optimizer 不會立刻更新。
4. `for _ in range(100)` 執行 100 次 full-batch 更新；底線表示迭代編號不使用。
5. 每輪先 `zero_grad()`，否則第 n 輪會混入前 n-1 輪梯度。
6. `model(x)` 得 `(3,1)` 預測；MSE 與同 shape 的 y 比較後降維成 scalar loss。
7. `backward()` 只算梯度；`step()` 才真的改 weight/bias。兩者不可顛倒。
8. 最後輸入 shape `(1,1)` 的 4.0，輸出同 shape；`.item()` 取出約 9 的 float。

### 正式訓練還需

固定 seed、DataLoader、train/eval mode、validation、early stopping、checkpoint、gradient clipping 與 device 搬移。`model.eval()` 不會關閉梯度，推論還需 `torch.inference_mode()`。
'@
    Practice = @'
### 動手確認

每 10 輪印出 loss、weight 與 bias；故意註解 `zero_grad()` 比較曲線。再把 learning rate 改成 5，觀察 loss 爆炸或出現 NaN，解釋為何較大步伐不一定較快。
'@
  }
  '11' = @{
    Prerequisites = @'
## Seq2Seq 與 Attention 資料流

Encoder 把來源 token 表示成 hidden states；Decoder 根據已生成 token 與 context 預測下一個 token。訓練常用 teacher forcing，把真實前一 token 餵給 decoder；推論沒有答案可用，必須餵自己剛生成的 token，因此會有 exposure bias。

Scaled dot-product attention：`softmax(QKᵀ / √dₖ)V`。Q 表示「目前要找什麼」、K 表示「每個來源位置提供什麼索引」、V 表示「被加權聚合的內容」。softmax 讓每列權重為非負且加總約 1。
'@
    Methods = @'
## Tensor 運算字典

| 寫法 | shape 與意義 |
|---|---|
| `query @ keys.T` | `(1,2) @ (2,3) → (1,3)`，得到 query 對三個來源位置的相似分數。 |
| `keys.T` | 二維 Tensor 的轉置 view；把 `(3,2)` 變成 `(2,3)`。 |
| `keys.shape[-1]` | 最後一軸維度 dₖ；負索引 -1 表示最後一軸。 |
| `value ** 0.5` | 開平方根；此處作縮放因子。 |
| `torch.softmax(scores, dim=-1)` | 沿最後一軸正規化；每個 query 對所有 key 的權重加總為 1。 |
| `weights @ values` | `(1,3) @ (3,2) → (1,2)`，加權合成 context。 |

softmax 的 `dim` 是語意關鍵。若軸選錯，程式仍可能執行，但權重加總方向完全錯誤；一定要用 `weights.sum(dim=-1)` 驗證。
'@
    Walkthrough = @'
## 程式逐行與數值意義

1. `query` 有一個 query、hidden size 2，shape `(1,2)`。
2. `keys` 有三個來源位置，每個 key 兩維，shape `(3,2)`。
3. `values` 同樣三個位置、每個 value 兩維，shape `(3,2)`；K/V 維度在一般模型可不相同，但位置數必須一致。
4. `query @ keys.T` 得三個 raw scores；除以 `sqrt(2)` 抑制維度增大造成的極端 dot product。
5. softmax 在最後一軸把三個分數轉成權重；這些是連續比例，不是只選最大者。
6. `weights @ values` 相當於每列 value 乘權重後相加，得到一個 context vector。
7. 兩個 print 用於檢查；正式測試應 assert shape、有限值及權重和。

Attention 權重高只代表本次 forward 的加權較大，不足以證明該 token 是模型決策的因果原因。
'@
    Practice = @'
### 動手確認

計算 `weights.sum(dim=-1)`；把 query 改成 `[0,0]`，解釋為何權重均勻。再為第三個 key 加上 `-inf` mask，確認其權重變成 0。
'@
  }
  '12' = @{
    Prerequisites = @'
## Self-Attention 為什麼需要位置與遮罩

Self-Attention 本身對 token 排列沒有順序感：若同步打亂輸入列，輸出也只會對應打亂。因此模型需加入 positional encoding／position embedding。Decoder 訓練時整句答案同時存在記憶體，causal mask 必須禁止位置 i 讀取 i 之後的 token，否則會偷看標準答案。

Padding mask 與 causal mask 不同：padding mask 隱藏補齊位置；causal mask 隱藏未來位置。實際模型常需要同時套用，且不同函式庫對 True/False、0/-inf 的定義可能相反。
'@
    Methods = @'
## 方法與 mask 字典

| 寫法 | 意義 |
|---|---|
| `x @ x.T` | 本例直接把 x 同時當 Q 與 K，得到 `(seq,seq)` 分數矩陣。正式模型會先乘不同的 Wq/Wk/Wv。 |
| `math.sqrt(d)` | 回傳 Python float 縮放因子；也可用 `d ** 0.5`。 |
| `torch.full_like(scores, -inf)` | 建立與 scores shape、dtype、device 相同且全為負無限的 Tensor。 |
| `torch.triu(tensor, diagonal=1)` | 保留主對角線上方一格起的上三角；其他位置填 0。 |
| `scores + mask` | 允許位置加 0，禁止位置加 -inf；softmax 後 `exp(-inf)=0`。 |
| `.triu(1)` | 取嚴格上三角，用來驗證未來權重為零。 |
| `torch.allclose(a,b)` | 在浮點容許誤差內比較所有元素；比 `a == b` 更適合浮點結果。 |
'@
    Walkthrough = @'
## 程式逐行與矩陣閱讀

1. 匯入 math 與 torch；math 處理 Python 數值，torch 處理 Tensor。
2. `x` 有三個 token、每個兩維，shape `(3,2)`。
3. `x @ x.T` 得 shape `(3,3)`；第 i 列第 j 欄代表 token i 對 token j 的相似分數，再除 `sqrt(2)`。
4. `full_like` 先建立全 -inf 矩陣；`triu(..., diagonal=1)` 保留嚴格上三角為 -inf，其餘位置變 0。
5. 分數加 mask 後做 row-wise softmax。第 0 列只能看位置 0；第 1 列可看 0、1；第 2 列可看全部。
6. print 應呈現下三角可有權重、上三角全 0 的矩陣。
7. assert 先取 attention 上三角，再和同 shape 的零上三角比較；失敗會中止並指出遮罩有問題。

若一整列都被 mask 成 -inf，softmax 可能產生 NaN。建立 batch mask 時要確保每個 query 至少有一個可見 key。
'@
    Practice = @'
### 動手確認

畫出 5×5 causal mask；再加入最後兩個 token 是 padding 的 key padding mask，逐列說明哪些位置可讀。不要只看程式能否執行，要 assert 每一列權重和為 1 且沒有 NaN。
'@
  }
  '13' = @{
    Prerequisites = @'
## 詞、字元、子詞的取捨

詞級 tokenizer 序列短但詞彙巨大，未見詞多；字元級幾乎沒有 OOV，但序列很長且單位語意弱。子詞讓常見片段保留整體、罕見詞拆小。SentencePiece 直接從原始 Unicode 文字學習，常以 `▁` 表示詞前空白。

Tokenizer 是模型的一部分：vocab size、normalization rule、model type、special token ID 都必須保存。不可換 tokenizer 後直接沿用舊 embedding matrix，也不可用 validation/test 訓練 tokenizer。
'@
    Methods = @'
## SentencePiece／Path 方法字典

| 方法／參數 | 意義 |
|---|---|
| `Path(...).parent` | 取得上一層路徑，不存取檔案系統。 |
| `.mkdir(exist_ok=True)` | 建立目錄；已存在時不報錯。若父層也可能不存在，需 `parents=True`。 |
| `.write_text(text, encoding="utf-8")` | 開檔、覆寫文字、關閉檔案，回傳寫入字元數。 |
| `SentencePieceTrainer.train(...)` | 從 corpus 訓練 tokenizer 並輸出 `.model` 與 `.vocab`。 |
| `model_prefix` | 輸出檔共同前綴，不是資料夾；本例會建立 demo_sp.model/vocab。 |
| `vocab_size=24` | 目標詞彙量，還要容納 special/meta pieces；小資料可能因過大而失敗。 |
| `SentencePieceProcessor(model_file=...)` | 載入已訓練 model，建立可 encode/decode 的處理器。 |
| `.encode(text, out_type=str)` | 回傳子詞字串 list；若用 `out_type=int` 則回傳 token IDs。 |
| `.decode(ids_or_pieces)` | 將 piece 或 ID 還原成文字；正規化可能使結果不是逐 byte 完全相同。 |
'@
    Walkthrough = @'
## 程式逐行與產物說明

1. 匯入 Path 與 sentencepiece；後者是第三方套件，未安裝會出現 ModuleNotFoundError。
2. `corpus` 只是 Path 物件；下一行才真正建立 outputs 目錄。
3. `write_text` 以四行極小語料覆寫檔案。本例只教 API，不能產生實用品質 tokenizer。
4. `SentencePieceTrainer.train` 讀檔並執行訓練，輸出 model（規則與詞彙）及 vocab（可讀清單）。
5. Processor 從 `.model` 載入；推論必須使用同一檔案。
6. `encode(..., out_type=str)` 顯示 pieces 方便理解；模型輸入通常使用 int IDs。

### 低資源實務決策

語料極少時不要盲目建立巨大詞彙。比較 1k、4k、8k vocab 對序列長度、未知字形與翻譯指標的影響；多語 tokenizer 還需檢查高資源語言是否吃掉大部分詞彙容量。
'@
    Practice = @'
### 動手確認

分別 encode 英文、史瓦希里語、繁中、數字與未見人名，列出 pieces 與 IDs，再 decode 檢查 round trip。修改 vocab_size 前先預測序列會變長或變短。
'@
  }
}
