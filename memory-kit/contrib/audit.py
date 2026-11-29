#!/usr/bin/env python3
# 审核别人发来的贡献包：筛出「可能整章转录」的条目，交人裁定
# 用法：python3 audit.py <contrib.tar.gz>
import sys, os, tarfile, tempfile, re

# 大段原文的典型标记
RAW_MARKS = ["【原文】", "原文：", "原文:", "摘录：", "转录", "全文如下", "以下是原书"]
PROTECTED = ["叶飘然", "林烽", "徐伟刚", "刘科乐", "北海闲人", "沐尘", "明镜",
             "梁湘润", "曹福京", "李峰", "贺云飞", "左门长", "刘大钧", "刘玉建",
             "五顿", "南夏", "白鹤鸣", "于公", "许颐平"]

def audit(pkg):
    tmp = tempfile.mkdtemp()
    with tarfile.open(pkg) as t:
        t.extractall(tmp, filter="data") if hasattr(tarfile, "data_filter") else t.extractall(tmp)
    src = os.path.join(tmp, "memory", "notes")
    if not os.path.isdir(src):
        print("包里没有 memory/notes/，不是有效贡献包"); return

    rows = []
    for f in sorted(os.listdir(src)):
        if not f.endswith(".md"): continue
        txt = open(os.path.join(src, f), encoding="utf-8").read()
        n = len(txt)
        flags = []

        # 1. 篇幅异常：单条超过 6000 字，多半是整章搬过来
        if n > 6000:
            flags.append(f"篇幅异常 {n} 字，疑似整章转录")

        # 2. 出现原文标记且标记后有大段
        for m in RAW_MARKS:
            i = txt.find(m)
            if i >= 0 and len(txt) - i > 1500:
                flags.append(f"含「{m}」且其后 {len(txt)-i} 字")
                break

        # 3. 署名
        if "<!-- contrib" not in txt:
            flags.append("缺贡献者署名（来源不明）")

        # 4. 提到了受版权作者——只作提示，不当风险
        hit = [k for k in PROTECTED if k in txt]
        if hit:
            flags.append("提及：" + "、".join(hit[:3]) + "（仅提示，非风险）")

        risk = any(("篇幅异常" in x) or ("含「" in x) for x in flags)
        level = "需人工看" if risk else ("提示" if flags else "干净")
        rows.append((level, f, n, flags))

    order = {"需人工看": 0, "提示": 1, "干净": 2}
    rows.sort(key=lambda r: (order[r[0]], -r[2]))
    from collections import Counter
    c = Counter(r[0] for r in rows)
    print(f"共 {len(rows)} 条 —— 需人工看 {c['需人工看']} · 提示 {c['提示']} · 干净 {c['干净']}\n")
    for level, f, n, flags in rows:
        if level == "干净": continue
        if level == "需人工看":
            print(f"[!] {f}（{n} 字）")
            for fl in flags:
                if "仅提示" not in fl: print("     ·", fl)
    print("\n「提示」类只是提到了受版权作者，不构成问题。")
    print("「需人工看」的条目，合并后请逐条确认是不是整章搬来的。")

if __name__ == "__main__":
    audit(sys.argv[1])
