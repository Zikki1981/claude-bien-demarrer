// Lignes réellement lues : lignes non vides, hors blocs de code (un bloc demandé compte pour une ligne).
export function visibleLines(text: string): number {
  let inCode = false
  let count = 0
  for (const line of text.split('\n')) {
    if (line.trim().startsWith('```')) {
      if (!inCode) count += 1
      inCode = !inCode
      continue
    }
    if (!inCode && line.trim() !== '') count += 1
  }
  return count
}
