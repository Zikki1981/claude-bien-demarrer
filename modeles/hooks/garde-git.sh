#!/usr/bin/env bash
# Hook PreToolUse (Bash) : protège ton travail et tes dépôts.
# - Refuse de créer un dépôt GitHub public ou sans visibilité explicite : privé par défaut.
# - Fait confirmer par toi les commandes qui détruisent du travail ou changent la visibilité.
# Ralentisseur contre les erreurs, pas une barrière : une commande déguisée peut passer.
# Code 0 = laisser passer ; code 2 = bloquer ; sortie JSON "ask" = te demander confirmation.

set -u
command -v jq >/dev/null 2>&1 || { echo "garde-git : jq est introuvable (brew install jq)." >&2; exit 2; }

entree=$(cat)
[ "$(jq -r '.tool_name // ""' <<<"$entree")" = "Bash" ] || exit 0
commande=$(jq -r '.tool_input.command // ""' <<<"$entree")

bloquer() { echo "Bloqué par garde-git : $1" >&2; exit 2; }

demander() {
  jq -cn --arg r "garde-git : $1" \
    '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"ask",permissionDecisionReason:$r}}'
  exit 0
}

# Dépôts privés par défaut.
if grep -Eq 'gh[[:space:]]+repo[[:space:]]+create' <<<"$commande"; then
  if grep -Eq -- '--public' <<<"$commande"; then
    bloquer "un dépôt se crée privé (--private). Le rendre public est une décision de l'utilisateur, à prendre lui-même après un scan gitleaks."
  fi
  if ! grep -Eq -- '--private|--internal' <<<"$commande"; then
    bloquer "précise --private : un dépôt GitHub est privé par défaut."
  fi
fi
if grep -Eq -- 'gh[[:space:]]+repo[[:space:]]+edit.*--visibility[= ]+public|private=false|"private":[[:space:]]*false' <<<"$commande"; then
  bloquer "rendre un dépôt public est une décision de l'utilisateur, à faire lui-même après un scan gitleaks de tout l'historique."
fi

# Commandes qui détruisent du travail : l'utilisateur confirme.
G='git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+'
if grep -Eq "${G}push.*([[:space:]](-f|--force|--force-with-lease)([[:space:]=]|$)|[[:space:]]\+[^[:space:]]+)" <<<"$commande"; then
  demander "push forcé : il réécrit l'historique distant et peut effacer le travail d'autres personnes."
fi
if grep -Eq "${G}reset[[:space:]].*--hard" <<<"$commande"; then
  demander "reset --hard efface définitivement les modifications non commitées."
fi
if grep -Eq "${G}clean[[:space:]]+-[a-zA-Z]*f" <<<"$commande"; then
  demander "clean -f supprime définitivement les fichiers non suivis."
fi
if grep -Eq "${G}(checkout|restore)[[:space:]].*(\.|--)([[:space:]]|$)" <<<"$commande"; then
  demander "cette commande annule des modifications non commitées, sans retour possible."
fi
if grep -Eq "${G}branch[[:space:]]+(-D|--delete[[:space:]]+--force)" <<<"$commande"; then
  demander "suppression forcée d'une branche : ses commits non fusionnés seront perdus."
fi
if grep -Eq "${G}stash[[:space:]]+(drop|clear)" <<<"$commande"; then
  demander "suppression de modifications mises de côté (stash), sans retour possible."
fi
if grep -Eq "${G}(filter-branch|filter-repo)|${G}rebase" <<<"$commande"; then
  demander "réécriture de l'historique."
fi

exit 0
