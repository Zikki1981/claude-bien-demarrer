# 2. Mémoire et contexte

Claude ne se souvient de rien d'une conversation à l'autre, sauf de ce qui est **écrit dans un fichier**.
Comprendre ça évite 80 % des frustrations.

## Deux choses différentes

| | Le contexte | La mémoire |
|---|---|---|
| C'est quoi | La conversation en cours | Des fichiers relus à chaque session |
| Durée | Disparaît au `/clear` ou à la fermeture | Permanente |
| Taille | Limitée, se remplit vite | Doit rester courte |
| Où | Nulle part sur disque à relire | CLAUDE.md, mémoire automatique |

## CLAUDE.md : la mémoire que tu écris

Claude lit automatiquement ces fichiers au démarrage, du plus général au plus précis :

| Fichier | Portée | Dans git ? |
|---|---|---|
| `~/.claude/CLAUDE.md` | Tous tes projets (tes préférences) | Non |
| `<projet>/CLAUDE.md` | Ce projet, partagé avec l'équipe | Oui |
| `<projet>/CLAUDE.local.md` | Ce projet, pour toi seul | Non (à ignorer) |
| `<projet>/<sous-dossier>/CLAUDE.md` | Lu quand Claude travaille dans ce dossier | Oui |

Modèles prêts à copier : [CLAUDE.md.global](../modeles/CLAUDE.md.global) et
[CLAUDE.md.projet](../modeles/CLAUDE.md.projet).

### Ce qu'on y met

- Les commandes du projet : lancer, tester, linter, construire.
- Les conventions qui ne se devinent pas en lisant le code.
- Les pièges : « ne jamais toucher à `migrations/` à la main », « l'API de test est lente, timeout 60 s ».
- Tes préférences : langue, style de réponse, niveau de détail.

### Ce qu'on n'y met pas

- **Aucun secret.** Ni mot de passe, ni clé, ni adresse de serveur privé.
- Ce que le code dit déjà (la liste des fichiers, l'architecture évidente).
- L'historique (« le 3 mars on a corrigé... ») : c'est le rôle de git.
- Des pavés. Au-delà de 200 lignes, Claude en retient moins. Sois bref et impératif.

### Garder CLAUDE.md vivant

Quand Claude refait la même erreur deux fois, ne le corrige pas seulement dans la conversation :
dis-lui « ajoute cette règle au CLAUDE.md du projet ». La correction survit alors à la session.
Relis le fichier de temps en temps et supprime ce qui n'est plus vrai.

Pour récupérer les règles du kit dans ton propre CLAUDE.md sans perdre les tiennes, demande
"mets à jour mon CLAUDE.md avec les règles du kit" (skill `mettre-a-jour-claude-md`).

On peut découper un gros CLAUDE.md : la syntaxe `@docs/conventions.md` à l'intérieur importe un
autre fichier.

## La mémoire automatique

Les versions récentes de Claude Code peuvent aussi prendre des notes elles-mêmes (préférences,
décisions, pièges rencontrés) dans un dossier de mémoire par projet, avec un index relu à chaque
session. Ce que tu dois savoir :

- Ce sont de simples fichiers texte sous `~/.claude/`. Tu peux les lire, les corriger, les supprimer.
- Demande explicitement : « retiens que je préfère pnpm à npm ». Ou l'inverse : « oublie ça ».
- Une note fausse est pire que pas de note : fais le ménage quand Claude s'appuie sur un fait périmé.
- Même règle que CLAUDE.md : jamais de secret dedans.

## Gérer le contexte

Le contexte est la mémoire de travail. Plus il est plein, plus Claude devient lent, cher et distrait.

- **`/clear` entre deux tâches sans rapport.** C'est le geste le plus rentable de tous.
- **`/compact` en cours de tâche** quand la conversation est longue mais que tu as besoin de la suite.
  Tu peux préciser quoi garder : `/compact garde les décisions sur le schéma de base de données`.
- **Avant de vider** : ce qui a été décidé et qui doit servir plus tard s'écrit d'abord quelque part
  (CLAUDE.md, un fichier de notes, un ticket).
- **Délègue les recherches longues à un sous-agent** (« utilise un agent pour trouver où est géré
  le paiement ») : il fouille dans son propre contexte et ne te rend que la conclusion.
- Ne colle pas un log de 5 000 lignes : donne le fichier, ou les 30 lignes autour de l'erreur.

## Où vivent tes conversations

Les conversations sont enregistrées en clair sur ton disque (sous `~/.claude/projects/`). Conséquence :
un secret collé dans le chat se retrouve dans ces fichiers. Raison de plus pour le
[guide 4](04-secrets.md).
