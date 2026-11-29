#!/usr/bin/env python3
# 自主学习：扫描所有占验/命例档案，统计每个断法的命中率
# 用法：python3 learn.py
import os, re, json, collections

NOTES = os.path.expanduser("~/.dsh/skills/memory/notes")
OUT = os.path.join(NOTES, "自主学习报告.md")
META = re.compile(r"<!--\s*meta\s*(.*?)-->", re.S)

def parse(path):
    txt = open(path, encoding="utf-8").read()
    m = META.search(txt)
    if not m:
        return None
    meta = {}
    for line in m.group(1).strip().split("\n"):
        if ":" not in line:
            continue
        k, v = line.split(":", 1)
        meta[k.strip()] = v.strip()
    meta["_file"] = os.path.basename(path)
    return meta

rows = []
for f in sorted(os.listdir(NOTES)):
    if not f.endswith(".md"):
        continue
    if not (f.startswith("占验") or f.startswith("命例")) or "规则" in f:
        continue
    if False:
        continue
    meta = parse(os.path.join(NOTES, f))
    if meta:
        rows.append(meta)

# 统计
stat = collections.defaultdict(lambda: {"hit": 0, "miss": 0, "half": 0, "cases": []})
for r in rows:
    verdict = r.get("判定", "").strip()
    if not verdict or verdict in ("待验", ""):
        continue
    tags = [t.strip() for t in re.split(r"[,，、]", r.get("断法术", "")) if t.strip()]
    for t in tags:
        s = stat[t]
        s["cases"].append((r.get("卦名", r["_file"]), verdict))
        if "中" in verdict and "半" not in verdict and "错" not in verdict:
            s["hit"] += 1
        elif "半" in verdict:
            s["half"] += 1
        else:
            s["miss"] += 1

def level(s):
    n = s["hit"] + s["miss"] + s["half"]
    if n < 3:
        return "样本不足"
    rate = (s["hit"] + 0.5 * s["half"]) / n
    if rate >= 0.8:
        return "可信"
    if rate >= 0.5:
        return "可用"
    return "存疑"

lines = ["# 自主学习报告", "",
         f"> 自动生成，共统计 {len([r for r in rows if r.get('判定') not in (None,'','待验')])} 个已验卦。",
         "> 同一断法样本不足 3 个时不下结论。", ""]

if not stat:
    lines.append("**目前没有已验的卦。** 反馈回来后再跑一次。")
else:
    order = {"可信": 0, "可用": 1, "存疑": 2, "样本不足": 3}
    lines += ["| 断法 | 中 | 半 | 错 | 等级 | 依据 |", "|---|---|---|---|---|---|"]
    for t, s in sorted(stat.items(), key=lambda x: (order[level(x[1])], -(x[1]["hit"] + x[1]["miss"]))):
        n = s["hit"] + s["miss"] + s["half"]
        rate = (s["hit"] + 0.5 * s["half"]) / n * 100
        lines.append(f"| {t} | {s['hit']} | {s['half']} | {s['miss']} | **{level(s)}** | {n} 例，折合命中 {rate:.0f}% |")
    # 大类聚合：按「·」前归类
    big = collections.defaultdict(lambda: {"hit":0,"miss":0,"half":0})
    for t, v in stat.items():
        k = t.split("·")[0]
        for f in ("hit","miss","half"): big[k][f] += v[f]
    # 分开：用户实战案例 vs 我自己断的
    lines += ["", "### 按起断者分开", "", "| 起断者 | 例数 | 中 | 半 | 错 |", "|---|---|---|---|---|"]
    by = collections.defaultdict(lambda: [0,0,0,0])
    for r in rows:
        v = r.get("判定","").strip()
        if v in ("","待验"): continue
        b = by[r.get("起断者","未知")]
        b[0]+=1
        if "半" in v: b[2]+=1
        elif "中" in v: b[1]+=1
        else: b[3]+=1
    for k,v in by.items():
        lines.append(f"| {k} | {v[0]} | {v[1]} | {v[2]} | {v[3]} |")
    lines += ["", "> **用户起断的案例是学习材料，不是我的成绩。** 我只从里面学规律，不拿它充命中率。", ""]

    lines += ["", "## 大类聚合", "", "| 大类 | 中 | 半 | 错 | 折合命中 |", "|---|---|---|---|---|"]
    for k, v in sorted(big.items(), key=lambda x: -(x[1]["hit"]+x[1]["half"])):
        n = v["hit"]+v["miss"]+v["half"]
        lines.append(f"| {k} | {v['hit']} | {v['half']} | {v['miss']} | {(v['hit']+0.5*v['half'])/n*100:.0f}% |")
    lines += ["", "## 反例（这些断法在这些卦上没对）", ""]
    for t, s in stat.items():
        bad = [c for c in s["cases"] if "错" in c[1] or "半" in c[1]]
        if bad:
            lines.append(f"- **{t}**：" + "；".join(f"{c[0]}（{c[1]}）" for c in bad))
    lines += ["", "## 待验（有卦没反馈）", ""]
    for r in rows:
        if r.get("判定") in (None, "", "待验"):
            lines.append(f"- {r.get('卦名', r['_file'])}")
    lines += ["", "## 现有档案（缺结构化标记的）", ""]
    missing = [f for f in os.listdir(NOTES)
               if f.endswith(".md") and (f.startswith("占验") or f.startswith("命例"))
               and not parse(os.path.join(NOTES, f))]
    for f in missing:
        lines.append(f"- {f}（需补 `<!-- meta -->` 块）")

open(OUT, "w", encoding="utf-8").write("\n".join(lines) + "\n")
print(f"扫描 {len(rows)} 个股档案，已验 {sum(1 for r in rows if r.get('判定') not in (None,'','待验'))} 个")
print(f"报告：{OUT}")
print(f"缺 meta 的档案 {len([f for f in os.listdir(NOTES) if f.endswith('.md') and (f.startswith('占验') or f.startswith('命例')) and not parse(os.path.join(NOTES,f))])} 个")
