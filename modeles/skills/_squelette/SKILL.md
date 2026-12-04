---
name: nom-du-skill
description: <Ce que fait le skill, en une phrase.> Utiliser quand l'utilisateur <demande X, parle de Y,
  dit « Z »>. <Mots-clés qu'il emploie vraiment.>
---

# <Titre du skill>

<!--
Copie ce dossier dans ~/.claude/skills/<nom-du-skill>/ (ou <projet>/.claude/skills/), renomme-le,
puis remplis. Le dossier et le champ name portent le même nom, en minuscules avec des tirets.
Garde ce fichier sous 500 lignes : le détail va dans references/.
Aucun secret ici : nomme la variable d'environnement, jamais sa valeur.
-->

## Avant de commencer

- <Ce qu'il faut vérifier ou demander à l'utilisateur.>

## Étapes

1. <Action précise, à l'impératif.>
2. <Action suivante. Si une étape est mécanique : « Exécuter `scripts/<script>` ».>
3. <Vérification : comment savoir que c'est réussi.>

## Résultat attendu

<Un exemple concret du résultat.>

## En cas de problème

- <Erreur fréquente> : <quoi faire>.
- Pour les cas rares, lire `references/<fichier>.md`.
