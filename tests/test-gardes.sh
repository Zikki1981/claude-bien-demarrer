#!/usr/bin/env bash
# Vérifie les hooks garde-git et garde-notes.
# Usage : ./tests/test-gardes.sh [dossier des hooks]   (défaut : modeles/hooks du dépôt)
set -u

racine="$(cd "$(dirname "$0")/.." && pwd)"
dossier="${1:-$racine/modeles/hooks}"
echecs=0

# attendu : 0 = passe, 2 = bloqué, ask = confirmation demandée
verifier() {
  local hook="$1" attendu="$2" libelle="$3" json="$4" sortie code obtenu
  sortie=$(printf '%s' "$json" | bash "$dossier/$hook" 2>/dev/null)
  code=$?
  obtenu=$code
  if [ "$code" -eq 0 ] && grep -q '"permissionDecision":"ask"' <<<"$sortie"; then obtenu=ask; fi
  if [ "$obtenu" = "$attendu" ]; then
    echo "ok     $libelle"
  else
    echo "ÉCHEC  $libelle (attendu $attendu, obtenu $obtenu)"
    echecs=$((echecs + 1))
  fi
}

cmd() { jq -cn --arg c "$1" '{tool_name:"Bash",tool_input:{command:$c}}'; }
ecrit() { jq -cn --arg p "$1" '{tool_name:"Write",tool_input:{file_path:$p,content:"x"}}'; }

echo "garde-git :"
verifier garde-git.sh 2   "dépôt public"               "$(cmd 'gh repo create mon-projet --public --source=.')"
verifier garde-git.sh 2   "dépôt sans visibilité"      "$(cmd 'gh repo create mon-projet --source=.')"
verifier garde-git.sh 0   "dépôt privé"                "$(cmd 'gh repo create mon-projet --private --source=. --push')"
verifier garde-git.sh 2   "passer un dépôt en public"  "$(cmd 'gh repo edit --visibility public --accept-visibility-change-consequences')"
verifier garde-git.sh ask "push --force"               "$(cmd 'git push --force origin main')"
verifier garde-git.sh ask "push -f"                    "$(cmd 'git push -f')"
verifier garde-git.sh ask "push +main"                 "$(cmd 'git push origin +main')"
verifier garde-git.sh ask "reset --hard"               "$(cmd 'git reset --hard HEAD~1')"
verifier garde-git.sh ask "clean -fd"                  "$(cmd 'git clean -fd')"
verifier garde-git.sh ask "restore ."                  "$(cmd 'git restore .')"
verifier garde-git.sh ask "checkout -- fichier"        "$(cmd 'git checkout -- src/a.js')"
verifier garde-git.sh ask "branch -D"                  "$(cmd 'git branch -D essai')"
verifier garde-git.sh ask "stash drop"                 "$(cmd 'git stash drop')"
verifier garde-git.sh ask "rebase"                     "$(cmd 'git rebase main')"
verifier garde-git.sh 0   "push simple"                "$(cmd 'git push origin ma-branche')"
verifier garde-git.sh 0   "git status"                 "$(cmd 'git status')"
verifier garde-git.sh 0   "git switch -c"              "$(cmd 'git switch -c nouvelle')"
verifier garde-git.sh 0   "clean -n (liste seulement)" "$(cmd 'git clean -nd')"
verifier garde-git.sh 0   "outil non concerné"         '{"tool_name":"Read","tool_input":{"file_path":"/p/a"}}'

echo "garde-notes :"
depot=$(mktemp -d)
git -C "$depot" init -q
verifier garde-notes.sh 2 "HANDOFF dans un dépôt"      "$(ecrit "$depot/HANDOFF-reprise.md")"
verifier garde-notes.sh 2 "PLAN dans un sous-dossier"  "$(ecrit "$depot/docs/neuf/PLAN-migration.md")"
verifier garde-notes.sh 2 "tasks/todo.md"              "$(ecrit "$depot/tasks/todo.md")"
verifier garde-notes.sh 0 "code dans un dépôt"         "$(ecrit "$depot/src/plan.ts")"
verifier garde-notes.sh 0 "README dans un dépôt"       "$(ecrit "$depot/README.md")"
verifier garde-notes.sh 0 "HANDOFF hors dépôt"         "$(ecrit "$(mktemp -d)/HANDOFF-reprise.md")"
rm -rf "$depot"

echo
if [ "$echecs" -eq 0 ]; then echo "Tous les tests passent."; else echo "$echecs test(s) en échec."; exit 1; fi
