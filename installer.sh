#!/usr/bin/env bash
# Copie les modèles dans ~/.claude.
# - Tes fichiers personnels (CLAUDE.md, skills et agent d'exemple) ne sont jamais écrasés.
# - Les fichiers du kit (hook anti-secrets, skill de mise à jour) sont mis à jour à chaque lancement ;
#   si tu les avais modifiés, l'ancienne version est gardée à côté (suffixe .ancien-<date>).
set -euo pipefail

ici=$(cd "$(dirname "$0")" && pwd)
cible="$HOME/.claude"
date_jour=$(date +%Y%m%d-%H%M%S)

copier_si_absent() {
  local source="$1" destination="$2"
  if [ -e "$destination" ]; then
    echo "  existe déjà, laissé tel quel : $destination"
  else
    mkdir -p "$(dirname "$destination")"
    cp -R "$source" "$destination"
    echo "  installé : $destination"
  fi
}

mettre_a_jour() {
  local source="$1" destination="$2"
  if [ -e "$destination" ] && diff -rq "$source" "$destination" >/dev/null 2>&1; then
    echo "  déjà à jour : $destination"
    return
  fi
  if [ -e "$destination" ]; then
    mv "$destination" "$destination.ancien-$date_jour"
    echo "  ancienne version gardée : $destination.ancien-$date_jour"
  fi
  mkdir -p "$(dirname "$destination")"
  cp -R "$source" "$destination"
  echo "  installé : $destination"
}

echo "Installation dans $cible"
copier_si_absent "$ici/modeles/CLAUDE.md.global" "$cible/CLAUDE.md"
copier_si_absent "$ici/modeles/skills/message-de-commit" "$cible/skills/message-de-commit"
for agent in relecteur chercheur executant; do
  copier_si_absent "$ici/modeles/agents/$agent.md" "$cible/agents/$agent.md"
done
for hook in bloque-secrets garde-git garde-notes; do
  mettre_a_jour "$ici/modeles/hooks/$hook.sh" "$cible/hooks/$hook.sh"
  chmod +x "$cible/hooks/$hook.sh"
done
mettre_a_jour "$ici/modeles/skills/mettre-a-jour-claude-md" "$cible/skills/mettre-a-jour-claude-md"
for mod in masque-secrets reponse-courte panneau-agents; do
  mettre_a_jour "$ici/mods/$mod" "$cible/mods/$mod"
done

command -v jq >/dev/null 2>&1 || echo "Attention : jq est absent, le hook en a besoin (brew install jq)."
command -v gitleaks >/dev/null 2>&1 || echo "Conseil : installe gitleaks (brew install gitleaks)."

cat <<FIN

Reste à faire :
  1. Si tu avais déjà un ~/.claude/CLAUDE.md, lance claude et demande :
     "mets à jour mon CLAUDE.md avec les règles du kit". Sinon, relis celui installé.
  2. Activer les permissions et les hooks : voir docs/06-permissions-et-hooks.md
     (settings.json n'est pas copié automatiquement pour ne rien écraser).
  3. Activer les mods (app de bureau) : dans ~/.claude/settings.json, section "env",
     mettre dans CLAUDE_CODE_PLUGIN_DIRS les chemins voulus, séparés par ":" :
       $cible/mods/masque-secrets:$cible/mods/reponse-courte:$cible/mods/panneau-agents
  4. Vérifier les hooks installés :
       ./tests/test-bloque-secrets.sh ~/.claude/hooks/bloque-secrets.sh
       ./tests/test-gardes.sh ~/.claude/hooks
  5. Relancer Claude Code.
FIN
