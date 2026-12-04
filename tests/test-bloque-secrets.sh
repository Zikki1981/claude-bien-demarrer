#!/usr/bin/env bash
# Vérifie que le hook bloque ce qu'il doit bloquer, et laisse passer le reste.
# Les fausses clés sont assemblées à l'exécution pour ne pas déclencher gitleaks sur ce fichier.
set -u

hook="$(cd "$(dirname "$0")/.." && pwd)/modeles/hooks/bloque-secrets.sh"
echecs=0

verifier() {
  local attendu="$1" libelle="$2" json="$3" code
  printf '%s' "$json" | bash "$hook" >/dev/null 2>&1
  code=$?
  if [ "$code" -eq "$attendu" ]; then
    echo "ok     $libelle"
  else
    echo "ÉCHEC  $libelle (attendu $attendu, obtenu $code)"
    echecs=$((echecs + 1))
  fi
}

fausse_cle_github="ghp_$(printf 'a%.0s' {1..36})"
fausse_cle_aws="AKIA$(printf 'B%.0s' {1..16})"
fausse_cle_privee="-----BEGIN RSA PRIV""ATE KEY-----"

echo "Doit bloquer :"
verifier 2 "lire .env"                '{"tool_name":"Read","tool_input":{"file_path":"/p/.env"}}'
verifier 2 "lire .env.local"          '{"tool_name":"Read","tool_input":{"file_path":"/p/.env.local"}}'
verifier 2 "lire une clé .pem"        '{"tool_name":"Read","tool_input":{"file_path":"/p/cert.pem"}}'
verifier 2 "lire ~/.ssh/config"       '{"tool_name":"Read","tool_input":{"file_path":"/Users/moi/.ssh/config"}}'
verifier 2 "cat .env"                 '{"tool_name":"Bash","tool_input":{"command":"cat .env"}}'
verifier 2 "source ./.env"            '{"tool_name":"Bash","tool_input":{"command":"source ./.env && npm start"}}'
verifier 2 "grep dans .env.prod"      '{"tool_name":"Bash","tool_input":{"command":"grep KEY .env.production"}}'
verifier 2 "cat clé privée ssh"       '{"tool_name":"Bash","tool_input":{"command":"cat ~/.ssh/id_ed25519"}}'
verifier 2 "écrire un jeton GitHub"   "{\"tool_name\":\"Write\",\"tool_input\":{\"file_path\":\"/p/a.js\",\"content\":\"const t='$fausse_cle_github'\"}}"
verifier 2 "éditer avec une clé AWS"  "{\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"/p/a.py\",\"old_string\":\"x\",\"new_string\":\"k='$fausse_cle_aws'\"}}"
verifier 2 "écrire une clé privée"    "{\"tool_name\":\"Write\",\"tool_input\":{\"file_path\":\"/p/k.txt\",\"content\":\"$fausse_cle_privee\"}}"

echo "Doit laisser passer :"
verifier 0 "lire .env.example"        '{"tool_name":"Read","tool_input":{"file_path":"/p/.env.example"}}'
verifier 0 "lire du code"             '{"tool_name":"Read","tool_input":{"file_path":"/p/src/env.js"}}'
verifier 0 "cat .env.example"         '{"tool_name":"Bash","tool_input":{"command":"cat .env.example"}}'
verifier 0 "git status"               '{"tool_name":"Bash","tool_input":{"command":"git status"}}'
verifier 0 "process.env dans le code" '{"tool_name":"Write","tool_input":{"file_path":"/p/a.js","content":"const k = process.env.API_KEY"}}'
verifier 0 "lire une clé publique"    '{"tool_name":"Bash","tool_input":{"command":"cat ~/.ssh/id_ed25519.pub"}}'
verifier 0 "outil non concerné"       '{"tool_name":"Grep","tool_input":{"pattern":"x"}}'

echo
if [ "$echecs" -eq 0 ]; then echo "Tous les tests passent."; else echo "$echecs test(s) en échec."; exit 1; fi
