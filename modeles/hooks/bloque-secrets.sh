#!/usr/bin/env bash
# Hook PreToolUse : empêche Claude de lire un fichier de secrets ou d'écrire un secret.
# C'est un ralentisseur contre les erreurs, pas une barrière : une commande volontairement
# déguisée peut passer. Les vraies protections restent : secrets hors du projet, permissions deny,
# gitleaks, et jetons à droits limités.
# Reçoit l'appel d'outil en JSON sur l'entrée standard.
# Code 0 = laisser passer ; code 2 = bloquer (le message sur stderr est renvoyé à Claude).

set -u

if ! command -v jq >/dev/null 2>&1; then
  echo "bloque-secrets : jq est introuvable, installe-le (brew install jq). Tout est bloqué en attendant." >&2
  exit 2
fi

entree=$(cat)
outil=$(jq -r '.tool_name // ""' <<<"$entree")

bloquer() {
  echo "Bloqué par le hook bloque-secrets : $1" >&2
  echo "Utilise le nom de la variable d'environnement, jamais sa valeur (voir .env.example)." >&2
  echo "Si ce blocage est une erreur, l'utilisateur peut lancer la commande lui-même avec le préfixe !" >&2
  exit 2
}

# Fichiers sensibles : .env, clés, identifiants. Les modèles (.example...) et le code sont permis.
est_fichier_sensible() {
  local nom
  nom=$(basename -- "$1")
  case "$nom" in
    *.example|*.sample|*.template|*.pub|*.ts|*.js|*.mjs|*.cjs|*.py|*.md) return 1 ;;
    .env|.env.*|*.pem|*.key|*.p12|*.pfx|id_rsa|id_ed25519|id_ecdsa|credentials|credentials.json|.netrc|.pgpass|hosts.yml) return 0 ;;
  esac
  case "$1" in
    */.ssh/*|*/.aws/*|*/.config/gh/*|*/secrets/*) return 0 ;;
  esac
  return 1
}

# Motifs de secrets connus dans un texte à écrire.
MOTIFS='(sk-ant-[A-Za-z0-9_-]{20,}|sk-(proj-)?[A-Za-z0-9_-]{32,}|[sr]k_live_[0-9A-Za-z]{20,}|gh[pousr]_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{40,}|AKIA[0-9A-Z]{16}|xox[abposr]-[A-Za-z0-9-]{10,}|-----BEGIN [A-Z ]*PRIVATE KEY-----|AIza[0-9A-Za-z_-]{35}|[a-z+]+://[^/[:space:]:@]+:[^/[:space:]@]{8,}@)'

# Notes durables relues par Claude à chaque session : là, même un mot de passe "de démo" est refusé.
NOTES_DURABLES='/\.claude/(skills|agents|projects/[^/]+/memory)/|CLAUDE[^/]*\.md$'
MOTIFS_NOTES='((mdp|mot de passe|password|passwd|pwd|passphrase|secret|token|api[_-]?key)[^`"'"'"']{0,40}[`"'"'"'][^`"'"'"'[:space:]$]{6,}[`"'"'"']|(password|passwd|pwd|secret|token|api[_-]?key)["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"']?[^[:space:]"'"'"'$<{]{8,}|Bearer[[:space:]]+[A-Za-z0-9._~+/=-]{16,}|eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,})'

verifier_texte() {
  if grep -Eq -- "$MOTIFS" <<<"$1"; then
    bloquer "le texte contient ce qui ressemble à une clé, un jeton ou un mot de passe."
  fi
}

verifier_note() {
  if grep -Eqi -- "$MOTIFS_NOTES" <<<"$1"; then
    bloquer "ce texte écrit un mot de passe ou un jeton dans un CLAUDE.md, un skill, un agent ou la mémoire. Écris seulement où le trouver (nom de variable, entrée du gestionnaire de mots de passe)."
  fi
}

case "$outil" in
  Read|Edit|MultiEdit|Write|NotebookEdit|Grep)
    chemin=$(jq -r '.tool_input.file_path // .tool_input.notebook_path // .tool_input.path // ""' <<<"$entree")
    if [ -n "$chemin" ] && est_fichier_sensible "$chemin"; then
      bloquer "accès à un fichier sensible ($(basename -- "$chemin"))."
    fi
    case "$outil" in
      Edit|MultiEdit|Write|NotebookEdit)
        texte=$(jq -r '[.tool_input.content, .tool_input.new_string, .tool_input.new_source,
                        (.tool_input.edits // [] | .[].new_string)] | map(select(. != null)) | join("\n")' <<<"$entree")
        verifier_texte "$texte"
        if grep -Eq -- "$NOTES_DURABLES" <<<"$chemin"; then verifier_note "$texte"; fi
        ;;
    esac
    ;;
  Bash)
    commande=$(jq -r '.tool_input.command // ""' <<<"$entree")

    # Commandes sans risque qui mentionnent .env sans le lire.
    # Seulement pour une commande simple : pas d'enchaînement ni de sous-commande.
    if ! grep -Eq '[;&|`]|\$\(|[[:cntrl:]]' <<<"${commande%>>*}" \
       && grep -Eq '^[[:space:]]*(git (check-ignore|status|log|commit)|echo [^<>]*>>[[:space:]]*\.gitignore[[:space:]]*$)' <<<"$commande"; then
      verifier_texte "$commande"
      exit 0
    fi

    # Retire les mentions permises : modèles .example et clés publiques .pub, chemin par chemin.
    nettoyee=$(sed -E 's/[^[:space:]]*\.(example|sample|template)([[:space:]"'"'"';|&)]|$)/ /g; s/[^[:space:]]*\.pub([[:space:]"'"'"';|&)]|$)/ /g' <<<"$commande")

    if grep -Eq '(^|[^A-Za-z0-9_])\.env([^A-Za-z0-9_]|$)|\.env\.[A-Za-z]' <<<"$nettoyee"; then
      bloquer "la commande touche un fichier .env."
    fi
    if grep -Eq '\.ssh/id_[a-z0-9]+|\.aws/credentials|\.config/gh/|\.netrc|\.pgpass' <<<"$nettoyee"; then
      bloquer "la commande touche une clé privée ou des identifiants."
    fi
    if grep -Eq '(^|[;&|][[:space:]]*)(env|printenv)[[:space:]]*($|[;&|])|gh auth token' <<<"$commande"; then
      bloquer "la commande afficherait des variables d'environnement ou un jeton."
    fi
    verifier_texte "$commande"
    ;;
esac

exit 0
