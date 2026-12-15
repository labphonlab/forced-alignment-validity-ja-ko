# SCOPE: icphs
"""ICPhS 2027 最終稿（査読者1の指摘2・3）のための記述集計。

geminate_no_closure と vocalfry_fused の各単位について、同じ IPU 内の次の参照単位の
音素クラス（IPU 末なら IPU_END）を数え、次の単位の誤差類型・MFA ラベルも集計する。
入力は既存の results/csj_alignment_main.tsv（CSJ 実データは読まない）。出力は件数のみ。
"""
import sys
from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "results" / "csj_alignment_main.tsv"
OUT = ROOT / "results" / "review_icphs_2026-12" / "rare_class_context.tsv"
CLASSES = ["geminate_no_closure", "vocalfry_fused"]

d = pd.read_csv(SRC, sep="\t", dtype=str,
                usecols=["file_id", "ref_unit_id", "phone_class", "hyp_label", "error_type"])
d = d[d.ref_unit_id.notna()].drop_duplicates(["file_id", "ref_unit_id"])
idx = d.ref_unit_id.str.extract(r"_(\d+)_(\d+)$").astype(int)
d["ipu"], d["k"] = idx[0], idx[1]
d = d.sort_values(["file_id", "ipu", "k"]).reset_index(drop=True)
g = d.groupby(["file_id", "ipu"])
for c in ["phone_class", "hyp_label", "error_type"]:
    d["next_" + c] = g[c].shift(-1)
d["next_phone_class"] = d.next_phone_class.fillna("IPU_END")

rows = []
for cls in CLASSES:
    x = d[d.phone_class == cls]
    n = len(x)
    for var in ["next_phone_class", "error_type", "next_error_type", "next_hyp_label"]:
        sub = x if var in ("next_phone_class", "error_type") else x[x.next_phone_class == "fricative"]
        if cls != "geminate_no_closure" and var in ("next_error_type", "next_hyp_label"):
            continue
        for val, cnt in sub[var].fillna("NA").value_counts().items():
            rows.append(dict(phone_class=cls, n_units=n, variable=var,
                             subset="all" if sub is x else "next=fricative",
                             value=val, count=cnt, share=round(cnt / len(sub), 4)))
out = pd.DataFrame(rows)
out.to_csv(OUT, sep="\t", index=False)
for cls in CLASSES:
    s = out[(out.phone_class == cls) & (out.variable == "next_phone_class")]
    print(cls, int(s.n_units.iloc[0]), s.head(3)[["value", "count", "share"]].to_dict("records"))
