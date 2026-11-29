#!/usr/bin/env bash
# 导出可公开的贡献包（脱敏）：只含 notes 里的知识条目，剔除个人命盘与真实姓名
set -euo pipefail
DSH_HOME="${DSH_HOME:-$HOME/.dsh}"
M="$DSH_HOME/skills/memory"
VAULT="/storage/emulated/0/大肥鱼数术记忆"
OUT="$VAULT/contrib"
STAMP=$(date +%Y%m%d-%H%M)
KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT

mkdir -p "$WORK/memory/notes" "$OUT"

# 只导出「知识类」条目：断法、书、方法、规则、台账
for f in "$M"/notes/*.md; do
  b=$(basename "$f")
  case "$b" in
    命例*|占验*) continue ;;          # 个人命盘与个案：不导出
  esac
  cp "$f" "$WORK/memory/notes/"
done

# 统计报告与索引也带上（不含个人卦）
for f in index.md index.md 自主学习报告.md 断法校准台账.md; do
  [ -f "$M/$f" ] && cp "$M/$f" "$WORK/memory/" || true
done

# 加署名标记
python3 "$KIT/add_sig.py" "$WORK"/memory/notes/*.md

# 脱敏扫描：把手机号/微信/QQ 替换掉
find "$WORK" -name '*.md' -exec sed -i -E 's/1[3-9][0-9]{9}/[手机号]/g; s/(微信|QQ)[:：]?[A-Za-z0-9_-]{5,}/[联系方式]/g' {} +

cat > "$WORK/贡献说明.txt" <<'TXT'
大肥鱼数术记忆 · 贡献包
内容：知识条目（断法/书目/方法/台账），不含个人命盘与个案。
提交方式：把本 tar.gz 发回维护者，或提 PR。
TXT

tar -C "$WORK" -czf "$OUT/fish-contrib-$STAMP.tar.gz" .
echo "✓ 贡献包：$OUT/fish-contrib-$STAMP.tar.gz"
echo "  条目数：$(ls "$WORK/memory/notes" | wc -l)（已剔除命例与占验）"
