import type { Register } from 'claude-code'

import { MASK, redactDeep, redactText } from './redact'

const WRITE_TOOLS = new Set(['Write', 'Edit', 'NotebookEdit'])
// Notes durables lues par les agents : skills, mémoire, CLAUDE.md, notes de reprise. Aucun secret ne s'y écrit, même de démo.
const NOTES = /(\/\.claude\/(skills|projects\/[^/\s]+\/memory|agents|mods)\/|CLAUDE(\.global)?\.md\b|HANDOFF[^/\s]*\.md\b|\/docs\/handovers\/)/

// Vrai si l'appel écrit dans une note durable un texte où une règle de masquage trouve un secret.
export function writesSecretIntoNote(tool: string, input: unknown): boolean {
  const i = (input ?? {}) as Record<string, unknown>
  const texts: string[] = []
  if (WRITE_TOOLS.has(tool)) {
    const path = String(i.file_path ?? i.notebook_path ?? '')
    if (!NOTES.test(path)) return false
    for (const k of ['content', 'new_string', 'new_source']) if (typeof i[k] === 'string') texts.push(i[k] as string)
  } else if (tool === 'Bash') {
    const cmd = String(i.command ?? '')
    // only the TARGET of a write counts (redirection, tee, sed -i): a note path merely used (a script run from the skills
    // folder, a file read) is not a write into a note
    const targets = [...cmd.matchAll(/(?:>>?|\btee(?:\s+-a)?|\bsed\s+-i(?:\S*)?(?:\s+(?:-e\s+)?'[^']*'|\s+(?:-e\s+)?"[^"]*"|\s+\S+)?)\s*["']?([^\s"';|&<>]+)/g)].map(m => m[1])
    if (!targets.some(target => NOTES.test(target))) return false
    texts.push(cmd)
  } else return false
  return texts.some(text => redactText(text) !== text)
}

export const register: Register = on => {
  // Tout résultat d'outil est nettoyé avant que le modèle le lise et avant d'être enregistré.
  on('tool.call', async ($, e, next) => {
    const ran = await next(e)
    if (ran.deny !== undefined) return ran
    const cleaned = redactDeep(ran.result)
    if (!cleaned.changed) return ran
    $.ui.toast('masque-secrets : un secret a été masqué dans un résultat')
    return { result: cleaned.value as typeof ran.result, context: ran.context }
  }).catch(($, e, next) => next(e))

  // Un fichier lu avec un secret masqué ne doit jamais être réécrit avec le masque à la place du secret.
  on('tool.check', async ($, e, next) => {
    if (writesSecretIntoNote(e.tool, e.input)) {
      return { decision: 'deny', reason: 'masque-secrets : ce texte écrit un secret (mot de passe, jeton, clé) dans un skill, la mémoire, un CLAUDE.md ou une note de reprise. Range la valeur dans ton gestionnaire de mots de passe ou un fichier .env, et n\'écris que son emplacement (nom de la variable, nom de l\'entrée).' }
    }
    if (WRITE_TOOLS.has(e.tool) && JSON.stringify(e.input ?? {}).includes(MASK)) {
      return { decision: 'deny', reason: `masque-secrets : le contenu contient « ${MASK} » ; écrire ce texte écraserait un vrai secret. Modifie le fichier sans toucher à la ligne du secret, ou demande à l'opérateur.` }
    }
    return next(e)
  }).catch(($, e, next) => (next.called ? next(e) : { decision: 'deny', reason: 'masque-secrets : la garde a échoué.' }))
}
