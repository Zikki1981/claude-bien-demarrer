---
name: mettre-a-jour-claude-md
description: Met à jour le CLAUDE.md de l'utilisateur (global ou de projet) avec les règles du kit
  claude-bien-demarrer, sans perdre ses propres règles. Utiliser quand l'utilisateur demande de mettre
  à jour, compléter, vérifier ou relire son CLAUDE.md, d'ajouter les règles du kit, ou de comparer son
  CLAUDE.md aux bonnes pratiques.
---

# Mettre à jour un CLAUDE.md avec les règles du kit

Les règles de référence sont dans `references/regles-du-kit.md` (à côté de ce fichier).

## Étapes

1. Demander quel fichier mettre à jour si ce n'est pas clair :
   - `~/.claude/CLAUDE.md` pour les règles globales (cas par défaut) ;
   - `<projet>/CLAUDE.md` pour un projet : dans ce cas, ne proposer que les règles utiles au projet.
2. Lire le fichier cible en entier. S'il n'existe pas, proposer de le créer à partir de
   `references/regles-du-kit.md` et passer à l'étape 6.
3. Lire `references/regles-du-kit.md`.
4. Comparer règle par règle, **sur le sens et non sur les mots**. Classer chaque règle du kit :
   - **déjà là** : l'utilisateur a une règle équivalente, même formulée autrement ;
   - **manquante** : rien d'équivalent ;
   - **en conflit** : l'utilisateur a une règle qui dit le contraire.
5. Présenter le bilan à l'utilisateur, court :
   - le nombre de règles déjà présentes ;
   - la liste des règles manquantes, groupées par section ;
   - chaque conflit, avec sa règle et celle du kit côte à côte. **Sa règle gagne par défaut** :
     ne proposer de la changer que s'il le demande.
   Demander lesquelles ajouter (toutes, certaines, aucune).
6. Écrire uniquement ce qui a été accepté :
   - ajouter chaque règle dans la section correspondante du fichier, ou créer la section si elle manque ;
   - **ne jamais supprimer ni reformuler** une règle de l'utilisateur sans son accord explicite ;
   - garder le style du fichier (langue, ton, puces).
7. Montrer le diff de ce qui a changé.
8. Vérifier qu'aucun secret, mot de passe, adresse de serveur privé ou nom de client ne se trouve
   dans le fichier. S'il y en a, le signaler sans le recopier et proposer de le retirer.
9. Si le fichier dépasse 200 lignes, le signaler et proposer de déplacer le détail dans des fichiers
   importés avec la syntaxe `@chemin/vers/fichier.md`.

## Ce que ce skill ne fait pas

- Il ne modifie pas `settings.json` ni les hooks : pour cela, voir le guide
  `docs/06-permissions-et-hooks.md` du kit.
- Il n'écrase jamais le fichier entier.
