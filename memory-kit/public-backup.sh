#!/usr/bin/env bash
# 生成无隐私的备份包（可发到别的设备）
set -euo pipefail
M="${DSH_HOME:-$HOME/.dsh}/skills/memory"
OUT="/storage/emulated/0/Download/DSH-Go"
STAMP=$(date +%Y%m%d-%H%M)
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
mkdir -p "$OUT" "$W/memory/notes" "$W/memory/scripts" "$W/memory-kit" "$W/plugins"

# 1. 条目：排除隐私与统计
n=0
for f in "$M"/notes/*.md; do
  b=$(basename "$f")
  case "$b" in
    命例*|占验*|合婚*|断富二代*|2007男命*|戊子*|乙酉*|断法校准台账.md|自主学习报告.md|项目状态快照*|规矩用户起断*) continue ;;
    三个已验证八字命局与现实的对应.md|断寿元的方法与边界以-2007-男命为例.md|断就学与就业方位驿马配印星.md|方位不能硬套地支先断远近再谈方位.md) continue ;;
    断寿元的方法与边界以-2007-男命为例.md|断就学与就业方位驿马配印星.md) continue ;;
  esac
  cp "$f" "$W/memory/notes/"; n=$((n+1))
done
cp "$M/index.md" "$W/memory/" 2>/dev/null || true
# 索引同步剔除
for d in 命例 占验 断法校准台账 自主学习报告 项目状态快照 规矩用户起断; do
  grep -v "$d" "$W/memory/index.md" > "$W/memory/index.md.t" 2>/dev/null && mv "$W/memory/index.md.t" "$W/memory/index.md" || true
done

# 2. 脚本、工具
# 二次清洗：正文含用户生日的整篇剔除
for f in "$W"/memory/notes/*.md; do
  if grep -qE "丁亥 戊申|己亥 癸酉|2007-09-02|胶州|乙酉 乙酉|庚申 丁亥|庚寅 癸未|癸亥 己未|戊子 乙丑|戊午 丁巳|戊子 戊午|癸未 丙辰|2010-07-12|2007男|2010女|元男|元女|坤造|乾造|19岁|22岁" "$f" 2>/dev/null; then
    rm -f "$f"
  fi
done
cp "$M"/scripts/*.mjs "$M"/scripts/*.py "$W/memory/scripts/" 2>/dev/null || true
cp /root/.dsh/memory-kit/*.sh "$W/memory-kit/" 2>/dev/null || true
cp -r /root/.dsh/memory-kit/contrib "$W/memory-kit/" 2>/dev/null || true

# 3. 插件
cp -r /root/.dsh/dsh-go/plugins/local-memory "$W/plugins/" 2>/dev/null || true
rm -rf "$W/plugins/local-memory/node_modules"

# 4. 说明
cat > "$W/README.txt" <<'TXT'
大肥鱼数术记忆 · 公开版备份

内容：断法笔记 + 工具 + 插件。不含任何个人命盘与求测记录。

还原：
  bash memory-kit/restore.sh
或
  dsh plugin --profile web add plugins/local-memory

用前先看 memory/index.md。
TXT

tar -C "$W" -czf "$OUT/shushu-public-$STAMP.tar.gz" .
echo "✓ $OUT/shushu-public-$STAMP.tar.gz"
echo "  条目 $n 条，体积 $(du -h "$OUT/shushu-public-$STAMP.tar.gz"|cut -f1)"
