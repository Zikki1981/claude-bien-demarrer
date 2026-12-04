// Une langue = une entrée. RULE est lu par le modèle à chaque requête.
export const LANG = 'fr'
export const LIMIT = 15

const DICT: Record<string, Record<string, string>> = {
  fr: {
    rule: 'Réponses à l\'utilisateur : {limit} lignes au plus, un sujet à la fois, en français. Pas de chemin de fichier, nom de fonction, commande, identifiant de commit ni détail d\'implémentation dans la réponse, sauf s\'il le demande : dire ce qui est fait, ce qui ne l\'est pas, et la décision attendue de l\'utilisateur. Le détail reste dans les outils ou dans un fichier.',
    toast: 'Réponse longue : {lines} lignes (règle : {limit})',
    reminder: 'Ta réponse précédente faisait {lines} lignes pour une règle de {limit}. Reviens à des réponses courtes et non techniques.',
  },
  en: {
    rule: 'Replies to the user: at most {limit} lines, one topic at a time. No file paths, function names, commands, commit ids or implementation detail unless asked: say what is done, what is not, and the decision expected.',
    toast: 'Long reply: {lines} lines (rule: {limit})',
    reminder: 'Your previous reply was {lines} lines for a rule of {limit}. Go back to short, non-technical replies.',
  },
}

export const t = (key: string, vars: Record<string, string | number> = {}): string => {
  const text = DICT[LANG]?.[key] ?? DICT.en?.[key] ?? key
  return text.replace(/\{(\w+)\}/g, (_, k) => String(vars[k] ?? ''))
}
