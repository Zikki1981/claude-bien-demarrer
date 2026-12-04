# Installer le kit en laissant Claude faire

Le plus simple : Claude Code installe et configure le kit lui-même. Il te demandera ton accord à
chaque étape qui modifie ta machine, et te laissera taper toi-même tout ce qui touche à tes
identifiants.

## Avant de commencer

- Claude Code est installé et tu as pu le lancer une fois : https://docs.anthropic.com/en/docs/claude-code/setup
- Tu as un compte GitHub. Active la double authentification si ce n'est pas fait :
  https://github.com/settings/security

## Le prompt

Ouvre un terminal, lance `claude` depuis ton dossier personnel, et colle tout le bloc ci-dessous.

```text
Installe et configure pour moi le kit "claude-bien-demarrer" :
https://github.com/Zikki1981/claude-bien-demarrer

Règles pour toute l'installation :
- Demande mon accord avant chaque installation de logiciel et avant chaque écriture dans ~/.claude.
- Ne lis, n'affiche et ne manipule jamais un mot de passe, un jeton ou une clé. Si une étape
  demande un identifiant, dis-moi la commande exacte et je la taperai moi-même avec le préfixe !.
- Le seul service connecté est GitHub. N'utilise et ne configure aucun autre service.
- Ne crée, ne modifie et ne rends public aucun dépôt GitHub sans mon accord explicite.
- Montre-moi la sortie réelle des commandes importantes, pas un résumé.

Étapes :
1. Vérifie ce qui est installé : git, gh (CLI GitHub), jq, gitleaks, pre-commit, et Homebrew si je
   suis sur macOS. Liste ce qui manque et propose de l'installer (brew sur macOS, le gestionnaire de
   paquets de mon système sinon).
2. Vérifie ma connexion GitHub avec `gh auth status`. Si je ne suis pas connecté, demande-moi de
   taper moi-même `! gh auth login` (HTTPS, connexion par navigateur), puis revérifie.
3. Clone le kit dans ~/github/claude-bien-demarrer (ou fais un `git pull` s'il y est déjà).
   Lis le README et les guides docs/04-secrets.md et docs/06-permissions-et-hooks.md avant de continuer.
4. Lance ./installer.sh et montre-moi sa sortie.
5. Permissions et hook : si ~/.claude/settings.json n'existe pas, propose de copier
   modeles/settings.json. S'il existe, fusionne-y modeles/settings.json sans rien retirer de mes
   réglages, montre-moi le diff et attends mon accord avant d'écrire.
6. Vérifie les hooks installés : ./tests/test-bloque-secrets.sh ~/.claude/hooks/bloque-secrets.sh
   puis ./tests/test-gardes.sh ~/.claude/hooks
   Si j'utilise l'app de bureau Claude, propose d'activer les mods masque-secrets, reponse-courte et panneau-agents comme l'explique
   docs/06-permissions-et-hooks.md : montre-moi le changement de ~/.claude/settings.json et
   attends mon accord.
7. CLAUDE.md : si j'avais déjà un ~/.claude/CLAUDE.md, utilise le skill mettre-a-jour-claude-md pour
   y ajouter les règles du kit. Sinon, montre-moi celui installé et propose d'adapter la langue et
   mes préférences.
8. Dépôts privés par défaut : liste mes dépôts GitHub publics (`gh repo list --visibility public`).
   Pour chacun, demande-moi s'il doit vraiment être public. Ne change rien toi-même : donne-moi la
   commande pour ceux que je veux passer en privé. Pour ceux qui restent publics et que j'ai en
   local, lance `gitleaks git -v` dessus et montre-moi le résultat.
9. Rappelle-moi d'activer la protection contre l'envoi de secrets sur GitHub (je le fais moi-même) :
   https://github.com/settings/security_analysis , option "Push protection for yourself".
10. Termine par un bilan : ce qui est installé, ce qui a été vérifié, ce qui reste à faire de mon
    côté, et dis-moi de relancer Claude Code pour que les hooks et le mod soient pris en compte.
```

## Ensuite

- Relance Claude Code. Tape `/hooks` pour voir les hooks `bloque-secrets`, `garde-git` et `garde-notes` actifs.
- Lis au moins les guides [2](docs/02-memoire.md), [4](docs/04-secrets.md) et [8](docs/08-lecons.md).
- Pour chaque nouveau projet, demande à Claude :

```text
Prépare ce dossier comme nouveau projet : git init, .gitignore du kit, .env.example,
gitleaks en pre-commit et en CI (modèles de ~/github/claude-bien-demarrer/modeles), puis /init.
Crée le dépôt GitHub en privé seulement quand je te le demande.
```

- Pour récupérer les nouveautés du kit :

```text
Mets à jour le kit claude-bien-demarrer (git pull puis ./installer.sh), puis mets à jour mon
CLAUDE.md avec les règles du kit.
```
