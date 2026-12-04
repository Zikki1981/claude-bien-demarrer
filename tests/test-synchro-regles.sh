#!/usr/bin/env bash
# Le skill mettre-a-jour-claude-md embarque une copie des règles du kit.
# Ce test échoue si la copie diverge de modeles/CLAUDE.md.global.
set -u

racine="$(cd "$(dirname "$0")/.." && pwd)"
source_regles="$racine/modeles/CLAUDE.md.global"
copie="$racine/modeles/skills/mettre-a-jour-claude-md/references/regles-du-kit.md"

if diff -q "$source_regles" "$copie" >/dev/null; then
  echo "ok     les règles du skill sont à jour"
else
  echo "ÉCHEC  les règles du skill divergent de modeles/CLAUDE.md.global"
  echo "       Corriger avec : cp modeles/CLAUDE.md.global $copie"
  exit 1
fi
