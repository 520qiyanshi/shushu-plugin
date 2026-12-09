#!/usr/bin/env bash
# 把本地资料库同步到 GitHub 仓库（自动排除隐私与统计结论）
set -euo pipefail
REPO="${REPO:-/root/workspace/fish-shushu-repo}"
M="${DSH_HOME:-$HOME/.dsh}/skills/memory"
cd "$REPO"

# 1. 清空 notes 后重拷（保持仓库与本地一致）
rm -rf memory/notes
mkdir -p memory/notes
for f in "$M"/notes/*.md; do
  b=$(basename "$f")
  case "$b" in
    命例*|占验*|合婚*|断富二代*|2007男命*|戊子*|乙酉*) continue ;;   # 个人命盘与占验：永不上传
    三个已验证八字命局与现实的对应.md|断寿元的方法与边界以-2007-男命为例.md|断就学与就业方位驿马配印星.md|方位不能硬套地支先断远近再谈方位.md) continue ;;
    断法校准台账.md|自主学习报告.md|项目状态快照*) continue ;;  # 纯统计与内部状态（数字不放）
    规矩用户起断*) continue ;;  # 内部口径说明
  esac
  # 正文含隐私关键词的整篇剔除
  grep -qE "丁亥 戊申|己亥 癸酉|乙酉 乙酉|庚寅 癸未|癸亥 己未|戊子 乙丑|戊午 丁巳|戊子 戊午|癸未 丙辰|2007-09-02|胶州|2010-07-12|2007男|2010女|元男|元女|坤造|乾造|19岁|22岁" "$f" 2>/dev/null && continue
  case "$b" in
    实战规律*|我的断法*|我的偏差*|案例复盘*)
      # 结论可以放，数字要抹掉
      grep -vE "折合命中|命中率|[0-9]+ ?例，折合|中 [0-9]+ ?· ?半 [0-9]+ ?· ?错 [0-9]+|\| [0-9]+ \| [0-9]+ \| [0-9]+ \|" "$f" > "memory/notes/$b"
      ;;
    *) cp "$f" memory/notes/ ;;
  esac
done
rm -rf memory/notes/pending memory/notes/conflict memory/notes/contrib
cp "$M/index.md" memory/index.md

# 2. 索引同步剔除
for d in 命例 占验 规矩用户起断 断法校准台账 自主学习报告 项目状态快照; do
  grep -v "$d" memory/index.md > memory/index.md.tmp && mv memory/index.md.tmp memory/index.md
done

# 3. 工具与插件
cp "$M"/scripts/*.mjs "$M"/scripts/*.py memory/scripts/ 2>/dev/null || true
cp /root/.dsh/memory-kit/*.sh memory-kit/ 2>/dev/null || true
cp /root/.dsh/memory-kit/contrib/*.sh /root/.dsh/memory-kit/contrib/*.py memory-kit/contrib/ 2>/dev/null || true
rm -rf plugins/local-memory && cp -r /root/.dsh/dsh-go/plugins/local-memory plugins/

echo "同步完成：条目 $(ls memory/notes | wc -l) 条"
