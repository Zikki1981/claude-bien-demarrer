# 6. Permissions et hooks

## Les permissions

Elles se règlent dans un fichier `settings.json` :

| Fichier | Portée |
|---|---|
| `~/.claude/settings.json` | Toi, tous les projets |
| `<projet>/.claude/settings.json` | Le projet, partagé via git |
| `<projet>/.claude/settings.local.json` | Le projet, pour toi seul (ignoré par git) |

Trois listes :

- `allow` : Claude le fait sans demander (commandes de lecture, tests).
- `ask` : Claude demande toujours (push, suppression).
- `deny` : interdit, même si tu cliques « autoriser » par erreur ailleurs. `deny` l'emporte sur le reste.

Exemple commenté : [modeles/settings.json](../modeles/settings.json).

### Installer le modèle

Si tu n'as pas encore de `~/.claude/settings.json` :

```bash
cp modeles/settings.json ~/.claude/settings.json
```

Si tu en as déjà un, ne l'écrase pas : demande à Claude « fusionne modeles/settings.json dans mon
~/.claude/settings.json sans rien perdre », puis relis le résultat.

### Principe

- Commence strict. Quand une demande revient vingt fois et qu'elle est sans risque, ajoute-la à `allow`.
- Ce qui lit est sûr ; ce qui écrit, supprime, publie ou paie se demande.
- Les chemins sensibles (`.env`, `~/.ssh`, `~/.aws`) sont en `deny`.

## Les hooks

Un hook est un script que Claude Code exécute **automatiquement** à un moment précis : avant un
outil, après un outil, à la fin d'une réponse... Contrairement à une consigne dans CLAUDE.md, un
hook ne s'oublie pas : c'est le programme qui l'applique, pas le modèle.

Le hook fourni, [bloque-secrets.sh](../modeles/hooks/bloque-secrets.sh), tourne **avant** chaque
lecture, écriture ou commande shell. Il refuse :

- de lire un fichier sensible (`.env`, clés privées, `credentials`...) ;
- une commande shell qui touche un `.env` ;
- d'écrire dans un fichier un texte qui ressemble à une clé (GitHub, OpenAI, Anthropic, AWS, Slack,
  clé privée).

Quand il refuse, il sort avec le code 2 et explique pourquoi : Claude lit le message et change d'approche.

### L'installer

`./installer.sh` copie le script dans `~/.claude/hooks/`. Il faut ensuite le déclarer dans
`~/.claude/settings.json` (déjà fait si tu as copié le modèle) :

```json
"hooks": {
  "PreToolUse": [
    {
      "matcher": "Read|Edit|Write|Bash",
      "hooks": [{ "type": "command", "command": "$HOME/.claude/hooks/bloque-secrets.sh" }]
    }
  ]
}
```

Il a besoin de `jq` (`brew install jq`). Pour vérifier qu'il marche :

```bash
./tests/test-bloque-secrets.sh
```

### D'autres hooks utiles

- Formater le code après chaque modification (`PostToolUse` sur `Edit|Write`, qui lance prettier ou black).
- Lancer les tests rapides à la fin d'une réponse (`Stop`).
- Une notification quand Claude attend ta réponse (`Notification`).

Règle d'or : un hook doit être **rapide** et **prévisible**. Un hook lent ralentit chaque action.
