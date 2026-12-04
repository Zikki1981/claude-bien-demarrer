#!/usr/bin/env bash
# Copie les modèles dans ~/.claude sans jamais écraser un fichier existant.
set -euo pipefail

ici=$(cd "$(dirname "$0")" && pwd)
cible="$HOME/.claude"

copier() {
  local source="$1" destination="$2"
  if [ -e "$destination" ]; then
    echo "  existe déjà, laissé tel quel : $destination"
  else
    mkdir -p "$(dirname "$destination")"
    cp -R "$source" "$destination"
    echo "  installé : $destination"
  fi
}

echo "Installation dans $cible"
copier "$ici/modeles/CLAUDE.md.global" "$cible/CLAUDE.md"
copier "$ici/modeles/hooks/bloque-secrets.sh" "$cible/hooks/bloque-secrets.sh"
chmod +x "$cible/hooks/bloque-secrets.sh"
copier "$ici/modeles/skills/message-de-commit" "$cible/skills/message-de-commit"
# Ce skill se remplace toujours : il ne contient que les règles du kit, rien de personnel.
rm -rf "$cible/skills/mettre-a-jour-claude-md"
copier "$ici/modeles/skills/mettre-a-jour-claude-md" "$cible/skills/mettre-a-jour-claude-md"
copier "$ici/modeles/agents/relecteur.md" "$cible/agents/relecteur.md"

command -v jq >/dev/null 2>&1 || echo "Attention : jq est absent, le hook en a besoin (brew install jq)."
command -v gitleaks >/dev/null 2>&1 || echo "Conseil : installe gitleaks (brew install gitleaks)."

cat <<'FIN'

Reste à faire :
  1. Si tu avais déjà un ~/.claude/CLAUDE.md, lance claude et demande :
     "mets à jour mon CLAUDE.md avec les règles du kit". Sinon, relis celui installé.
  2. Activer les permissions et le hook : voir docs/06-permissions-et-hooks.md
     (settings.json n'est pas copié automatiquement pour ne rien écraser).
  3. Vérifier le hook : ./tests/test-bloque-secrets.sh
FIN
