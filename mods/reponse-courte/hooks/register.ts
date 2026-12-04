import { atom, read, update } from 'claude-code'
import type { Register } from 'claude-code'

import { visibleLines } from './count'
import { LIMIT, t } from './i18n'

const overrun = atom({ plugin: 'reponse-courte', key: 'overrun' } as const, null)

export const register: Register = on => {
  // La règle accompagne chaque requête de la conversation principale.
  on('prompt.compose', async ($, e, next) => {
    const composed = await next(e)
    return { sections: [...composed.sections, { id: 'reponse-courte:regle', text: t('rule', { limit: LIMIT }), scope: 'session' as const }] }
  }).catch(($, e, next) => next(e))

  // Une réponse trop longue : on te le signale, et on me le rappelle avec ton prochain message.
  on('turn.complete', async ($, e, next) => {
    if (e.agentId === undefined && !e.isAborted) {
      const lines = visibleLines(e.answer)
      if (lines > LIMIT) {
        $.ui.toast(t('toast', { lines, limit: LIMIT }))
        await update($, overrun, () => ({ lines, limit: LIMIT }))
      }
    }
    return next(e)
  }).catch(($, e, next) => next(e))

  on('prompt.submit', async ($, e, next) => {
    const last = await read($, overrun)
    if (!last) return next(e)
    await update($, overrun, () => null)
    return next({ ...e, context: [...(e.context ?? []), t('reminder', { lines: last.lines, limit: last.limit })] })
  }).catch(($, e, next) => next(e))
}
