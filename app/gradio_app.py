"""執行方式：python app/gradio_app.py"""

import gradio as gr

from low_resource_mt.config import LanguagePairConfig
from low_resource_mt.translator import Translator

translator = Translator(LanguagePairConfig.from_yaml("configs/language_pairs/en_sw.yaml"))


def translate(text: str) -> str:
    if not text.strip():
        return "請先輸入文字。"
    try:
        return translator.translate(text).translation
    except (ValueError, RuntimeError) as exc:
        return f"翻譯失敗：{exc}"


demo = gr.Interface(
    fn=translate,
    inputs=gr.Textbox(label="English", lines=4),
    outputs=gr.Textbox(label="Kiswahili", lines=4),
    title="低資源語言翻譯示範",
    description="第一次執行會下載開源模型，請耐心等候。",
)

if __name__ == "__main__":
    demo.launch()

