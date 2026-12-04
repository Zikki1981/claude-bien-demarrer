---
name: message-de-commit
description: Prépare un commit propre à partir des changements en cours et rédige son message. Utiliser
  quand l'utilisateur demande de commiter, de faire un commit, de préparer un commit ou d'écrire un
  message de commit.
---

# Message de commit

## Étapes

1. Lancer `git status` et `git diff --staged`. Si rien n'est indexé, lancer `git diff`, puis proposer
   les fichiers à ajouter et attendre l'accord de l'utilisateur.
2. Vérifier ce qui part :
   - aucun fichier `.env`, clé, dump de base ou fichier volumineux ;
   - aucune note de travail (plan, compte rendu, `todo.md`) ;
   - si les changements mélangent plusieurs sujets, proposer de les découper en plusieurs commits.
3. Rédiger le message :
   - une première ligne de 60 caractères maximum, à l'impératif, qui dit **ce que fait** le commit ;
   - une ligne vide ;
   - si utile, 1 à 3 lignes sur le **pourquoi** (pas le comment : le diff le montre).
4. Montrer le message à l'utilisateur. Commiter seulement après son accord.
5. Ne jamais pousser : le push est une décision séparée de l'utilisateur.

## Exemples

Bon :

```
Ajoute la recherche par nom dans la liste des clients

La liste dépasse 500 entrées, le défilement ne suffit plus.
```

Mauvais :

```
modifs
fix
Mise à jour de clients.js, ajout d'une fonction filtrer() et d'un champ input
```

## Ce qu'un message ne contient jamais

- Une valeur de secret, une adresse de serveur privé, un nom de client.
- Le récit d'un incident : on décrit le changement, pas l'histoire qui y a mené.
