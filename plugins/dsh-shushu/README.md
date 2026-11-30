# local-memory · 记忆库

dsh-go 手机 App 的原生插件：把用户存下的资料条目列在输入框上方，点一条就把它的路径插进对话，配合同名 `memory` 技能使用。

## 装了什么

| 位置 | 内容 |
|---|---|
| 输入框上方 | 「记忆」胶囊 + 「记忆 N 条」状态条 |
| 面板 | 记忆库（全部功能 / 聊天页插件弹层） |
| 点一条条目 | 把「读一下记忆条目『标题』（路径）」插进输入框，**不自动发送** |

数据存在 `$DSH_HOME/skills/memory/`：`index.md` 索引，`notes/*.md` 正文。插件只读不写，不联网，不存密钥。

## 安装

```sh
dsh plugin --profile web add local-memory
```

或从 tarball：

```sh
dsh plugin --profile web add ./local-memory-1.0.0.tgz
```

## 记忆库配套

插件只负责"看见和插入"，真正的内容格式由 `memory` 技能定义：一条一个 md 文件，索引一行一条。用 `scripts/memory.mjs` 增删查。

## 版本

- 1.0.0 — 胶囊、状态条、面板、点选插入。

## 许可

MIT
