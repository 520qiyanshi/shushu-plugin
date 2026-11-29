#!/usr/bin/env bash
# 恢复记忆库 + 插件。两种用法：
#   bash restore.sh <备份.tar.gz>
#   bash memory-restore-*.sh            （自解压单文件，直接跑）
set -euo pipefail

DSH_HOME="${DSH_HOME:-$HOME/.dsh}"
KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SELF="$(readlink -f "${BASH_SOURCE[0]}")"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# 取到备份内容：自解压尾巴，或第一个参数给的 tar.gz
if grep -q '^__PAYLOAD_BELOW__$' "$SELF" 2>/dev/null; then
  python3 - "$SELF" "$TMP/payload.tar.gz" <<'PY'
import sys
data = open(sys.argv[1], 'rb').read()
mark = b'\n__PAYLOAD_BELOW__\n'
i = data.index(mark) + len(mark)
open(sys.argv[2], 'wb').write(data[i:])
PY
  TARBALL="$TMP/payload.tar.gz"
elif [ $# -ge 1 ] && [ -f "$1" ]; then
  TARBALL="$(readlink -f "$1")"
else
  echo "用法：bash restore.sh <备份.tar.gz>  或直接运行自解压文件" >&2
  exit 1
fi

tar -C "$TMP" -xzf "$TARBALL"
[ -f "$TMP/MANIFEST.txt" ] && sed 's/^/  /' "$TMP/MANIFEST.txt"

# 0. 保证备份文件夹存在（无论在哪台机器导入）
VAULT="/storage/emulated/0/大肥鱼数术记忆"
mkdir -p "$VAULT" 2>/dev/null && echo "✓ 备份文件夹：$VAULT"

mkdir -p "$DSH_HOME/skills" "$DSH_HOME/dsh-go/plugins"

# 1. 记忆库：合并而不是覆盖——同名条目以备份为准，本地多出来的保留
if [ -d "$TMP/skills/memory" ]; then
  mkdir -p "$DSH_HOME/skills/memory/notes" "$DSH_HOME/skills/memory/scripts"
  cp -a "$TMP/skills/memory/." "$DSH_HOME/skills/memory/"
  echo "✓ 记忆库已恢复：$(ls "$DSH_HOME/skills/memory/notes" | wc -l) 条正文"
fi

# 2. 插件：覆盖代码，再确保已装进 profile
if [ -d "$TMP/dsh-go/plugins/local-memory" ]; then
  rm -rf "$DSH_HOME/dsh-go/plugins/local-memory"
  cp -a "$TMP/dsh-go/plugins/local-memory" "$DSH_HOME/dsh-go/plugins/"
  if command -v dsh >/dev/null 2>&1; then
    dsh plugin --profile web add "$DSH_HOME/dsh-go/plugins/local-memory" >/dev/null 2>&1 \
      && echo "✓ local-memory 插件已安装" \
      || echo "！插件已放回目录，但 dsh 安装失败，请在 App 的「插件」里手动添加"
  else
    echo "！没找到 dsh 命令，插件已放回目录，稍后手动安装"
  fi
fi

# 2.5 数术原文
if [ -d "$TMP/workspace/shushu-txt" ]; then
  mkdir -p "$HOME/workspace"
  rm -rf "$HOME/workspace/shushu-txt"
  cp -a "$TMP/workspace/shushu-txt" "$HOME/workspace/"
  echo "✓ 数术原文已恢复：$(ls "$HOME/workspace/shushu-txt" | wc -l) 个文本"
fi

# 3. AGENTS.md 的记忆指引
if [ -f "$TMP/agents-memory.md" ]; then
  TARGET="$DSH_HOME/AGENTS.md"
  [ -f "$TARGET" ] || : > "$TARGET"
  if grep -q '^## 长期记忆' "$TARGET"; then
    python3 - "$TARGET" "$TMP/agents-memory.md" <<'PY'
import sys
target, src = sys.argv[1], sys.argv[2]
lines = open(target, encoding='utf-8').read().split('\n')
new = open(src, encoding='utf-8').read().rstrip('\n').split('\n')
out, skip = [], False
for line in lines:
    if line.startswith('## 长期记忆'):
        skip = True
        out.extend(new)
        out.append('')
        continue
    if skip and line.startswith('## '):
        skip = False
    if not skip:
        out.append(line)
open(target, 'w', encoding='utf-8').write('\n'.join(out).rstrip('\n') + '\n')
PY
    echo "✓ AGENTS.md 的记忆指引已更新"
  else
    printf '\n' >> "$TARGET"
    cat "$TMP/agents-memory.md" >> "$TARGET"
    echo "✓ AGENTS.md 的记忆指引已追加"
  fi
fi

echo
echo "恢复完成。现在可以说：「读一下记忆库」，或直接问我你存过的事。"
echo "备份文件夹：$VAULT（以后备份与学习成果都放这里）"
echo "插件胶囊要重启引擎后才会重新出现在输入框上方。"
