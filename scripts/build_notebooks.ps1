# 以 UTF-8 產生一致格式的教學 Notebook。修改章節後可重新執行本腳本。
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$notebookDir = Join-Path $root 'notebooks'
$chapterDetails = @{}
Get-ChildItem -LiteralPath $PSScriptRoot -Filter 'chapter_details_*.ps1' | Sort-Object Name | ForEach-Object {
  $part = . $_.FullName
  foreach ($key in $part.Keys) {
    if ($chapterDetails.ContainsKey($key)) { throw "章節深化內容重複：$key" }
    $chapterDetails[$key] = $part[$key]
  }
}

$chapters = @(
  @{Id='00'; Slug='環境與學習地圖'; Title='環境、終端機、虛擬環境與 Jupyter'; Goals='分辨 Python、套件與 Notebook；建立虛擬環境；知道 CPU 與 GPU 的工作邊界'; Concept=@'
Python 是直譯器，套件由 pip 安裝，虛擬環境則隔離每個專案的依賴。Notebook 適合逐步實驗，但正式功能要放進 `src/`，才能測試與重用。先執行 `python --version` 與 `python -m pip --version`，避免 pip 指向另一套 Python。
'@; Code=@'
import platform
import sys

print("Python：", sys.version)
print("作業系統：", platform.platform())
assert sys.version_info >= (3, 12), "本教材建議 Python 3.12"
'@},
  @{Id='01'; Slug='Python基本語法'; Title='變數、型別、運算子、字串與 Unicode'; Goals='使用基本型別；理解型別轉換；安全處理繁體中文與 Unicode 正規化'; Concept=@'
文字在 Python 3 是 Unicode。肉眼相同的字可能由不同碼位組成，因此 NLP 清理應先做 NFC 正規化；不要隨意移除所有標點或轉小寫，因為名稱與語意可能因此消失。
'@; Code=@'
import unicodedata

source_lang = "繁體中文"
sentence = "我正在學習自然語言處理。"
temperature = 24.5
normalized = unicodedata.normalize("NFC", sentence)
print(f"語言：{source_lang}｜字數：{len(normalized)}｜溫度：{temperature:.1f}")
'@},
  @{Id='02'; Slug='容器與文字資料'; Title='list、tuple、dict、set 與文字資料表示'; Goals='選擇正確容器；表示平行句；使用 set 去重並保留原順序'; Concept=@'
平行語料可表示成 `(來源句, 目標句)` tuple。list 保留順序、dict 表示具名欄位、set 適合檢查重複。直接用 set 去重會打亂順序，實務上用 `seen` 搭配新 list。
'@; Code=@'
pairs = [("Hello", "Habari"), ("Thanks", "Asante"), ("Hello", "Habari")]
seen = set()
unique_pairs = []
for pair in pairs:
    if pair not in seen:
        seen.add(pair)
        unique_pairs.append(pair)
print(unique_pairs)
'@},
  @{Id='03'; Slug='流程函式與除錯'; Title='條件、迴圈、函式、模組、例外與除錯'; Goals='把清理邏輯寫成函式；用例外表達錯誤；閱讀 traceback'; Concept=@'
函式應只做一件事並回傳結果，而不是依賴隱藏的全域變數。對「資料不合法」使用 ValueError；對「檔案不存在」使用 FileNotFoundError。不要用空白的 `except:` 吃掉所有錯誤。
'@; Code=@'
def validate_pair(source: str, target: str) -> tuple[str, str]:
    source, target = source.strip(), target.strip()
    if not source or not target:
        raise ValueError("來源句與目標句不可為空")
    return source, target

for pair in [(" Hello ", " Habari "), ("", "Asante")]:
    try:
        print(validate_pair(*pair))
    except ValueError as error:
        print("略過：", error)
'@},
  @{Id='04'; Slug='檔案型別與dataclass'; Title='CSV、JSON、pathlib、型別提示與 dataclass'; Goals='使用 UTF-8 讀寫；理解相對路徑；建立具型別的設定物件'; Concept=@'
`pathlib.Path` 比手動拼接斜線更跨平台。文字檔一律明確指定 UTF-8。型別提示不會在執行時自動驗證，但能讓 IDE 與讀者更早發現錯誤；dataclass 適合承載設定。
'@; Code=@'
from dataclasses import dataclass
from pathlib import Path

@dataclass(frozen=True)
class Pair:
    source: str
    target: str

path = Path("../data/sample/en_sw.tsv") if Path.cwd().name == "notebooks" else Path("data/sample/en_sw.tsv")
print(path.resolve(), path.exists())
print(Pair("Good morning", "Habari za asubuhi"))
'@},
  @{Id='05'; Slug='NumPy與pandas'; Title='資料清理、統計與視覺化'; Goals='用陣列計算長度；用 DataFrame 檢查缺值與重複；畫出句長分布'; Concept=@'
先看資料再訓練。來源／目標長度比例異常、空值、完全相同句與重複對都可能是對齊錯誤。統計是找問題的工具，不是裝飾圖表。
'@; Code=@'
import pandas as pd
import matplotlib.pyplot as plt

path = "../data/sample/en_sw.tsv"
df = pd.read_csv(path, sep="\t")
df["source_length"] = df["source"].str.len()
df["target_length"] = df["target"].str.len()
print(df.describe())
df[["source_length", "target_length"]].plot.hist(alpha=0.6, bins=8)
plt.show()
'@},
  @{Id='06'; Slug='機器學習工作流程'; Title='資料切分、洩漏、過擬合與可重現性'; Goals='正確切分 train/validation/test；辨識洩漏；固定隨機種子'; Concept=@'
訓練集用來更新參數，驗證集用來選超參數，測試集只在最後使用。重複句跨切分會讓分數虛高。時間或說話者相關資料通常要群組切分，不能只隨機抽樣。
'@; Code=@'
from low_resource_mt.data import assert_no_leakage, load_tsv, split_pairs

pairs = load_tsv("../data/sample/en_sw.tsv")
splits = split_pairs(pairs, seed=42)
assert_no_leakage(splits)
print({name: len(rows) for name, rows in splits.items()})
'@},
  @{Id='07'; Slug='文字正規化與斷詞'; Title='Regex、正規化、斷詞、詞彙表與 n-gram'; Goals='保守清理文字；比較字元與單詞 token；建立 n-gram'; Concept=@'
斷詞不是所有語言都能用空白。中文常用字元或專用斷詞器；黏著語與低資源語言適合子詞。清理規則必須與語言和任務一致，並保留原始資料以便追查。
'@; Code=@'
import re
from collections import Counter
from low_resource_mt.data import normalize_text

text = normalize_text("  自然語言  處理，真有趣！ ")
characters = [char for char in text if not char.isspace()]
bigrams = list(zip(characters, characters[1:]))
print(text)
print(Counter(bigrams).most_common(5))
print(re.findall(r"[\w]+|[^\w\s]", text))
'@},
  @{Id='08'; Slug='TFIDF基準模型'; Title='Bag-of-Words、TF-IDF、分類器與可解釋基準'; Goals='建立稀疏文字特徵；訓練基準分類器；查看重要特徵'; Concept=@'
在昂貴模型之前先做簡單基準。TF-IDF 衡量詞在文件內的重要性並降低常見詞權重；它不理解詞序與深層語意，但速度快、可解釋，常能揭露資料問題。
'@; Code=@'
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression

texts = ["good service", "thank you", "bad service", "very slow"]
labels = [1, 1, 0, 0]
vectorizer = TfidfVectorizer(ngram_range=(1, 2))
features = vectorizer.fit_transform(texts)
model = LogisticRegression(random_state=42).fit(features, labels)
print(model.predict(vectorizer.transform(["good and fast service"])))
'@},
  @{Id='09'; Slug='Embedding與語意搜尋'; Title='Embedding、相似度與跨語言表示'; Goals='理解稠密向量；計算 cosine similarity；區分單語與多語 Embedding'; Concept=@'
Embedding 把文字映射到向量空間；相近不代表事實正確，只表示模型認為語意相似。跨語言搜尋必須使用明確訓練過的多語模型，並以自己的語言與領域資料驗證。
'@; Code=@'
import numpy as np

query = np.array([1.0, 0.8, 0.1])
documents = np.array([[0.9, 0.7, 0.2], [0.1, 0.2, 1.0]])
scores = documents @ query / (np.linalg.norm(documents, axis=1) * np.linalg.norm(query))
print("相似度：", scores)
print("最佳文件索引：", int(scores.argmax()))
'@},
  @{Id='10'; Slug='PyTorch基礎'; Title='Tensor、自動微分、Dataset、DataLoader 與訓練迴圈'; Goals='建立 Tensor；理解 gradient；寫出最小訓練迴圈'; Concept=@'
神經網路訓練循環是：前向計算、loss、梯度歸零、反向傳播、更新參數。忘記 `zero_grad()` 會累積梯度。驗證時使用 `model.eval()` 與 `torch.no_grad()`。
'@; Code=@'
import torch

x = torch.tensor([[1.0], [2.0], [3.0]])
y = 2 * x + 1
model = torch.nn.Linear(1, 1)
optimizer = torch.optim.SGD(model.parameters(), lr=0.05)
for _ in range(100):
    optimizer.zero_grad()
    loss = torch.nn.functional.mse_loss(model(x), y)
    loss.backward()
    optimizer.step()
print("預測：", model(torch.tensor([[4.0]])).item())
'@},
  @{Id='11'; Slug='Seq2Seq與Attention'; Title='RNN、Encoder–Decoder、Seq2Seq 與 Attention'; Goals='理解編碼器與解碼器；看懂 teacher forcing；用權重解釋 Attention'; Concept=@'
傳統 Seq2Seq 把整句壓進固定向量，長句容易遺失資訊。Attention 讓解碼器在每個輸出步驟重新查看來源位置。Attention 權重是診斷線索，不應直接當成完整因果解釋。
'@; Code=@'
import torch

# 一個解碼狀態對三個來源 token 計算 scaled dot-product attention。
query = torch.tensor([[1.0, 0.5]])
keys = torch.tensor([[1.0, 0.0], [0.5, 1.0], [-1.0, 0.0]])
values = torch.tensor([[10.0, 0.0], [0.0, 10.0], [-5.0, 0.0]])
weights = torch.softmax(query @ keys.T / (keys.shape[-1] ** 0.5), dim=-1)
context = weights @ values
print("權重：", weights)
print("上下文：", context)
'@},
  @{Id='12'; Slug='Transformer原理'; Title='Self-Attention、位置編碼與遮罩'; Goals='計算 Q/K/V；理解多頭注意力；區分 padding 與 causal mask'; Concept=@'
Transformer 可平行處理 token，但必須加入位置資訊。Self-Attention 以 QK 相似度決定聚合 V 的比例；除以根號維度可避免 softmax 過度尖銳。解碼器用 causal mask 防止偷看未來答案。
'@; Code=@'
import math
import torch

x = torch.tensor([[1.0, 0.0], [0.0, 1.0], [1.0, 1.0]])
scores = x @ x.T / math.sqrt(x.shape[-1])
causal_mask = torch.triu(torch.full_like(scores, float("-inf")), diagonal=1)
attention = torch.softmax(scores + causal_mask, dim=-1)
print(attention)
assert torch.allclose(attention.triu(1), torch.zeros_like(attention).triu(1))
'@},
  @{Id='13'; Slug='子詞與SentencePiece'; Title='BPE、SentencePiece、未知詞與低資源斷詞'; Goals='理解子詞合併；訓練小型 SentencePiece；比較詞彙量取捨'; Concept=@'
字詞詞彙太大會造成大量未知詞，字元序列又太長。BPE／Unigram 以子詞折衷。訓練 tokenizer 只能使用訓練資料，否則會從驗證／測試集洩漏詞彙資訊。
'@; Code=@'
from pathlib import Path
import sentencepiece as spm

corpus = Path("../outputs/tokenizer_corpus.txt")
corpus.parent.mkdir(exist_ok=True)
corpus.write_text("hello world\nhabari dunia\nthank you\nasante sana\n", encoding="utf-8")
spm.SentencePieceTrainer.train(input=str(corpus), model_prefix="../outputs/demo_sp", vocab_size=24)
processor = spm.SentencePieceProcessor(model_file="../outputs/demo_sp.model")
print(processor.encode("habari dunia", out_type=str))
'@},
  @{Id='14'; Slug='Transformers與多語推論'; Title='Transformers 5、Datasets 5、OPUS-MT 與 NLLB'; Goals='安全載入預訓練模型；批次推論；理解 NLLB 語言代碼'; Concept=@'
OPUS-MT 模型小且適合單一語言方向；NLLB 涵蓋更多語言但更耗資源。模型名稱、revision、語言代碼與 tokenizer 必須記入模型卡。第一次執行需網路及磁碟空間。
'@; Code=@'
from low_resource_mt.config import LanguagePairConfig
from low_resource_mt.translator import Translator

config = LanguagePairConfig.from_yaml("../configs/language_pairs/en_sw.yaml")
translator = Translator(config)
print("將載入：", translator.model_name)
# 取消下一行註解才會下載模型：
# print(translator.translate("Where is the station?"))
'@},
  @{Id='15'; Slug='低資源翻譯策略'; Title='遷移學習、多語模型、回譯、領域調適與 LoRA'; Goals='選擇低資源策略；避免合成資料污染；理解 PEFT 的限制'; Concept=@'
優先改善資料，再調模型。常見順序是：清理與去重 → 多語預訓練模型 → 小學習率微調 → 回譯／弱監督 → PEFT。回譯資料要標記來源並控制比例；LoRA 減少可訓練參數，不代表推論模型一定更小。
'@; Code=@'
from dataclasses import dataclass

@dataclass
class Example:
    source: str
    target: str
    origin: str  # human、back_translation 或 weak_supervision

examples = [
    Example("hello", "habari", "human"),
    Example("good night", "usiku mwema", "back_translation"),
]
human_ratio = sum(item.origin == "human" for item in examples) / len(examples)
print("人工資料比例：", human_ratio)
'@},
  @{Id='16'; Slug='翻譯評估'; Title='BLEU、chrF、TER、人工評估與錯誤分析'; Goals='計算三種指標；保存 SacreBLEU 設定；設計人工評估表'; Concept=@'
BLEU 看 n-gram 精確率，chrF 對形態變化與低資源語言通常更敏感，TER 衡量編輯成本且越低越好。不同 tokenizer 與資料版本的分數不能直接比較；至少抽查名稱、數字、否定、長句與領域詞。
'@; Code=@'
from low_resource_mt.metrics import error_rows, evaluate_translation

references = ["Habari dunia", "Asante sana"]
predictions = ["Habari dunia", "Asante"]
print(evaluate_translation(predictions, references))
print(error_rows(predictions, references))
'@},
  @{Id='17'; Slug='端到端實戰'; Title='資料準備、微調、評估、保存與批次推論'; Goals='串起完整實驗；區分 smoke 與正式訓練；保存可重現紀錄'; Concept=@'
先用 sample TSV 驗證資料管線，再下載 OPUS-100 子集。`--smoke` 只證明程式能跑，不證明品質。正式訓練前記錄資料版本、seed、模型 revision、依賴、硬體與指標。
'@; Code=@'
from low_resource_mt.config import LanguagePairConfig
from low_resource_mt.data import assert_no_leakage, load_tsv, split_pairs

config = LanguagePairConfig.from_yaml("../configs/language_pairs/en_sw.yaml")
splits = split_pairs(load_tsv("../data/sample/en_sw.tsv"), seed=config.seed)
assert_no_leakage(splits)
print("資料已就緒：", {key: len(value) for key, value in splits.items()})
print("下一步在終端執行：low-resource-mt train --smoke")
'@},
  @{Id='18'; Slug='API部署與責任'; Title='FastAPI、Gradio、測試、資料卡與模型卡'; Goals='啟動 API 與 UI；理解延遲載入；完成交付前檢查'; Concept=@'
服務應先有健康檢查、輸入長度限制、明確錯誤與模型版本。健康檢查不應觸發大型下載。翻譯系統可能誤譯名稱、否定與數字，高風險用途必須保留人工覆核與回退機制。
'@; Code=@'
from fastapi.testclient import TestClient
from low_resource_mt.api import app

client = TestClient(app)
response = client.get("/health")
print(response.json())
assert response.status_code == 200
assert response.json()["model_loaded"] is False
'@}
)

function New-MarkdownCell([string]$text) {
  return @{cell_type='markdown'; metadata=@{}; source=@(($text -split "`n") | ForEach-Object { $_ + "`n" })}
}

function New-CodeCell([string]$code) {
  return @{cell_type='code'; execution_count=$null; metadata=@{}; outputs=@(); source=@(($code.Trim() -split "`n") | ForEach-Object { $_ + "`n" })}
}

foreach ($chapter in $chapters) {
  $intro = "# 第 $($chapter.Id) 章｜$($chapter.Title)`n`n## 學習目標`n`n$($chapter.Goals)`n`n> 建議先親手預測每段程式的輸出，再執行驗證。"
  $concept = "## 核心概念`n`n$($chapter.Concept.Trim())"
  $practice = @"
## 小練習

1. 修改範例中的資料，先寫下你預期的結果。
2. 將重複邏輯整理成有型別提示的函式。
3. 加入一個不合法輸入，確認錯誤訊息是否能幫你定位問題。

<details><summary>解答提示</summary>

先從最小輸入開始；用 `type()`、`len()` 或中間變數觀察資料，不要一次改動多個地方。

</details>

## 常見錯誤

- 在錯誤的虛擬環境執行，造成套件版本不同。
- 只複製輸出而沒有理解資料形狀、型別與切分來源。
- 捕捉所有例外後忽略訊息，讓真正問題被隱藏。

## 章末任務

用自己的例句重做本章範例，寫三句話記錄「我學到什麼、哪裡失敗、下一章前要補什麼」。
"@
  $cells = @((New-MarkdownCell $intro), (New-MarkdownCell $concept))
  $detail = $chapterDetails[$chapter.Id]
  if ($null -ne $detail) {
    $cells += New-MarkdownCell $detail.Prerequisites
    $cells += New-MarkdownCell $detail.Methods
  }
  $cells += New-CodeCell $chapter.Code
  if ($null -ne $detail) {
    $cells += New-MarkdownCell $detail.Walkthrough
    $cells += New-MarkdownCell $detail.Practice
  }
  $cells += New-MarkdownCell $practice
  $notebook = @{
    cells=$cells
    metadata=@{
      kernelspec=@{display_name='Python 3 (ipykernel)'; language='python'; name='python3'}
      language_info=@{name='python'; version='3.12'}
    }
    nbformat=4
    nbformat_minor=5
  }
  $filename = "$($chapter.Id)_$($chapter.Slug).ipynb"
  $json = $notebook | ConvertTo-Json -Depth 20
  [System.IO.File]::WriteAllText((Join-Path $notebookDir $filename), $json, [System.Text.UTF8Encoding]::new($false))
}

Write-Host "已產生 $($chapters.Count) 章 Notebook：$notebookDir"
