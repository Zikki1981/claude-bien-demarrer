import { expect, test } from 'claude-code/testing'

import { MASK, redactDeep, redactText } from '../hooks/redact'
import { writesSecretIntoNote } from '../hooks/register'

const FAKE_GH = 'ghp_' + 'A1b2C3d4E5f6G7h8I9j0K1l2M3n4O5p6Q7r8'
const FAKE_KEY = "f4ke" + "Ap1K3yV4lu3xyz"

test('jeton dans une adresse git : seul le secret disparaît', () => {
  const out = redactText(`origin https://some-user:${FAKE_GH}@github.com/x/y.git (fetch)`)
  expect(out).toBe(`origin https://some-user:${MASK}@github.com/x/y.git (fetch)`)
})

test('formats courants', () => {
  for (const s of [FAKE_GH, 'ATATT3xFfGF0abcdefghijklmnopqrstuvwxyz', 'sk-ant-api03-abcdefghijklmnopqrstuvwx', 'AKIA' + 'ABCDEFGHIJKLMNOP']) {
    expect(redactText(`x ${s} y`)).toBe(`x ${MASK} y`)
  }
  expect(redactText('Authorization: Bearer abcdefghijklmnopqrstuvwxyz012345')).toBe(`Authorization: Bearer ${MASK}`)
  expect(redactText('DB_PASSWORD=Sup3rS3cretValue')).toBe(`DB_PASSWORD=${MASK}`)
  expect(redactText(`"api_key": "${FAKE_KEY}"`)).toBe(`"api_key": "${MASK}"`)
})

test('texte ordinaire intact', () => {
  const plain = 'git commit -m "fix: password field label" -- app/login.py\nTOKEN_TTL=3600'
  expect(redactText(plain)).toBe(plain.replace('TOKEN_TTL=3600', 'TOKEN_TTL=3600'))
  expect(redactDeep({ stdout: 'ok', n: 3 }).changed).toBe(false)
})

test('résultat d outil masqué, et réécriture du masque refusée', async ($, on) => {
  on('tool.call', () => ({ result: { stdout: `token=${FAKE_GH}`, stderr: '', interrupted: false } }) as any)
  on('tool.check', () => ({ decision: 'allow' as const }))
  on('ui.toast', () => ({ value: undefined }))
  const r = await $.tool.call({ tool: 'Bash', command: 'git remote -v' } as any)
  expect(JSON.stringify(r.result)).not.toContain(FAKE_GH)
  const w = await $.tool.check({ tool: 'Write', input: { file_path: '/x/.env', content: `TOKEN=${MASK}` } } as any)
  expect(w.decision).toBe('deny')
})

test('mot-clé français puis valeur entre accents graves', () => {
  const v = 'Ab' + '3!xY9zQw'
  expect(redactText('mdp démo assumé `' + v + '` - seedés')).toBe(`mdp démo assumé \`${MASK}\` - seedés`)
  expect(redactText("le mot de passe est '" + v + "'")).toBe(`le mot de passe est '${MASK}'`)
  expect(redactText('le dossier password-utils/ et `npm test`')).toBe('le dossier password-utils/ et `npm test`')
})

test('refuse un secret écrit dans une note durable, laisse passer le reste', () => {
  const v = 'Ab' + '3!xY9zQw'
  expect(writesSecretIntoNote('Write', { file_path: '/home/u/.claude/skills/x/SKILL.md', content: 'mdp démo `' + v + '`' })).toBe(true)
  expect(writesSecretIntoNote('Edit', { file_path: '/home/u/.claude/projects/p/memory/a.md', new_string: 'password=' + v + 'zz' })).toBe(true)
  expect(writesSecretIntoNote('Write', { file_path: '/home/u/.claude/skills/x/SKILL.md', content: 'mdp : NAS_ADMIN_PASSWORD' })).toBe(false)
  expect(writesSecretIntoNote('Write', { file_path: '/home/u/.claude/skills/x/SKILL.md', content: 'mdp : `NAS_ADMIN_PASSWORD`, ou `$NPM_PASSWORD`' })).toBe(false)
  expect(writesSecretIntoNote('Write', { file_path: '/home/u/src/app.ts', content: 'password=' + v + 'zz' })).toBe(false)
  expect(writesSecretIntoNote('Bash', { command: "echo 'mdp `" + v + "`' >> ~/.claude/projects/p/memory/a.md" })).toBe(true)
})
