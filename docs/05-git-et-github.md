# 5. Git et GitHub

Git est ton filet de sécurité : tant que tout est commité, n'importe quelle bêtise de Claude
s'annule en une commande. Travailler avec Claude sans git, c'est travailler sans sauvegarde.

## Mettre un projet sous git

```bash
git init
```

```bash
cp modeles/gitignore .gitignore
```

Puis installe gitleaks comme décrit au [guide 4](04-secrets.md) **avant le premier commit**.

## Les habitudes

- **Commite avant de lancer Claude sur une tâche.** Tu repars d'un état propre, et `git diff` montre
  exactement ce qu'il a changé.
- **Relis le diff** avant chaque commit. Demande à Claude "explique-moi ce diff" si besoin.
- **Une branche par sujet** : `git switch -c ajout-recherche`. `main` reste toujours fonctionnel.
- **Des petits commits** qui font une chose chacun. Le skill
  [message-de-commit](../modeles/skills/message-de-commit/SKILL.md) écrit les messages pour toi.
- **Annuler** : `git restore <fichier>` annule les modifications non commitées d'un fichier, **sans
  retour possible** : regarde d'abord `git diff <fichier>`.
- **Abandonner une branche ratée** : commite ou annule d'abord ce qui est en cours (`git status`
  doit être propre), puis `git switch main`. La branche existe toujours ; la supprimer avec
  `git branch -D <branche>` est définitif.

## Pousser sur GitHub

### Se connecter

Installe la CLI GitHub et connecte-toi une fois :

```bash
brew install gh
```

```bash
gh auth login
```

Choisis HTTPS et la connexion par navigateur : pas de clé à manipuler. Si tu préfères SSH, génère
une clé **dédiée** avec une phrase de passe (`ssh-keygen -t ed25519`) et n'envoie à GitHub que la
partie `.pub`.

### Créer le dépôt

**Toujours privé par défaut**, même pour un projet que tu comptes partager. Un dépôt public est lu
par des robots qui cherchent des clés dans les minutes qui suivent chaque push. Le rendre public est
une décision à part, prise après un scan gitleaks (plus bas). Le CLAUDE.md du kit interdit à Claude
de créer un dépôt public ou de changer la visibilité de lui-même.

```bash
gh repo create mon-projet --private --source=. --push
```

### Avant chaque push

1. `git status` : rien d'inattendu ? Pas de `.env`, pas de dump de base, pas de gros fichier ?
2. `git diff origin/main` : relire ce qui part.
3. Le hook gitleaks a tourné au commit ; la CI GitHub le refera au push.

### Rendre un dépôt public

Avant de basculer :

```bash
gitleaks git -v
```

Ce scan couvre **tout l'historique**. Un secret supprimé il y a six mois est toujours lisible dans
l'historique : s'il en trouve un, révoque la clé (voir [guide 4](04-secrets.md)) avant toute chose.

## Laisser Claude utiliser git et GitHub

Claude sait faire des commits, créer des branches et ouvrir des pull requests avec `gh`. Règles
raisonnables :

- Lecture libre : `git status`, `git diff`, `git log`.
- Commit : oui, mais tu relis le diff.
- **Push et pull request : il demande d'abord.** C'est ce que fait le
  [settings.json](../modeles/settings.json) proposé (`ask` sur `git push`).
- Jamais de `git push --force` sur `main`, jamais de réécriture d'historique sans que tu comprennes pourquoi.

## Protéger `main` (optionnel, utile à plusieurs)

Dans GitHub : Settings > Branches > Add rule sur `main`, cocher "Require a pull request before
merging" et "Require status checks" avec le job gitleaks. Coche aussi "Do not allow bypassing the
above settings" : sans elle, la règle ne s'applique pas aux administrateurs, donc ni à toi ni à un
Claude qui pousse avec ton compte.
