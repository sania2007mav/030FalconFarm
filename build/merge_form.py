# -*- coding: utf-8 -*-
import re
from pathlib import Path

ref = Path(r"d:\Projects\030FalconFarm\build\epf_ref18\PharmcenterLoadGoods\Forms\Форма\Ext\Form.xml").read_text(encoding="utf-8")
cur = Path(r"d:\Projects\030FalconFarm\src\cfe\Integration\DataProcessors\PharmcenterLoadGoods\Forms\Форма\Ext\Form.xml").read_text(encoding="utf-8")

def extract(pattern, text):
    m = re.search(pattern, text, re.DOTALL)
    return m.group(0) if m else ""

def replace_block(text, pattern, replacement):
    return re.sub(pattern, replacement, text, count=1, flags=re.DOTALL)

merged = ref
for attr in ("Товары", "ТоварыИзЗаказов", "АрхивныеЗаказы"):
    ref_block = extract(rf'<Attribute name="{attr}".*?</Attribute>', ref)
    cur_block = extract(rf'<Attribute name="{attr}".*?</Attribute>', cur)
    if ref_block and cur_block:
        merged = merged.replace(ref_block, cur_block, 1)

new_attrs = [
    "ДатаНачалаАрхива", "ДатаОкончанияАрхива",
    "МагазинПоступленияУТ", "СкладПоступленияУТ", "КонтрагентПоступленияУТ",
    "ИмяФайлаНакладнойУТ", "АдресФайлаНакладнойУТ", "ДокументПоступленияУТ", "СтатусНакладнойУТ",
    "СоздаватьНоменклатуруИзНакладнойУТ",
]
new_cmds = [
    "ЗаписатьШтрихкоды", "ЗаписатьШтрихкодыИзЗаказов", "СинхронизироватьОбратныеЗаказы",
    "ВыбратьФайлНакладнойУТ", "ЗагрузитьНакладнуюУТВПоступление",
]

attrs_add = "\n".join(extract(rf'<Attribute name="{n}".*?</Attribute>', cur) for n in new_attrs)
cmds_add = "\n".join(extract(rf'<Command name="{n}".*?</Command>', cur) for n in new_cmds)

merged = replace_block(merged, r'(\s*</Attributes>)', "\n" + attrs_add + r"\1")
merged = replace_block(merged, r'(\s*</Commands>)', "\n" + cmds_add + r"\1")

pages = ["СтраницаНоменклатура", "СтраницаЗаказы", "СтраницаОбратныеЗаказы"]
include_ut = True
if include_ut:
    pages.append("СтраницаНакладнаяУТ")

for page in pages:
    ref_page = extract(rf'<Page name="{page}".*?</Page>', merged)
    cur_page = extract(rf'<Page name="{page}".*?</Page>', cur)
    if cur_page:
        if ref_page:
            merged = merged.replace(ref_page, cur_page, 1)
        elif page == "СтраницаНакладнаяУТ":
            merged = re.sub(r'(\s*</ChildItems>\s*</Pages>)', "\n" + cur_page + r"\1", merged, count=1)

# Ссылочные реквизиты: в ref18 после выгрузки часто xs:string — берём типы из актуального cur.
for attr in ("ВидНоменклатуры", "ВидЦены"):
    cur_block = extract(rf'<Attribute name="{attr}".*?</Attribute>', cur)
    ref_block = extract(rf'<Attribute name="{attr}".*?</Attribute>', merged)
    if cur_block and ref_block:
        merged = merged.replace(ref_block, cur_block, 1)

text = merged.lstrip("\ufeff")
out = Path(r"d:\Projects\030FalconFarm\build\Form_merged.xml")
out.write_text(text, encoding="utf-8")
print(f"Written {out} ({len(text)} chars)")
