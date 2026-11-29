# DSH 数术插件 · Shushu Plugin

一套**可携带的数术知识库**：一条一文件的断法笔记 + 一个能把它接进 AI 对话的插件 + 一套自我校准的学习机制。

不是书库，是**消化过的笔记**。

## 它解决什么问题

术数资料多、说法互相打架、学了记不住、断了不知道对错。

这个库做四件事：

1. **存成一条一条**：一个主题一个 `.md`，带关键词，随时可按需加载
2. **接进对话**：`local-memory` 插件在输入框上方列条目，点一条就把路径插进对话
3. **自我校准**：每个卦建档、反馈回填、脚本统计命中率，**只在实战反馈后改断法**
4. **可携带**：打成一个自解压文件，换设备跑一下全套就回来

## 目录

```
memory/
  index.md            索引：标题 · 关键词 · 摘要
  notes/              正文，一条一文件
  scripts/
    memory.mjs        增删查
    learn.py          断法命中率统计
memory-kit/
  backup.sh           打包（含自解压单文件）
  restore.sh          恢复 / 在新设备安装
  contrib/
    export.sh         导出贡献包（自动剔除个人命例与占验）
    audit.py          审核他人贡献包
    merge.sh          合并（冲突不入库）
plugins/local-memory/ 手机端插件
```

## 适配不同 DSH 宿主

**按宿主提供的能力分两个包，不是按设备分。**

| 包 | 适配宿主 | 机制 | 能力 |
|---|---|---|---|
| `plugins/local-memory` | **dsh-go**（手机 App） | `dshGo` 清单 | 原生 UI：胶囊、状态条、面板 |
| `plugins/web-memory` | **DSH 通用**（Desktop / Web / 社区版） | Cordis bundle | 注册 `shushu_search`、`shushu_read` 工具 |

**为什么是两种形态**：宿主给的接口不一样。

- dsh-go 有桥接层（`ctx.dshGo`），能占 UI 座位 → 做成点按式
- 通用 DSH 只给 tools/agent 接口 → 做成工具式，由模型自己检索

**适配版本**：DSH 0.2.x（`engines: >=0.2.1-rc.2 <0.3.0-0`）

```sh
# dsh-go 宿主
dsh plugin --profile web add ./local-memory-1.1.0.tgz

# 通用 DSH 宿主
dsh plugin --profile web add ./shushu-web-1.0.0.tgz

# 从插件市场（自动识别宿主）
# 索引：https://raw.githubusercontent.com/520qiyanshi/shushu-plugin/master/index.json
```

## 公版古籍原文

`classics/` 里放了 **21 种公版六壬古籍原文**（OCR 文本，可能有错字，仅供检索）。

只收古人原文，不收任何现代整理本、白话译注、图解本。详见 [classics/README.md](classics/README.md)。

## 数据在哪：AI 那边一个库，手机这边一个文件夹

分两处，别搞混：

### 1️⃣ AI 里的资料库（数据库本体）

```
~/.dsh/skills/memory/
├── index.md        索引：标题 · 关键词 · 摘要
├── notes/          正文，一条一个 .md（当前 75 条）
└── scripts/        memory.mjs（增删查）· learn.py（命中率统计）
```

**这是 AI 真正在读的东西。** 你问「你忘了吗」，它就来这里查索引、读正文。

⚠️ 这个目录在 App 的私有区，**手机文件管理器里看不到**，只有 AI 自己能读写。

### 2️⃣ 手机里的备份文件夹（你能看见的那份）

```
/storage/emulated/0/数术资料记忆/
├── memory-restore-*.sh    单文件全套（换手机跑一下就能重建）
├── memory-backup-*.tar.gz 普通备份包
├── contrib/               你导出的贡献包
└── 版权分类速查.md         哪些书能发、哪些不能
```

**这个用文件管理器直接能打开、能复制、能发微信。**

### 两者的关系

```
        AI 断卦时实时读
              ↓
   ~/.dsh/skills/memory/  ←──────────┐
        （数据库）                    │
              │ backup.sh             │ restore.sh
              ↓                       │ 或 install.sh
   /storage/emulated/0/数术资料记忆/   │
        （备份文件夹）                │
              └───────────────────────┘
```

- **备份**：把资料库打包，落到手机文件夹
- **恢复**：从手机文件夹读出来，写回资料库
- **换设备**：新手机跑那个 `.sh`，两处一起建好

### 一句话记住

| 你想干什么 | 去哪 |
|---|---|
| 让 AI 想起来 | 直接问，它去 `~/.dsh/skills/memory/` 查 |
| 手机里找备份 | `/storage/emulated/0/数术资料记忆/` |
| 发给别人 / 存网盘 | 把那个 `memory-restore-*.sh` 拷出来（13 MB） |

## 快速开始

### 装

```sh
bash memory-restore-YYYYMMDD-HHMM.sh
```

它会自动：

- 建备份文件夹 `/storage/emulated/0/数术资料记忆`
- 配资料库到 `~/.dsh/skills/memory`
- 装 `local-memory` 插件
- 写全局规则

### 记一条

```sh
node memory/scripts/memory.mjs add "标题" 关键词1,关键词2 <<'EOF'
正文
EOF
```

### 查

```sh
node memory/scripts/memory.mjs search 应期
```

### 统计断法准头

```sh
python3 memory/scripts/learn.py
```

## 断法校准机制

每个占验/命例档案头部有结构化标记：

```
<!-- meta
卦名: 20261129-元旦能否见面
类型: 六壬
断法术: 初传空亡, 中传青龙合, 末传本命贵人
结论: 能见但元旦不顺
实际: （反馈后填）
判定: 中 / 半中 / 错
-->
```

`learn.py` 扫描全部档案，按断法统计：

- **样本不足 3 例 → 不下结论**
- 命中 ≥80% → 可信；50–80% → 可用；<50% → 存疑
- 反例单独列出，不因多数对就盖过去

## 贡献与反馈

**断错了怎么告诉我、你的备份怎么发过来**，都写在 [FEEDBACK.md](FEEDBACK.md)。

> ⚠️ **所有提交的反馈与资料都要经过人工审核，才会并入蓝本。**
> 不是自动合并：先落 `notes/pending/`（待审区），逐条核对真实性、完整性、归因，
> 同类断法攒够 3 例才动断法。没通过的不删，留作旁证。

## 贡献

欢迎提交**你自己写的东西**，不接受整章转录。

```sh
# 导出（自动剔除命例与占验，加署名，抹联系方式）
bash memory-kit/contrib/export.sh
```

维护者会先审再合：

```sh
python3 memory-kit/contrib/audit.py 你的包.tar.gz   # 先看
bash memory-kit/contrib/merge.sh 你的包.tar.gz      # 再合
```

## 边界

- **不收录受版权保护的现代整理本原文**（叶飘然、林烽、徐伟刚、刘科乐、北海闲人等的著作只作为参考，收录的是自己消化后写的条目）
- **不收录个人命盘与求测记录**
- 引用古籍给书名卷次，不整段搬

## 许可

笔记部分 CC BY-NC-SA 4.0；脚本 MIT。
