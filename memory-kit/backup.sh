#!/usr/bin/env bash
# 生成记忆库 + 插件的完整备份包，并打包成一个自解压恢复文件。
# 用法：bash backup.sh [输出目录]  默认存到 /storage/emulated/0/大肥鱼数术记忆
set -euo pipefail

DSH_HOME="${DSH_HOME:-$HOME/.dsh}"
KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT="${MEMORY_VAULT:-/storage/emulated/0/大肥鱼数术记忆}"
if [ -d "$VAULT" ] && touch "$VAULT/.w" 2>/dev/null; then rm -f "$VAULT/.w"; else VAULT="$KIT/dist"; fi
OUT="${1:-$VAULT}"
STAMP="$(date +%Y%m%d-%H%M%S)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

mkdir -p "$OUT" "$WORK/skills" "$WORK/dsh-go/plugins"

# 1. 记忆库（索引 + 正文 + 脚本 + 技能说明）
if [ -d "$DSH_HOME/skills/memory" ]; then
  cp -a "$DSH_HOME/skills/memory" "$WORK/skills/"
else
  echo "警告：没有 $DSH_HOME/skills/memory" >&2
fi

# 2. 插件本体
if [ -d "$DSH_HOME/dsh-go/plugins/local-memory" ]; then
  cp -a "$DSH_HOME/dsh-go/plugins/local-memory" "$WORK/dsh-go/plugins/"
else
  echo "警告：没有 local-memory 插件目录" >&2
fi

# 3. AGENTS.md 里的「长期记忆」一节（恢复时追加回去）
AWK_OK=0
if [ -f "$DSH_HOME/AGENTS.md" ] && grep -q '^## 长期记忆' "$DSH_HOME/AGENTS.md"; then
  awk '/^## 长期记忆/{f=1} f' "$DSH_HOME/AGENTS.md" > "$WORK/agents-memory.md"
  AWK_OK=1
fi

# 3.5 数术资料原文（提取好的纯文本，约 5.7MB）
SRC_TXT="${SHUSHU_TXT:-$HOME/workspace/shushu-txt}"
if [ -d "$SRC_TXT" ]; then
  mkdir -p "$WORK/workspace"
  cp -a "$SRC_TXT" "$WORK/workspace/"
fi

# 4. 清单
{
  echo "memory-backup $STAMP"
  echo "host $(uname -srm 2>/dev/null || echo unknown)"
  echo "entries $(grep -c '^- \[' "$DSH_HOME/skills/memory/index.md" 2>/dev/null || echo 0)"
  echo "shushu_txt $([ -d "$SRC_TXT" ] && ls "$SRC_TXT" | wc -l || echo 0) files"
  echo "agents_memory_section $AWK_OK"
  echo "plugin local-memory $(node -e "console.log(require('$DSH_HOME/dsh-go/plugins/local-memory/package.json').version)" 2>/dev/null || echo unknown)"
} > "$WORK/MANIFEST.txt"

TARBALL="$OUT/memory-backup-$STAMP.tar.gz"
tar -C "$WORK" -czf "$TARBALL" .

# 5. 自解压单文件：把这个文件丢给对方，跑一下就能恢复
SELF="$OUT/memory-restore-$STAMP.sh"
cp "$KIT/restore.sh" "$SELF"
printf '\nexit 0\n__PAYLOAD_BELOW__\n' >> "$SELF"
cat "$TARBALL" >> "$SELF"
chmod +x "$SELF"

echo "备份包：$TARBALL"
echo "自解压：$SELF"
du -h "$TARBALL" "$SELF" | sed 's/^/  /'
