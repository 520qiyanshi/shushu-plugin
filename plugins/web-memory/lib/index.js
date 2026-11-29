// DSH 数术插件（电脑版）：注册两个只读工具，让 agent 直接查资料库。
import { defineTool } from '@deepseek-ai/dsh-tools'
import { readFileSync, readdirSync, existsSync } from 'node:fs'
import { join } from 'node:path'
import { homedir } from 'node:os'

export const name = 'shushu-web'
export const inject = ['tools']

const VAULT = join(process.env.DSH_HOME || join(homedir(), '.dsh'), 'skills', 'memory')
const NOTES = join(VAULT, 'notes')
const INDEX = join(VAULT, 'index.md')

function readIndex() {
  if (!existsSync(INDEX)) return []
  return readFileSync(INDEX, 'utf8').split('\n')
    .map((l) => l.match(/^- \[(.+?)\]\(notes\/(.+?)\)\s*(.*)$/))
    .filter(Boolean)
    .map((m) => ({ title: m[1], file: m[2], rest: m[3] }))
}

function search(terms) {
  const rows = readIndex()
  if (!existsSync(NOTES)) return []
  const words = terms.toLowerCase().split(/[\s,，、]+/).filter(Boolean)
  const hits = []
  for (const f of readdirSync(NOTES)) {
    if (!f.endsWith('.md')) continue
    const body = readFileSync(join(NOTES, f), 'utf8')
    const low = body.toLowerCase()
    const score = words.reduce((n, w) => n + (low.split(w).length - 1), 0)
    if (score > 0) {
      const meta = rows.find((r) => r.file === f)
      hits.push({ file: f, title: meta?.title ?? f.replace(/\.md$/, ''), score, head: body.replace(/\s+/g, ' ').slice(0, 160) })
    }
  }
  return hits.sort((a, b) => b.score - a.score).slice(0, 8)
}

export function apply(ctx) {
  ctx.tools.register(defineTool({
    name: 'shushu_search',
    description: '检索本机数术资料库（六壬/八字断法笔记），返回命中的条目文件名与开头摘要。断卦、论命前先检索一次，再 shushu_read 读全文。',
    parameters: {
      terms: { type: 'string', required: true, description: '关键词，空格分隔，如「应期 驿马」' },
    },
    output: {
      schema: {
        type: 'object',
        additionalProperties: false,
        properties: {
          hits: {
            type: 'array', required: true,
            items: {
              type: 'object', additionalProperties: false,
              properties: {
                file: { type: 'string', required: true },
                title: { type: 'string', required: true },
                score: { type: 'number', required: true },
                head: { type: 'string', required: true },
              },
            },
          },
        },
      },
    },
    execute(args) {
      return Promise.resolve({ hits: search(String(args.terms ?? '')) })
    },
    presentCall: (args) => ({ card: 'generic', title: '检索数术资料库', kind: 'other', rawInput: args.terms }),
  }))

  ctx.tools.register(defineTool({
    name: 'shushu_read',
    description: '读取数术资料库中的一个条目全文。先用 shushu_search 找到文件名。',
    parameters: {
      file: { type: 'string', required: true, description: 'notes/ 下的文件名，如「六壬断应期的古法总论迟速与定应期两段.md」' },
    },
    output: {
      schema: {
        type: 'object', additionalProperties: false,
        properties: {
          title: { type: 'string', required: true },
          content: { type: 'string', required: true },
        },
      },
    },
    execute(args) {
      const file = String(args.file ?? '')
      const safe = file.replace(/[/\\]/g, '')
      const p = join(NOTES, safe)
      if (!existsSync(p)) throw new Error(`没有这个条目：${safe}`)
      const content = readFileSync(p, 'utf8')
      const title = content.split('\n')[0].replace(/^#\s*/, '') || safe
      return Promise.resolve({ title, content: content.slice(0, 8000) })
    },
    presentCall: (args) => ({ card: 'generic', title: '读取数术条目', kind: 'other', rawInput: args.file }),
  }))
}
