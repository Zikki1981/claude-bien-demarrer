# Bien démarrer avec Claude Code

Un kit pour partir du bon pied avec Claude Code : les bonnes habitudes, des modèles prêts à copier,
et des garde-fous pour ne jamais laisser fuir un mot de passe ou une clé d'API.

Pas une usine à gaz : de quoi travailler proprement sur des projets perso ou de petite équipe.

## Installation en une fois

Le plus simple : colle le prompt de [INSTALLATION-AVEC-CLAUDE.md](INSTALLATION-AVEC-CLAUDE.md) dans
Claude Code. Il installe le kit, configure les garde-fous et vérifie tes dépôts GitHub en te
demandant ton accord à chaque étape.

## Par où commencer

| Ordre | Guide | Ce que tu y apprends |
|---|---|---|
| 1 | [Premiers pas](docs/01-premiers-pas.md) | Installer, lancer, les 10 commandes utiles |
| 2 | [Mémoire et contexte](docs/02-memoire.md) | CLAUDE.md, mémoire automatique, `/clear` et `/compact` |
| 3 | [Créer un skill](docs/03-skills.md) | Écrire un skill qui se déclenche au bon moment |
| 4 | [Secrets](docs/04-secrets.md) | Où ranger les clés, comment empêcher Claude de les lire, gitleaks |
| 5 | [Git et GitHub](docs/05-git-et-github.md) | Dépôt privé, branches, pousser sans risque |
| 6 | [Permissions et hooks](docs/06-permissions-et-hooks.md) | Ce que Claude a le droit de faire seul |
| 7 | [Méthode de travail](docs/07-methode.md) | Plan avant code, petits pas, vérifier |
| 8 | [Leçons apprises à la dure](docs/08-lecons.md) | Les erreurs qui coûtent des semaines, pour ne pas les refaire |
| 9 | [Déléguer au bon modèle](docs/09-deleguer.md) | Opus, Sonnet ou Haiku, quel effort, et comment briefer un sous-agent |

Compte une heure pour tout lire. Les guides 2, 4 et 8 sont les plus importants.

## Installation à la main

```bash
git clone https://github.com/Zikki1981/claude-bien-demarrer.git
```

```bash
cd claude-bien-demarrer && ./installer.sh
```

Le script copie dans `~/.claude/` le CLAUDE.md global, trois hooks de protection, trois mods
(masque-secrets, reponse-courte, panneau-agents), deux skills et trois agents (relecteur, chercheur, exécutant). Il n'écrase jamais tes fichiers personnels
(CLAUDE.md, skill et agents d'exemple). Les fichiers propres au kit (hooks, mod, skill de mise à jour)
sont mis à jour à chaque lancement ; si tu les avais modifiés, l'ancienne version est gardée à côté.
Il n'installe pas `settings.json` à ta place : la marche à suivre est dans le [guide 6](docs/06-permissions-et-hooks.md).

## Tu as déjà un CLAUDE.md ?

Après l'installation, lance `claude` n'importe où et demande :

> mets à jour mon CLAUDE.md avec les règles du kit

Le skill `mettre-a-jour-claude-md` compare ton fichier aux [règles du kit](modeles/CLAUDE.md.global),
te liste ce qui manque et ce qui se contredit, et n'ajoute que ce que tu acceptes. Il ne supprime
jamais tes propres règles. Refais-le après chaque `git pull` du kit pour récupérer les nouvelles règles.

## Contenu

```
docs/                       les guides
modeles/
  CLAUDE.md.global          consignes valables pour tous tes projets (~/.claude/CLAUDE.md)
  CLAUDE.md.projet          à mettre à la racine d'un projet
  settings.json             permissions et hooks conseillés
  hooks/bloque-secrets.sh   empêche Claude de lire ou d'écrire un secret
  hooks/garde-git.sh        dépôts privés par défaut, confirmation avant une commande git destructrice
  hooks/garde-notes.sh      les notes de travail de Claude restent hors des dépôts
  skills/_squelette/        point de départ pour un nouveau skill
  skills/message-de-commit/ un skill complet, à lire comme exemple
  skills/mettre-a-jour-claude-md/  fusionne les règles du kit dans ton CLAUDE.md
  agents/relecteur.md       un sous-agent qui relit ton code
  agents/chercheur.md       un sous-agent Haiku qui cherche sans rien modifier
  agents/executant.md       un sous-agent Sonnet qui applique un plan précis
  gitignore                 base de .gitignore qui exclut les secrets
  .env.example              modèle de fichier d'environnement, sans valeurs
  pre-commit-config.yaml    gitleaks avant chaque commit
  github/workflows/         gitleaks en CI sur GitHub
mods/masque-secrets/        (app de bureau) masque les secrets dans tout ce que Claude lit
mods/reponse-courte/        (app de bureau) réponses courtes, moins de lecture et moins d'usage
mods/panneau-agents/        (app de bureau) panneau des sous-agents : modèle, progression, coût estimé
installer.sh
tests/                      tests des hooks et de la synchro des règles
```

## Les 6 règles à retenir

1. **Tout dépôt GitHub est privé par défaut.** Le rendre public est une décision à part, prise
   après un scan gitleaks de tout l'historique, jamais une option laissée par défaut.
2. **Un secret ne s'écrit jamais dans le chat**, ni dans le code, ni dans CLAUDE.md, ni dans un skill.
3. **Demande un plan avant le code** dès que la tâche touche plus d'un fichier.
4. **Relis le diff** avant chaque commit. Claude se trompe avec assurance.
5. **Une tâche, une conversation.** `/clear` entre deux sujets.
6. **Ce que Claude doit retenir s'écrit dans CLAUDE.md**, pas dans la conversation.

## Documentation officielle

- Claude Code : https://docs.anthropic.com/en/docs/claude-code/overview
- Skills : https://docs.anthropic.com/en/docs/claude-code/skills
- Réglages et permissions : https://docs.anthropic.com/en/docs/claude-code/settings
- Hooks : https://docs.anthropic.com/en/docs/claude-code/hooks
