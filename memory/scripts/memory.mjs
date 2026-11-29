#!/usr/bin/env node
// 记忆库小工具：list / search / add / rm
// 用法：
//   node memory.mjs list
//   node memory.mjs search 关键词
//   node memory.mjs add "标题" 关键词1,关键词2 < 正文(- 表示读 stdin)
//   node memory.mjs rm "标题"
import { readFileSync, writeFileSync, readdirSync, existsSync, mkdirSync, unlinkSync } from 'node:fs'
import { join, dirname } from 'node:path'
import { fileURLToPath } from 'node:url'

const ROOT = dirname(dirname(fileURLToPath(import.meta.url)))
const NOTES = join(ROOT, 'notes')
const INDEX = join(ROOT, 'index.md')
mkdirSync(NOTES, { recursive: true })

const slug = (s) => s.trim().toLowerCase()
  .replace(/[\s/\\]+/g, '-')
  .replace(/[^\p{L}\p{N}._-]/gu, '')
  .slice(0, 60) || `note-${Date.now()}`

const readIndex = () => existsSync(INDEX) ? readFileSync(INDEX, 'utf8') : '# 记忆索引\n'

function list() {
  console.log(readIndex())
}

function search(kw) {
  const words = kw.split(/[\s,，]+/).filter(Boolean)
  const hits = []
  for (const f of readdirSync(NOTES)) {
    if (!f.endsWith('.md')) continue
    const body = readFileSync(join(NOTES, f), 'utf8')
    const score = words.reduce((n, w) => n + (body.toLowerCase().split(w.toLowerCase()).length - 1), 0)
    if (score > 0) hits.push([score, f, body.split('\n').slice(0, 3).join(' ').slice(0, 120)])
  }
  hits.sort((a, b) => b[0] - a[0])
  if (!hits.length) return console.log('没有匹配的条目。')
  for (const [score, f, head] of hits) console.log(`${score}\tnotes/${f}\t${head}`)
}

function add(title, keywords) {
  if (!title) { console.error('缺标题'); process.exit(1) }
  const body = readFileSync(0, 'utf8').trim()
  if (!body) { console.error('正文是空的，用 heredoc 或管道传入'); process.exit(1) }
  const name = slug(title)
  const file = join(NOTES, `${name}.md`)
  const date = new Date().toISOString().slice(0, 10)
  writeFileSync(file, `# ${title}\n\n> 存入 ${date}\n\n${body}\n`, 'utf8')
  const kws = (keywords || '').split(/[,，]/).map((s) => s.trim()).filter(Boolean).join(', ')
  const summary = body.replace(/[#>\n]+/g, ' ').replace(/\s+/g, ' ').trim().slice(0, 80)
  const line = `- [${title}](notes/${name}.md) · 关键词：${kws || '—'} · ${summary}\n`
  const idx = readIndex()
  const next = idx.includes(`notes/${name}.md`) ? idx : idx.replace(/\s*$/, '\n') + line
  writeFileSync(INDEX, next, 'utf8')
  console.log(`已存入 notes/${name}.md`)
}

function rm(title) {
  const name = slug(title)
  const file = join(NOTES, `${name}.md`)
  if (existsSync(file)) unlinkSync(file)
  const idx = readIndex().split('\n').filter((l) => !l.includes(`notes/${name}.md`)).join('\n')
  writeFileSync(INDEX, idx, 'utf8')
  console.log(`已删除 ${name}`)
}

const [cmd, ...rest] = process.argv.slice(2)
if (cmd === 'list' || !cmd) list()
else if (cmd === 'search') search(rest.join(' ') || '')
else if (cmd === 'add') add(rest[0], rest[1])
else if (cmd === 'rm') rm(rest[0])
else console.log('用法：list | search <词> | add "标题" 关键词 < 正文 | rm "标题"')
