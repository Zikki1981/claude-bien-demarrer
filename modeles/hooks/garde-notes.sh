#!/usr/bin/env bash
# Hook PreToolUse (Write, Edit...) : les notes de travail de Claude ne vont jamais dans un dépôt git.
# Plans de reprise, comptes rendus de session, listes de tâches contiennent souvent des adresses,
# des accès ou des noms de clients ; dans un dépôt, ils finissent un jour sur GitHub.
# Code 0 = laisser passer ; code 2 = bloquer.

set -u
command -v jq >/dev/null 2>&1 || { echo "garde-notes : jq est introuvable (brew install jq)." >&2; exit 2; }

entree=$(cat)
chemin=$(jq -r '.tool_input.file_path // .tool_input.notebook_path // ""' <<<"$entree")
[ -n "$chemin" ] || exit 0

nom=$(basename -- "$chemin")
parent=$(basename -- "$(dirname -- "$chemin")")

est_note=1
case "$nom" in
  HANDOFF*|HANDOVER*|RUNBOOK*|RESUME*|PLAN*|BACKLOG*|PASSATION*|*SESSION_STATE*|NOTES*) est_note=0 ;;
esac
if [ "$parent" = "tasks" ] && { [ "$nom" = "todo.md" ] || [ "$nom" = "plan.md" ]; }; then est_note=0; fi
[ "$est_note" -eq 0 ] || exit 0

# Premier dossier existant au-dessus du fichier, puis racine du dépôt git qui le contient.
d=$(dirname -- "$chemin")
while [ ! -d "$d" ] && [ "$d" != "/" ]; do d=$(dirname -- "$d"); done
racine=$(git -C "$d" rev-parse --show-toplevel 2>/dev/null || true)
[ -n "$racine" ] || exit 0

projet=$(basename -- "$racine")
echo "Bloqué par garde-notes : $nom est une note de travail et $racine est un dépôt git." >&2
echo "Écris-la dans ~/notes/$projet/ (hors git). Ne la renomme pas pour contourner." >&2
exit 2
