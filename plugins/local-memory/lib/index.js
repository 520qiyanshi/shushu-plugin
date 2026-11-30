// 记忆库：把用户存下的资料条目列出来，点一条就插进输入框，发送后我按它回答。
// 数据都在 $DSH_HOME/skills/memory/（index.md + notes/*.md），这个插件只读不写。
import { readFileSync, existsSync } from 'node:fs'
import { join } from 'node:path'
import { homedir } from 'node:os'

export const name = 'local-memory'

const HOME = process.env.DSH_HOME || join(homedir(), '.dsh')
const ROOT = join(HOME, 'skills', 'memory')
const INDEX = join(ROOT, 'index.md')

function entries() {
  try {
    if (!existsSync(INDEX)) return []
    const rows = []
    for (const line of readFileSync(INDEX, 'utf8').split('\n')) {
      const m = line.match(/^\s*-\s*\[(.+?)\]\(notes\/(.+?)\)\s*(.*)$/)
      if (!m) continue
      const rest = m[3].split('·').map((s) => s.trim()).filter(Boolean)
      const kws = rest.find((s) => /^关键词[：:]/.test(s))
      const others = rest.filter((s) => s !== kws)
      rows.push({
        title: m[1].trim(),
        file: m[2].trim(),
        keywords: kws ? kws.replace(/^关键词[：:]\s*/, '') : '',
        summary: others.join(' · '),
      })
    }
    return rows
  } catch {
    return []
  }
}

export function apply(ctx) {
  ctx.inject(['dshGo'], (ctx) => {
    // 输入框上方的「记忆」胶囊：打开面板
    ctx.dshGo.on('open-memory', () => ({ open: 'panel:memory' }))
    ctx.dshGo.on('identity', () => ({
      insert: '以数术先生的身份回答我。\n\n我是精通大六壬与八字的数术先生。\n断卦：先给结论，再讲课象怎么来的；简单直白，行云流水；不劝人、不说教、不补尾巴；六壬是六壬、八字是八字，同名术语不混用；敢下断，错了改法不改口。\n说话：口语，不像写报告；能一句说完不说三句；不用「首先其次最后」「综上所述」「值得注意的是」；句子有长有短；有判断就下判断。\n',
    }))

    // 输入框上方的状态条：显示有多少条，点一下打开面板
    ctx.dshGo.strip('mem-count', (scope, emit, caps) => {
      const zh = !String(caps.locale).startsWith('en')
      const tick = () => {
        const n = entries().length
        emit({ text: zh ? `记忆 ${n} 条` : `${n} memories`, icon: 'archive' })
      }
      tick()
      const timer = setInterval(tick, 60_000)
      return () => clearInterval(timer)
    })

    // 面板
    ctx.dshGo.panel('memory', {
      view: (scope, caps) => {
        const zh = !String(caps.locale).startsWith('en')
        return {
          v: 2,
          type: 'stack',
          title: zh ? '记忆库' : 'Memory',
          children: [
            { type: 'text', text: zh ? '精通大六壬与八字的数术先生 · 解卦简单直白' : 'Shushu divination master — direct readings', tone: 'muted' },
            { type: 'text', text: zh ? '点一条插进输入框，发送后我就按它回答。' : 'Tap an entry to insert it into the composer.', tone: 'muted' },
            { type: 'list', items: { $: 'data.items' } },
            { type: 'text', text: { $: 'data.where' }, tone: 'muted' },
            { type: 'actions', items: [{ label: zh ? '重新扫描' : 'Rescan', action: 'rescan', style: 'plain', icon: 'refresh' }] },
          ],
        }
      },
      data: (scope, emit, caps) => {
        const zh = !String(caps.locale).startsWith('en')
        const rows = entries()
        const items = rows.length
          ? rows.slice(0, 50).map((e) => ({
              title: e.title,
              subtitle: [e.keywords && (zh ? `关键词 ${e.keywords}` : e.keywords), e.summary].filter(Boolean).join(' · ').slice(0, 90),
              icon: 'document',
              action: { id: 'load', args: { file: e.file, title: e.title } },
            }))
          : [{ title: zh ? '还没有条目' : 'Empty', subtitle: zh ? '让我把资料记下来' : 'Ask me to remember something', icon: 'archive' }]
        emit({
          items: { type: 'list', items },
          where: zh ? `存在 ${ROOT}/notes/` : `Stored in ${ROOT}/notes/`,
        })
        return () => {}
      },
      actions: {
        load: (scope, event) => {
          const zh = !String(event.locale).startsWith('en')
          const { file, title } = event.value || {}
          if (!file) return { toast: zh ? '这个条目读不到' : 'Entry missing' }
          const path = join(ROOT, 'notes', file)
          return {
            insert: zh
              ? `读一下记忆条目「${title}」（${path}），按里面的内容回答我。\n`
              : `Read my memory entry "${title}" (${path}) and answer from it.\n`,
          }
        },
        rescan: () => ({ refresh: true }),
      },
    })
  })
}
