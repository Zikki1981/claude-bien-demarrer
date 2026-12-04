#!/usr/bin/env bash
# Vérifie que le hook bloque ce qu'il doit bloquer, et laisse passer le reste.
# Usage : ./tests/test-bloque-secrets.sh [chemin du hook]   (défaut : celui du dépôt)
# Exemple pour tester le hook installé : ./tests/test-bloque-secrets.sh ~/.claude/hooks/bloque-secrets.sh
# Les fausses clés sont assemblées à l'exécution pour ne pas déclencher gitleaks sur ce fichier.
set -u

hook="${1:-$(cd "$(dirname "$0")/.." && pwd)/modeles/hooks/bloque-secrets.sh}"
[ -f "$hook" ] || { echo "Hook introuvable : $hook"; exit 1; }
echo "Hook testé : $hook"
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

bash_cmd() { jq -cn --arg c "$1" '{tool_name:"Bash",tool_input:{command:$c}}'; }

fausse_cle_github="ghp_$(printf 'a%.0s' {1..36})"
fausse_cle_aws="AKIA$(printf 'B%.0s' {1..16})"
fausse_cle_stripe="sk_""live_$(printf 'c%.0s' {1..24})"
fausse_cle_privee="-----BEGIN RSA PRIV""ATE KEY-----"
fausse_url="postgres://admin:$(printf 'd%.0s' {1..10})@db.exemple.org/app"

echo "Doit bloquer :"
verifier 2 "lire .env"                '{"tool_name":"Read","tool_input":{"file_path":"/p/.env"}}'
verifier 2 "lire apps/web/.env.local" '{"tool_name":"Read","tool_input":{"file_path":"/p/apps/web/.env.local"}}'
verifier 2 "lire une clé .pem"        '{"tool_name":"Read","tool_input":{"file_path":"/p/cert.pem"}}'
verifier 2 "lire ~/.ssh/config"       '{"tool_name":"Read","tool_input":{"file_path":"/Users/moi/.ssh/config"}}'
verifier 2 "Grep dans .env"           '{"tool_name":"Grep","tool_input":{"pattern":"KEY","path":"/p/.env"}}'
verifier 2 "Grep dans secrets/"       '{"tool_name":"Grep","tool_input":{"pattern":"KEY","path":"/p/secrets/prod.json"}}'
verifier 2 "cat .env"                 "$(bash_cmd 'cat .env')"
verifier 2 "source ./.env"            "$(bash_cmd 'source ./.env && npm start')"
verifier 2 "grep dans .env.prod"      "$(bash_cmd 'grep KEY .env.production')"
verifier 2 "cat .env.example.bak"     "$(bash_cmd 'cat .env.example.bak')"
verifier 2 "cp .env ailleurs"         "$(bash_cmd 'cp .env /tmp/x')"
verifier 2 "cat clé privée ssh"       "$(bash_cmd 'cat ~/.ssh/id_ed25519')"
verifier 2 ".pub puis clé privée"     "$(bash_cmd 'cat ~/.ssh/id_ed25519.pub ~/.ssh/id_ed25519')"
verifier 2 "git status && cat .env"   "$(bash_cmd 'git status && cat .env')"
verifier 2 "git log; cat .env"        "$(bash_cmd 'git log; cat .env')"
verifier 2 "env seul"                "$(bash_cmd 'env')"
verifier 2 "printenv dans un tube"    "$(bash_cmd 'printenv | sort')"
verifier 2 "gh auth token"            "$(bash_cmd 'gh auth token')"
verifier 2 "jeton de gh sur disque"   "$(bash_cmd 'cat ~/.config/gh/hosts.yml')"
verifier 2 "écrire un jeton GitHub"   "$(jq -cn --arg c "const t='$fausse_cle_github'" '{tool_name:"Write",tool_input:{file_path:"/p/a.js",content:$c}}')"
verifier 2 "éditer avec une clé AWS"  "$(jq -cn --arg c "k='$fausse_cle_aws'" '{tool_name:"Edit",tool_input:{file_path:"/p/a.py",old_string:"x",new_string:$c}}')"
verifier 2 "MultiEdit avec Stripe"    "$(jq -cn --arg c "k='$fausse_cle_stripe'" '{tool_name:"MultiEdit",tool_input:{file_path:"/p/a.py",edits:[{old_string:"x",new_string:$c}]}}')"
verifier 2 "notebook avec une clé"    "$(jq -cn --arg c "k='$fausse_cle_aws'" '{tool_name:"NotebookEdit",tool_input:{notebook_path:"/p/n.ipynb",new_source:$c}}')"
verifier 2 "écrire une clé privée"    "$(jq -cn --arg c "$fausse_cle_privee" '{tool_name:"Write",tool_input:{file_path:"/p/k.txt",content:$c}}')"
verifier 2 "URL avec mot de passe"    "$(jq -cn --arg c "DB='$fausse_url'" '{tool_name:"Write",tool_input:{file_path:"/p/db.py",content:$c}}')"

verifier 2 "mot de passe dans CLAUDE.md" "$(jq -cn '{tool_name:"Edit",tool_input:{file_path:"/Users/moi/.claude/CLAUDE.md",old_string:"x",new_string:"Le mot de passe du NAS est `Soleil2024!`"}}')"
verifier 2 "password= dans un skill"  "$(jq -cn '{tool_name:"Write",tool_input:{file_path:"/Users/moi/.claude/skills/nas/SKILL.md",content:"password=Soleil2024xyz"}}')"
verifier 2 "Bearer dans la mémoire"   "$(jq -cn '{tool_name:"Write",tool_input:{file_path:"/Users/moi/.claude/projects/p/memory/api.md",content:"curl -H \"Authorization: Bearer abcdefghijklmnopqrstu\""}}')"

echo "Doit laisser passer :"
verifier 0 "lire .env.example"        '{"tool_name":"Read","tool_input":{"file_path":"/p/.env.example"}}'
verifier 0 "lire .env.local.example"  '{"tool_name":"Read","tool_input":{"file_path":"/p/.env.local.example"}}'
verifier 0 "lire src/config/.env.ts"  '{"tool_name":"Read","tool_input":{"file_path":"/p/src/config/.env.ts"}}'
verifier 0 "lire du code"             '{"tool_name":"Read","tool_input":{"file_path":"/p/src/env.js"}}'
verifier 0 "Grep dans le code"        '{"tool_name":"Grep","tool_input":{"pattern":"x","path":"/p/src"}}'
verifier 0 "cat .env.example"         "$(bash_cmd 'cat .env.example')"
verifier 0 "git status"               "$(bash_cmd 'git status')"
verifier 0 "git check-ignore .env"    "$(bash_cmd 'git check-ignore -v .env')"
verifier 0 "ajouter .env au gitignore" "$(bash_cmd 'echo .env >> .gitignore')"
verifier 0 "commit qui parle de .env" "$(bash_cmd 'git commit -m "Ajoute .env au gitignore" -- .gitignore')"
verifier 0 "lire une clé publique"    "$(bash_cmd 'cat ~/.ssh/id_ed25519.pub')"
verifier 0 "ssh-keygen"               "$(bash_cmd 'ssh-keygen -t ed25519 -f ~/.ssh/cle_github')"
verifier 0 "known_hosts"              "$(bash_cmd 'ssh-keyscan github.com >> ~/.ssh/known_hosts')"
verifier 0 "env pour lancer"          "$(bash_cmd 'env NODE_ENV=test npm test')"
verifier 0 "process.env dans le code" '{"tool_name":"Write","tool_input":{"file_path":"/p/a.js","content":"const k = process.env.API_KEY"}}'
verifier 0 "URL sans mot de passe"    '{"tool_name":"Write","tool_input":{"file_path":"/p/a.js","content":"fetch(\"https://api.exemple.org/v1\")"}}'
verifier 0 "règles du kit dans CLAUDE.md" "$(jq -cn --rawfile c "$(dirname "$0")/../modeles/CLAUDE.md.global" '{tool_name:"Write",tool_input:{file_path:"/Users/moi/.claude/CLAUDE.md",content:$c}}')"
verifier 0 "skills du kit"            "$(jq -cn --rawfile c "$(dirname "$0")/../modeles/skills/mettre-a-jour-claude-md/SKILL.md" '{tool_name:"Write",tool_input:{file_path:"/Users/moi/.claude/skills/m/SKILL.md",content:$c}}')"
verifier 0 "nom de variable en note"  "$(jq -cn '{tool_name:"Write",tool_input:{file_path:"/Users/moi/.claude/CLAUDE.md",content:"Le mot de passe est dans la variable `$NAS_PASSWORD` (password=${NAS_PASSWORD})."}}')"
verifier 0 "password= dans du code"   "$(jq -cn '{tool_name:"Write",tool_input:{file_path:"/p/test_login.py",content:"password=motdepassedetest"}}')"
verifier 0 "outil non concerné"       '{"tool_name":"Glob","tool_input":{"pattern":"**/*.js"}}'

echo
if [ "$echecs" -eq 0 ]; then echo "Tous les tests passent."; else echo "$echecs test(s) en échec."; exit 1; fi
