// Motifs de secrets : données, pas code. Un nouveau format de jeton = une ligne ici.
export const MASK = '‹masqué›'

const RULES: ReadonlyArray<{ re: RegExp; keep?: number }> = [
  // mot-clé (FR/EN) puis, à quelques mots, une valeur entre `…`, '…' ou "…" : « mdp démo `xxx` », « password is 'xxx' »
  { re: /(\b(?:mdp|mots? de passe|password|passwd|pwd|passphrase|secret)\b[^`'"\n]{0,40}?[`'"])([^`'"\s]{4,})([`'"])/gi, keep: 3 },
  { re: /-----BEGIN [A-Z ]*PRIVATE KEY-----[\s\S]*?-----END [A-Z ]*PRIVATE KEY-----/g },
  { re: /\b(gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,})\b/g },
  { re: /\b(ATATT|ATCTT)[A-Za-z0-9_\-=]{20,}/g },
  { re: /\bsk-(ant-)?[A-Za-z0-9_\-]{20,}/g },
  { re: /\bAKIA[0-9A-Z]{16}\b/g },
  { re: /\bxox[abpr]-[A-Za-z0-9-]{10,}/g },
  { re: /\beyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}/g },
  // https://user:secret@hote → https://user:‹masqué›@hote
  { re: /(\b[a-z][a-z0-9+.-]*:\/\/[^:/\s@]+:)[^@\s/]+(@)/gi, keep: 2 },
  // Authorization: Bearer xxx / Basic xxx
  { re: /(\b(?:Bearer|Basic)\s+)[A-Za-z0-9._~+/=-]{16,}/g, keep: 1 },
  // password=..., "api_key": "...", TOKEN: ...
  { re: /((?:password|passwd|pwd|secret|token|api[_-]?key|client[_-]?secret|access[_-]?key)["']?\s*[:=]\s*["']?)([^\s"',;}{]{8,})/gi, keep: 1 },
]

export function redactText(text: string): string {
  let out = text
  for (const { re, keep } of RULES) {
    out = out.replace(re, (...m: string[]) => {
      // un NOM de variable ou de clé (NAS_ADMIN_PASSWORD, $NPM_PASSWORD) n'est pas un secret
      if (keep === 3) return /^\$?[A-Z][A-Z0-9_]*$/.test(m[2]) ? m[0] : `${m[1]}${MASK}${m[3]}`
      if (keep === 2) return `${m[1]}${MASK}${m[2]}`
      if (keep === 1) return `${m[1]}${MASK}`
      return MASK
    })
  }
  return out
}

// Parcourt un résultat d'outil quelconque ; renvoie le même objet s'il n'y avait rien à masquer.
export function redactDeep(value: unknown): { value: unknown; changed: boolean } {
  if (typeof value === 'string') {
    const next = redactText(value)
    return { value: next, changed: next !== value }
  }
  if (Array.isArray(value)) {
    let changed = false
    const out = value.map(one => {
      const r = redactDeep(one)
      changed ||= r.changed
      return r.value
    })
    return { value: changed ? out : value, changed }
  }
  if (value && typeof value === 'object') {
    let changed = false
    const out: Record<string, unknown> = {}
    for (const [k, v] of Object.entries(value as Record<string, unknown>)) {
      const r = redactDeep(v)
      changed ||= r.changed
      out[k] = r.value
    }
    return { value: changed ? out : value, changed }
  }
  return { value, changed: false }
}
