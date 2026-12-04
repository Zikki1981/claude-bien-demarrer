# 1. Premiers pas

## Installer

Suis la page officielle (elle change plus vite que ce guide) :
https://docs.anthropic.com/en/docs/claude-code/setup

Ensuite, dans le dossier de ton projet :

```bash
claude
```

Claude Code travaille dans le dossier où tu le lances. Il peut lire et modifier tout ce qui s'y
trouve. Ne le lance donc pas dans ton dossier personnel entier : toujours dans un projet précis.

## Les commandes utiles

| Commande | Usage |
|---|---|
| `/init` | Crée un CLAUDE.md de départ en lisant ton projet. À faire une fois par projet. |
| `/clear` | Vide la conversation. Entre deux sujets différents. |
| `/compact` | Résume la conversation pour libérer de la place. |
| `/memory` | Ouvre les fichiers de mémoire (CLAUDE.md) pour les modifier. |
| `/permissions` | Voir et régler ce que Claude peut faire sans demander. |
| `/agents` | Gérer les sous-agents. |
| `/mcp` | Gérer les connexions à des outils externes. |
| `/model` | Changer de modèle. |
| `Maj+Tab` | Passer d'un mode à l'autre, dont le **mode plan** (Claude réfléchit sans rien modifier). |
| `Échap` | Interrompre Claude. Deux fois : revenir à un message précédent. |

## Les modes de permission

- **Par défaut** : Claude demande avant chaque modification et chaque commande. Commence par là.
- **Accepter les modifications** : il modifie les fichiers sans demander, mais demande pour les commandes.
- **Plan** : il lit, réfléchit et propose, sans rien toucher. Idéal pour démarrer une tâche.

Évite le mode qui contourne toutes les permissions tant que tu ne maîtrises pas les garde-fous du
[guide 6](06-permissions-et-hooks.md).

## Ta première session

1. Lance `claude` dans un projet, tape `/init`, relis le CLAUDE.md produit et corrige-le.
2. Passe en mode plan (`Maj+Tab`) et décris une petite tâche.
3. Lis le plan, demande des changements, puis valide.
4. Relis le diff (`git diff`) avant de commiter.

## Bien formuler une demande

- Dis **quoi** et **pourquoi**, pas seulement quoi : « ajoute un cache sur cette fonction, elle est
  appelée 200 fois par page ».
- Donne **le critère de réussite** : « les tests passent », « la page charge en moins d'une seconde ».
- Montre **où regarder** : nom de fichier, message d'erreur complet, capture d'écran.
- Une demande à la fois. Trois sujets dans un message donnent trois travaux à moitié faits.
