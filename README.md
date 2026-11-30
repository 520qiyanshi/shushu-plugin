<div align="center">

# 数术插件

**DSH · 六壬与八字知识库**

<sub>一条一文件 · 可检索 · 可回溯 · 可携带</sub>

<br>

![License](https://img.shields.io/badge/license-MIT%20%2B%20CC%20BY--NC--SA-1f6feb?style=flat-square)
![DSH](https://img.shields.io/badge/DSH-%E2%89%A5%200.2.1-6e40c9?style=flat-square)
![Entries](https://img.shields.io/badge/entries-%E8%BF%91%E7%99%BE%E6%9D%A1-238636?style=flat-square)
![Classics](https://img.shields.io/badge/classics-25%20%E7%A7%8D-9e6a03?style=flat-square)

</div>

---

<div align="center">

> **不是书库。是消化过的笔记。**

</div>

市面上的术数资料，多而杂。同一件事，十本书十种说法；同一句话，三家注三种解。学的人不缺资料，缺的是**把资料嚼碎、分装、能随时取用**的东西。

这个库做四件事：

**一** · 把知识拆成一条一条，一条一个文件，带关键词
**二** · 接进对话，让 AI 随时能调
**三** · 每条留痕，日后能查、能比对
**四** · 打成一个文件，换设备跑一下全套就回来

---

## 一 · 三个部件

<table>
<tr>
<td width="33%" valign="top">

**◈ 资料库**

`memory/notes/`

一条一文件。断法、取象、课体、书目考据——各归各位。

</td>
<td width="33%" valign="top">

**◈ 插件**

`plugins/`

手机端点条目插入对话；桌面上让模型自己检索。

</td>
<td width="33%" valign="top">

**◈ 工具**

`memory-kit/`

打包、恢复、审核、合并。一条命令。

</td>
</tr>
</table>

---

## 二 · 目录

```
.
├── classics/            公版古籍原文 · 25 种
├── memory/
│   ├── index.md         索引：标题 · 关键词 · 摘要
│   ├── notes/           正文，一条一文件
│   └── scripts/         memory.mjs · learn.py
├── memory-kit/
│   ├── backup.sh        打包为单文件自解压
│   ├── restore.sh       恢复 / 新机安装
│   └── contrib/         导出 · 审核 · 合并 · 同步
└── plugins/
    ├── local-memory/    dsh-go 原生
    └── web-memory/      通用 Cordis
```

---

## 三 · 上手

### 安装

```sh
git clone https://github.com/520qiyanshi/shushu-plugin.git
cd shushu-plugin && bash install.sh
```

它会：建备份目录 · 合并资料库 · 装插件 · 补规则。

### 检索

```sh
node memory/scripts/memory.mjs search 应期
```

### 新增

```sh
node memory/scripts/memory.mjs add "标题" 关键词1,关键词2 <<'EOF'
正文
EOF
```

---

## 四 · 适配两种宿主

<table>
<tr><th>包</th><th>宿主</th><th>机制</th></tr>
<tr>
<td><code>local-memory</code></td>
<td>dsh-go（手机 App）</td>
<td><code>dshGo</code> 清单 → 胶囊 · 状态条 · 面板</td>
</tr>
<tr>
<td><code>web-memory</code></td>
<td>DSH 通用（Desktop / Web / 社区版）</td>
<td>Cordis bundle → 注册检索工具</td>
</tr>
</table>

宿主给的接口不同，形态才不同——**不是按设备分，是按能力分。**

---

## 五 · 公版古籍

`classics/` 收录 **25 种**已进入公有领域的六壬与命理古籍：

<div align="center">

<sub>六壬大全 · 注解大六壬指南 · 大六壬心镜 · 轨限照心神鑑经 · 大六壬探原 · 六壬粹言 · 壬学琐记 · 银河棹 · 一字诀玉连环 · 神定经 · 金柜经 · 九天中黄经 · 五变中黄经 · 开云观月经 · 鬼科窍 · 神书 · 类集 · 惊神赋 · 苗公射覆 · 东方朔射覆 · 渊海子平 · 神峰通考 · 滴天髓 · 兰台妙选 · 三命指迷赋</sub>

</div>

> 只收古人原文。不收任何现代整理本、白话译注、图解本。
>
> 文本多为 OCR 所得，可能有错字——**用于检索，不作引用底本。**

---

## 六 · 边界

<table>
<tr><td width="50%" valign="top">

**收录**

- 古籍导读与版本考据
- 断法原理与方法对比
- 取象、课体、神煞体系
- 书目谱系与学习次第

</td>
<td width="50%" valign="top">

**不收**

- 个人命盘与求测记录
- 现代著作原文
- 具体统计与命中率
- 未经验证的断言

</td>
</tr>
</table>

---

## 七 · 参与

**断错了怎么讲、你的东西怎么发过来**——见 [FEEDBACK.md](FEEDBACK.md)。

> 所有提交的反馈与资料，都经人工审核后才并入。不是自动合并。

---

<div align="center">

<sub>

**问「物」的卦敢下死断，问「人」的卦只断事件、不断心思。**

</sub>

<br>

<sub>MIT · CC BY-NC-SA 4.0</sub>

</div>
