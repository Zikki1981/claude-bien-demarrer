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
- `deny` : interdit, même si tu cliques "autoriser" par erreur ailleurs. `deny` l'emporte sur le reste.

Exemple commenté : [modeles/settings.json](../modeles/settings.json).

### Installer le modèle

Si tu n'as pas encore de `~/.claude/settings.json` :

```bash
cp modeles/settings.json ~/.claude/settings.json
```

Si tu en as déjà un, ne l'écrase pas : demande à Claude "fusionne modeles/settings.json dans mon
~/.claude/settings.json sans rien perdre", puis relis le résultat.

### Principe

- Commence strict. Quand une demande revient vingt fois et qu'elle est sans risque, ajoute-la à `allow`.
- Ce qui écrit, supprime, publie ou paie se demande toujours.
- Lire n'est pas sans risque pour autant : une lecture peut exposer un secret ou des données
  personnelles, ou faire entrer une injection de prompt (voir [guide 7](07-methode.md)). Autorise la
  lecture du projet, pas de tout ton disque.
- Les chemins sensibles (`.env`, `~/.ssh`, `~/.aws`) sont en `deny`.
- Une règle `deny` sur une commande shell se contourne facilement (autre ordre des options, autre
  outil). Pour une commande vraiment dangereuse, préfère `ask` : tu vois toujours la commande exacte.

## Les hooks

Un hook est un script que Claude Code exécute **automatiquement** à un moment précis : avant un
outil, après un outil, à la fin d'une réponse... Contrairement à une consigne dans CLAUDE.md, un
hook ne s'oublie pas : c'est le programme qui l'applique, pas le modèle.

Le hook fourni, [bloque-secrets.sh](../modeles/hooks/bloque-secrets.sh), tourne **avant** chaque
lecture, recherche, écriture ou commande shell. Il refuse :

- de lire ou fouiller un fichier sensible (`.env`, clés privées, `credentials`, dossier `secrets/`...) ;
- une commande shell qui touche un `.env` ou une clé privée, ou qui affiche toutes les variables
  d'environnement (`env`, `printenv`) ;
- d'écrire un texte qui ressemble à une clé (GitHub, OpenAI, Anthropic, AWS, Stripe, Slack, Google,
  clé privée) ou à une adresse de base de données avec mot de passe.

Quand il refuse, il sort avec le code 2 et explique pourquoi : Claude lit le message et change d'approche.

**Ce que le hook n'est pas.** C'est un ralentisseur contre les erreurs, pas une barrière. Une
commande déguisée (nom de fichier construit, script Python) passe. Ta vraie protection reste :
les secrets dans un gestionnaire ou hors du projet, des jetons à droits limités, et gitleaks.

**Faux positifs.** Il bloque parfois une commande innocente, par exemple
`docker compose --env-file .env up`. Lance-la toi-même : dans Claude Code, une ligne qui commence
par `!` s'exécute directement comme commande shell, sans passer par le hook.

### L'installer

`./installer.sh` copie le script dans `~/.claude/hooks/`. Il faut ensuite le déclarer dans
`~/.claude/settings.json` (déjà fait si tu as copié le modèle) :

```json
"hooks": {
  "PreToolUse": [
    {
      "matcher": "Read|Edit|MultiEdit|Write|NotebookEdit|Grep|Bash",
      "hooks": [{ "type": "command", "command": "$HOME/.claude/hooks/bloque-secrets.sh" }]
    }
  ]
}
```

Il a besoin de `jq` (`brew install jq`). Sans `jq`, il bloque tout par prudence : Claude ne peut
plus rien lire ni lancer tant que `jq` n'est pas installé.

Si le script déclaré est absent (settings.json copié sans lancer l'installeur), Claude Code signale
une erreur de hook mais **ne bloque rien** : rien n'est protégé. Lance donc bien `./installer.sh`.

Pour vérifier que le hook installé marche :

```bash
./tests/test-bloque-secrets.sh ~/.claude/hooks/bloque-secrets.sh
```

### Les deux autres hooks du kit

- [garde-git.sh](../modeles/hooks/garde-git.sh) : refuse `gh repo create` sans `--private` et tout
  passage d'un dépôt en public (c'est à toi de le faire, après un scan gitleaks). Te demande
  confirmation avant une commande git qui détruit du travail : push forcé, `reset --hard`,
  `clean -f`, `restore .`, `branch -D`, `stash drop`, `rebase`.
- [garde-notes.sh](../modeles/hooks/garde-notes.sh) : refuse qu'une note de travail de Claude
  (`HANDOFF*`, `PLAN*`, `RUNBOOK*`, `tasks/todo.md`...) soit écrite dans un dépôt git. Elle va dans
  `~/notes/<projet>/`.

Ils sont déclarés dans le même [settings.json](../modeles/settings.json). Test :

```bash
./tests/test-gardes.sh ~/.claude/hooks
```

## Le mod masque-secrets (app de bureau)

Un hook peut refuser une action, mais il ne peut pas modifier ce que Claude lit. Le mod
[masque-secrets](../mods/masque-secrets) le peut : dans **tout résultat d'outil** (sortie d'une
commande, fichier lu, réponse d'un service), il remplace jetons, clés et mots de passe par un
masque avant que Claude ne les voie et avant qu'ils ne soient enregistrés dans l'historique.
Il refuse aussi d'écrire un secret dans un CLAUDE.md, un skill ou la mémoire, et de réécrire un
fichier avec le masque à la place du vrai secret.

Les mods sont une fonction de l'app de bureau Claude. `./installer.sh` copie le mod dans
`~/.claude/mods/masque-secrets` ; pour l'activer, ajoute ce chemin (complet, sans `~`) à la
variable `CLAUDE_CODE_PLUGIN_DIRS` de la section `env` de `~/.claude/settings.json` :

```json
"env": {
  "CLAUDE_CODE_PLUGIN_DIRS": "/Users/<toi>/.claude/mods/masque-secrets"
}
```

Puis relance l'app. Quand il masque quelque chose, une notification "un secret a été masqué"
s'affiche.

## Le mod reponse-courte (app de bureau)

Le mod [reponse-courte](../mods/reponse-courte) rappelle à Claude, à chaque message, de répondre en
15 lignes au plus, sans détail technique non demandé. Si une réponse dépasse, tu vois une
notification et Claude reçoit un rappel au message suivant. Moins à lire pour toi, moins de jetons
consommés (voir [guide 9](09-deleguer.md)).

La limite et la langue se changent en haut de `hooks/i18n.ts` (`LIMIT`, `LANG`).

## Le mod panneau-agents (app de bureau)

Le mod [panneau-agents](../mods/panneau-agents) affiche une barre de progression au-dessus de la
saisie et un panneau des sous-agents (`/agents-info`) : ceux qui tournent, ceux qui ont fini, avec
leur modèle, leur progression, leur contexte, un **coût estimé** et la durée. C'est le meilleur
moyen de voir si tu délègues au bon modèle (voir [guide 9](09-deleguer.md)). Le coût est une
estimation à partir des jetons, pas une facture.

Il vient de [savvy-progress](https://github.com/johnnyvizz/claude-kit) (johnnyvizz, licence MIT),
avec des traductions et des gardes d'erreur en plus.

## Activer les mods

Ajoute les chemins des mods voulus, séparés par `:`, à `CLAUDE_CODE_PLUGIN_DIRS` :

```json
"env": {
  "CLAUDE_CODE_PLUGIN_DIRS": "/Users/<toi>/.claude/mods/masque-secrets:/Users/<toi>/.claude/mods/reponse-courte:/Users/<toi>/.claude/mods/panneau-agents"
}
```

Puis relance l'app.

### D'autres hooks utiles

- Formater le code après chaque modification (`PostToolUse` sur `Edit|Write`, qui lance prettier ou black).
- Lancer les tests rapides à la fin d'une réponse (`Stop`).
- Une notification quand Claude attend ta réponse (`Notification`).

Règle d'or : un hook doit être **rapide** et **prévisible**. Un hook lent ralentit chaque action.
