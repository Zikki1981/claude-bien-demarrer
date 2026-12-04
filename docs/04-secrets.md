# 4. Secrets

Un secret, c'est tout ce qui donne un accès : mot de passe, clé d'API, jeton, clé SSH, chaîne de
connexion à une base, cookie de session.

Une clé publiée sur GitHub est trouvée par des robots **en quelques minutes**. Supprimer le commit
ne suffit pas : l'historique, les copies et les caches l'ont déjà.

## Les règles

1. **Jamais dans le chat.** Ne colle pas une clé dans la conversation : elle part chez le
   fournisseur du modèle et reste en clair dans l'historique local de Claude Code.
2. **Jamais dans le code**, ni dans CLAUDE.md, ni dans un skill, ni dans un message de commit,
   ni dans une capture d'écran.
3. **Dans un fichier `.env` ignoré par git**, ou mieux dans un gestionnaire de secrets.
4. **Claude n'a pas besoin de lire la valeur.** Il a besoin du **nom** de la variable. Le
   programme lit la valeur au moment de s'exécuter.
5. **Un contrôle automatique** (gitleaks) refuse tout commit qui contient un secret.
6. **En cas de doute, on révoque.** Une clé qui a fui se remplace, elle ne se "nettoie" pas.

## Mise en place dans un projet

### Étape 1 : le fichier `.env` et son modèle

```bash
cp modeles/gitignore <projet>/.gitignore
```

```bash
cp modeles/.env.example <projet>/.env.example
```

- `.env` contient les vraies valeurs. Il est dans `.gitignore`. Tu le remplis **toi-même**, dans ton
  éditeur, pas via Claude.
- `.env.example` contient les mêmes noms **sans valeurs**. Il est commité : il documente ce dont le
  projet a besoin.

Vérifie que git ignore bien le fichier :

```bash
git check-ignore -v .env
```

### Étape 2 : empêcher Claude de lire les secrets

Deux couches, parce qu'une seule finit toujours par avoir un trou :

- **Les permissions** (`deny`) dans `settings.json` interdisent l'outil de lecture sur `.env`,
  `~/.ssh`, etc. Voir [modeles/settings.json](../modeles/settings.json).
- **Le hook** [bloque-secrets.sh](../modeles/hooks/bloque-secrets.sh) rattrape une partie de ce
  que les permissions laissent passer : un `cat .env` dans une commande shell, ou une clé que Claude
  s'apprêterait à écrire dans un fichier. C'est un ralentisseur contre les erreurs, pas une
  barrière : une commande déguisée peut passer.

Aucune de ces couches n'est étanche. La meilleure protection reste de ne pas avoir le secret dans le
projet du tout : voir le gestionnaire de secrets plus bas.

Installation : [guide 6](06-permissions-et-hooks.md).

### Étape 3 : gitleaks avant chaque commit

[gitleaks](https://github.com/gitleaks/gitleaks) cherche des secrets dans les fichiers et l'historique git.

Installation (macOS) :

```bash
brew install gitleaks pre-commit
```

Dans le projet :

```bash
cp modeles/pre-commit-config.yaml <projet>/.pre-commit-config.yaml
```

```bash
pre-commit install
```

À partir de là, un commit qui contient un secret est refusé avant même d'exister.

Scanner un projet existant, historique compris :

```bash
gitleaks git -v
```

### Étape 4 : gitleaks sur GitHub

Le filet de sécurité si quelqu'un a oublié `pre-commit install` :

```bash
mkdir -p <projet>/.github/workflows && cp modeles/github/workflows/gitleaks.yml <projet>/.github/workflows/
```

Chaque push et chaque pull request sont scannés. Fais-le **dès la création du dépôt**, pas après le
premier incident.

## Aller plus loin : un gestionnaire de secrets

Un `.env` reste un fichier en clair sur ton disque. Mieux : garder les secrets dans un gestionnaire
et les injecter au lancement. Exemples :

| Outil | Commande type |
|---|---|
| 1Password CLI | `op run --env-file=.env.tpl -- npm start` |
| Bitwarden Secrets Manager | `bws run -- npm start` |
| Doppler | `doppler run -- npm start` |
| Infisical | `infisical run -- npm start` |

Le fichier `.env.tpl` ne contient que des références (`op://Perso/Stripe/cle`), jamais de valeur :
il peut être commité.

## Les serveurs MCP

Quand tu connectes Claude à un outil externe (GitHub, une base, Notion...), la configuration demande
souvent un jeton.

- Dans un fichier `.mcp.json` partagé, référence une variable : `"GITHUB_TOKEN": "${GITHUB_TOKEN}"`.
  Jamais la valeur.
- Une commande `claude mcp add ... --env CLE=valeur` écrit la valeur en clair : dans ta
  configuration locale (`~/.claude.json`) par défaut, mais **dans `.mcp.json`, donc dans le dépôt**,
  avec `--scope project`. Avec cette option, ne passe jamais de valeur, seulement `${VARIABLE}`.
- Donne au jeton **le minimum de droits** (lecture seule si possible) et une date d'expiration.
- N'installe que des serveurs MCP de sources que tu connais : un serveur MCP exécute du code chez toi.

## Une clé a fui : quoi faire

Dans cet ordre, sans attendre :

1. **Révoquer la clé** chez le fournisseur (GitHub, Stripe, AWS...). C'est la seule étape qui protège vraiment.
2. **En créer une nouvelle** et la ranger correctement.
3. **Regarder les journaux** du service : la clé a-t-elle été utilisée par quelqu'un d'autre ?
4. **Ensuite seulement**, retirer la clé du code et, si le dépôt est public, de l'historique.

Et pour un mot de passe : s'il était réutilisé ailleurs, change-le **partout**.

## Bonnes habitudes

- Une clé par usage et par machine : si l'une fuit, tu sais laquelle révoquer sans tout casser.
- Le moins de droits possible, une expiration quand le service le permet.
- Double authentification sur GitHub, ton gestionnaire de mots de passe et ta messagerie.
- Avant de partager un écran, une capture ou un log, vérifie qu'aucune clé n'y apparaît.
