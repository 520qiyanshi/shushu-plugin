# GitHub 仓库与发布流程（已建私有仓）

> 存入 2026-11-29

## 仓库

- **地址**：https://github.com/520qiyanshi/dafeiyu-shushu-memory
- **账号**：520qiyanshi（gh 已登录，凭据在 `~/.config/gh/hosts.yml`）
- **状态**：**private**（首次推送故意先私有，确认内容无误后再改 public）
- **首次提交**：`3ad59a0 初始提交：数术资料记忆（73 条知识条目 + 插件 + 校准工具）`

## 本地准备目录

`/root/workspace/fish-shushu-repo/` —— 已 git init、已配 remote、可重复推送。

## 推送前必做三件事

1. **跑 `.gitignore` 检查**：`命例*`、`占验*`、`shushu-txt/`、`*.pdf` 一个都不能进
2. **列文件清单**：`find . -type f -not -path "./.git/*" | wc -l`，跟记忆库里该发的条目数对得上
3. **建私有仓**：先 private，后 public

## 同步新条目的流程

```sh
cd /root/workspace/fish-shushu-repo
# 从记忆库同步（保留 .gitignore 规则）
cp -n ~/.dsh/skills/memory/notes/*.md memory/notes/ 2>/dev/null
cp ~/.dsh/skills/memory/index.md memory/
git add -A && git commit -m "同步：新增 N 条" && git push
```

⚠️ **`cp` 会连 `命例*`/`占验*` 一起拷进来**——同步后必须 `git status` 看一遍，被 .gitignore 挡住的会显示为 ignored，不挡的必须手动删。

## 改公开

```sh
gh repo edit --visibility public --accept-visibility-change-consequences
```

改之前确认：条目里没有个人命盘、没有现代书原文。
