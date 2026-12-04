import { expect, test } from 'claude-code/testing'

import { visibleLines } from '../hooks/count'

test('compte les lignes lues, un bloc de code = une ligne', () => {
  expect(visibleLines('a\n\nb\n```\nx\ny\nz\n```\nc')).toBe(4)
})

test('la règle est ajoutée au prompt système', async ($, on) => {
  on('prompt.compose', () => ({ sections: [{ id: 'intro', text: 'x', scope: 'shared' as const }] }))
  const r = await ($ as any).prompt.compose({ model: 'm', promptModel: 'm', surfaces: ['terminal'], tools: [], outputStyle: null, traits: [] })
  expect(r.sections.at(-1).id).toBe('reponse-courte:regle')
  expect(r.sections.at(-1).text).toContain('15 lignes au plus')
})

test('réponse trop longue : rappel joint au message suivant, une seule fois', async ($, on) => {
  const seen: unknown[] = []
  on('turn.complete', () => ({ text: '' }))
  on('ui.toast', () => ({ value: undefined }))
  on('prompt.submit', ($: any, e: any) => { seen.push(e.context ?? []); return { text: e.text } })
  const long = Array.from({ length: 20 }, (_, i) => `ligne ${i}`).join('\n')
  await ($ as any).turn.complete({ answer: long, durationMs: 1, isAborted: false, turnId: 't', reason: 'completed' })
  await $.prompt.submit({ text: 'suite' } as any)
  await $.prompt.submit({ text: 'encore' } as any)
  expect(JSON.stringify(seen[0])).toContain('20 lignes')
  expect(JSON.stringify(seen[1])).not.toContain('lignes')
})
