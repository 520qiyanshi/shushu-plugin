#!/usr/bin/env bash
# 从仓库直接安装到本机（不需要备份包）
set -euo pipefail
DSH_HOME="${DSH_HOME:-$HOME/.dsh}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT="/storage/emulated/0/大肥鱼数术记忆"

echo "→ 安装到 $DSH_HOME"
mkdir -p "$DSH_HOME/skills/memory/notes" "$DSH_HOME/dsh-go/plugins" "$VAULT"

# 1. 条目：合并，不覆盖本地已有
n=0
for f in "$ROOT"/memory/notes/*.md; do
  b=$(basename "$f")
  [ -f "$DSH_HOME/skills/memory/notes/$b" ] && continue
  cp "$f" "$DSH_HOME/skills/memory/notes/"; n=$((n+1))
done
cp -n "$ROOT/memory/index.md" "$DSH_HOME/skills/memory/" 2>/dev/null || true
cp "$ROOT"/memory/scripts/* "$DSH_HOME/skills/memory/scripts/" 2>/dev/null || {
  mkdir -p "$DSH_HOME/skills/memory/scripts"; cp "$ROOT"/memory/scripts/* "$DSH_HOME/skills/memory/scripts/"; }
echo "✓ 新增条目 $n 条"

# 2. 插件
rm -rf "$DSH_HOME/dsh-go/plugins/local-memory"
cp -r "$ROOT/plugins/local-memory" "$DSH_HOME/dsh-go/plugins/"
if command -v dsh >/dev/null 2>&1; then
  dsh plugin --profile web add "$DSH_HOME/dsh-go/plugins/local-memory" >/dev/null 2>&1 \
    && echo "✓ 插件已安装" || echo "！插件目录已放好，请在 App 里手动添加"
fi

# 3. 工具
mkdir -p "$DSH_HOME/memory-kit"
cp -r "$ROOT"/memory-kit/* "$DSH_HOME/memory-kit/" 2>/dev/null || true
chmod +x "$DSH_HOME/memory-kit/"*.sh "$DSH_HOME/memory-kit/contrib/"*.sh 2>/dev/null || true
echo "✓ 工具已就位"

echo
echo "备份文件夹：$VAULT"
echo "用法：node $DSH_HOME/skills/memory/scripts/memory.mjs search 关键词"
