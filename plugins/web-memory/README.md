# shushu-web · DSH 通用版（Cordis 宿主）

适配 **DSH 通用宿主**（Desktop / Web / 社区版）的版本：注册两个只读工具，让 agent 直接查本机数术资料库。

| 工具 | 作用 |
|---|---|
| `shushu_search` | 按关键词检索条目，返回文件名与摘要 |
| `shushu_read` | 读某条目全文 |

资料库路径：`$DSH_HOME/skills/memory/`（索引 `index.md` + 正文 `notes/`）。

## 与手机版的区别

| | 手机版 `plugins/local-memory` | 电脑版 `plugins/web-memory` |
|---|---|---|
| 宿主 | dsh-go 原生界面 | DSH Desktop / Web |
| 形态 | 输入框上方胶囊、状态条、面板 | agent 工具（可被模型调用） |
| 交互 | 用户点条目 → 路径插入对话 | 模型自己检索 → 直接读 |

两个版本共用同一套资料库，可同时安装。

## 安装

```sh
dsh plugin --profile web add git+https://github.com/520qiyanshi/shushu-plugin.git#<commit>&path:/plugins/web-memory
```

## 许可

MIT
