#!/usr/bin/env bash
# 合并他人的贡献包：只取 notes，去重，冲突另存不入库
set -euo pipefail
DSH_HOME="${DSH_HOME:-$HOME/.dsh}"
M="$DSH_HOME/skills/memory"
WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT
PKG="${1:?用法: merge.sh <contrib.tar.gz>}"
tar -C "$WORK" -xzf "$PKG"
SRC="$WORK/memory/notes"; [ -d "$SRC" ] || { echo "包里没有 notes/"; exit 1; }

new=0; same=0; conflict=0
mkdir -p "$M/notes/contrib" "$M/notes/conflict"
for f in "$SRC"/*.md; do
  b=$(basename "$f")
  if [ ! -f "$M/notes/$b" ]; then
    cp "$f" "$M/notes/contrib/$b"; new=$((new+1))
  elif cmp -s "$f" "$M/notes/$b"; then
    same=$((same+1))
  else
    cp "$f" "$M/notes/conflict/$b"; conflict=$((conflict+1))
  fi
done
echo "新增 $new · 重复 $same · 冲突 $conflict（冲突放在 notes/conflict/，人工裁决）"
