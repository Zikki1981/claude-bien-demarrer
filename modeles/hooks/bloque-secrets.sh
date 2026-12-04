#!/usr/bin/env bash
# Hook PreToolUse : empêche Claude de lire un fichier de secrets ou d'écrire un secret.
# Reçoit l'appel d'outil en JSON sur l'entrée standard.
# Code 0 = laisser passer ; code 2 = bloquer (le message sur stderr est renvoyé à Claude).

set -u

if ! command -v jq >/dev/null 2>&1; then
  echo "bloque-secrets : jq est introuvable, installe-le (brew install jq)." >&2
  exit 2
fi

entree=$(cat)
outil=$(jq -r '.tool_name // ""' <<<"$entree")

bloquer() {
  echo "Bloqué par le hook bloque-secrets : $1" >&2
  echo "Utilise le nom de la variable d'environnement, jamais sa valeur. Voir .env.example." >&2
  exit 2
}

# Fichiers sensibles : .env (sauf .env.example / .env.sample / .env.template), clés, identifiants.
est_fichier_sensible() {
  local nom
  nom=$(basename -- "$1")
  case "$nom" in
    .env.example|.env.sample|.env.template) return 1 ;;
    .env|.env.*|*.pem|*.key|*.p12|*.pfx|id_rsa|id_ed25519|id_ecdsa|credentials|credentials.json|.netrc|.pgpass) return 0 ;;
  esac
  case "$1" in
    */.ssh/*|*/.aws/*|*/secrets/*) return 0 ;;
  esac
  return 1
}

# Motifs de secrets connus dans un texte à écrire.
MOTIFS='(sk-ant-[A-Za-z0-9_-]{20,}|sk-(proj-)?[A-Za-z0-9_-]{32,}|gh[pousr]_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{40,}|AKIA[0-9A-Z]{16}|xox[abposr]-[A-Za-z0-9-]{10,}|-----BEGIN [A-Z ]*PRIVATE KEY-----|AIza[0-9A-Za-z_-]{35})'

case "$outil" in
  Read|Edit|Write)
    chemin=$(jq -r '.tool_input.file_path // ""' <<<"$entree")
    if [ -n "$chemin" ] && est_fichier_sensible "$chemin"; then
      bloquer "accès à un fichier sensible ($(basename -- "$chemin"))."
    fi
    if [ "$outil" != "Read" ]; then
      texte=$(jq -r '(.tool_input.content // "") + "\n" + (.tool_input.new_string // "")' <<<"$entree")
      if grep -Eq -- "$MOTIFS" <<<"$texte"; then
        bloquer "le texte à écrire contient ce qui ressemble à une clé ou un jeton."
      fi
    fi
    ;;
  Bash)
    commande=$(jq -r '.tool_input.command // ""' <<<"$entree")
    # Retire les mentions autorisées avant de chercher un .env.
    nettoyee=$(sed -E 's/\.env\.(example|sample|template)//g' <<<"$commande")
    if grep -Eq '(^|[^A-Za-z0-9_])\.env([^A-Za-z0-9_]|$)|\.env\.[A-Za-z]' <<<"$nettoyee"; then
      bloquer "la commande touche un fichier .env."
    fi
    if grep -Eq '(\.ssh/|\.aws/credentials|id_rsa|id_ed25519)' <<<"$nettoyee" \
       && ! grep -Eq '\.pub([^A-Za-z0-9_]|$)' <<<"$nettoyee"; then
      bloquer "la commande touche une clé privée ou des identifiants."
    fi
    if grep -Eq -- "$MOTIFS" <<<"$commande"; then
      bloquer "la commande contient ce qui ressemble à une clé ou un jeton."
    fi
    ;;
esac

exit 0
