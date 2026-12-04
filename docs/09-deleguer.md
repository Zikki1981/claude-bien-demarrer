# 9. Déléguer au bon modèle

Tout faire avec le plus gros modèle, c'est comme faire porter les cartons par l'architecte : ça
marche, mais c'est lent et cher. Le bon réflexe : **le gros modèle décide, les petits exécutent.**

## Les trois familles

| Modèle | Fort pour | Coût |
|---|---|---|
| **Opus** | Concevoir, déboguer un problème difficile, juger d'un risque, relire | Le plus cher, le plus lent |
| **Sonnet** | Écrire du code bien défini, appliquer un plan, modifier des fichiers | Intermédiaire |
| **Haiku** | Chercher, lire, collecter, résumer, vérifier | Le moins cher, le plus rapide |

Et pour chacun, un **niveau d'effort** (temps de réflexion) : bas, moyen, élevé et au-delà. Plus
d'effort = meilleur sur les problèmes durs, mais plus lent et plus cher. Sur une tâche simple, un
effort élevé n'apporte rien.

## Quel modèle pour quelle tâche

| Tâche | Modèle | Effort |
|---|---|---|
| Trouver où quelque chose est fait dans le code, lister des fichiers, résumer un log | Haiku | bas |
| Relevés, vérifications, attendre la fin d'une commande et rapporter | Haiku | bas |
| Appliquer un plan déjà écrit, renommer, déplacer, mettre à jour des fichiers | Sonnet | bas à moyen |
| Écrire une fonction ou un test bien spécifié, corriger un bug compris | Sonnet | moyen |
| Concevoir une fonctionnalité, choisir une architecture | Opus | élevé |
| Bug qu'on ne comprend pas, problème de performance, sécurité | Opus | élevé |
| Action irréversible (suppression, migration, production) : décider et vérifier | Opus | élevé |
| Relire un travail | un autre modèle que celui qui l'a fait | élevé |

En cas de doute : commence plus petit, monte d'un cran si le résultat ne tient pas.

## Comment faire

**Changer le modèle de la conversation** : `/model` (le niveau d'effort se règle au même endroit
selon ta version). Utile quand toute la session est d'un même niveau.

**Confier une partie à un sous-agent** : demande-le simplement.

```text
Lance un sous-agent Haiku pour lister tous les endroits où on envoie un e-mail,
avec fichier et ligne. Il ne modifie rien.
```

```text
Lance un sous-agent Sonnet pour appliquer l'étape 2 du plan : renommer `client` en `customer`
dans src/, lancer les tests, et me rapporter la sortie.
```

**Des agents prêts à l'emploi** : le kit fournit deux modèles d'agents, chacun avec son modèle
fixé dans son en-tête (`model:`) :

- [chercheur](../modeles/agents/chercheur.md) : Haiku, lecture seule, trouve et rapporte ;
- [executant](../modeles/agents/executant.md) : Sonnet, applique un plan précis et s'arrête au moindre écart.

Avec le [relecteur](../modeles/agents/relecteur.md), tu as le trio de base : chercher, exécuter, relire.

**Plusieurs tâches indépendantes** : dans l'app de bureau, tu peux ouvrir plusieurs sessions en
parallèle, chacune avec son modèle. Une session par tâche qui a sa propre fin (une branche, une PR).

## Le brief : la clé d'une bonne délégation

Un sous-agent ne sait **que ce que tu lui écris**. Il ne voit pas ta conversation. Un brief fermé
tient en dix lignes :

```text
Objectif : <le résultat attendu, en une phrase>.
Fichiers : <où travailler>. Ne touche à rien d'autre.
Règles : <ce qui est interdit : pousser, supprimer, toucher à .env...>.
Arrête-toi et rapporte si : <cas imprévu, test qui échoue, fichier absent>.
Fini quand : <critère vérifiable : tests verts, liste complète...>.
Rapport : <format court : ce qui est fait, ce qui ne l'est pas, sortie des commandes>.
```

Si tu n'arrives pas à écrire ce brief, c'est que la tâche n'est pas prête à être déléguée :
réfléchis-y d'abord avec le gros modèle.

## Ce qu'on ne délègue pas

- **Les décisions** : choix d'architecture, arbitrages, ce qui part en production.
- **Les actions irréversibles** : le gros modèle les prépare, tu les valides.
- **La relecture finale** : le rapport d'un sous-agent est affirmé avec la même assurance qu'il
  ait réussi ou non. Relis le résultat (le diff, la sortie) avant de le croire.

## Réduire l'usage au quotidien

- **Le bon modèle et le bon effort** pour chaque tâche (tableau plus haut) : c'est le premier levier.
- **`/clear` entre deux sujets** : chaque message renvoie tout le contexte, un contexte vide coûte moins.
- **Des réponses courtes** : le mod [reponse-courte](../mods/reponse-courte) (app de bureau) limite
  les réponses à 15 lignes sans détail technique non demandé. Voir le [guide 6](06-permissions-et-hooks.md).
- **Les recherches longues en sous-agent Haiku** : ta conversation ne reçoit que la conclusion, pas
  les dizaines de fichiers lus.
- **Regarder ce que coûte chaque agent** : le mod [panneau-agents](../mods/panneau-agents) (app de
  bureau) affiche modèle, contexte et coût estimé de chaque sous-agent.
- **Des fichiers plutôt que des collages** : donne le chemin d'un log, pas ses 5 000 lignes.

## Les pièges

- **Déléguer pour déléguer** : trois lectures de fichier vont plus vite à faire soi-même qu'à briefer.
- **Dix agents en parallèle** : chacun consomme. Lance-en quelques-uns, sur des tâches vraiment indépendantes.
- **L'agent qui confirme ton idée** : si tu lui donnes ton hypothèse, il la trouvera. Pour un avis
  neuf, donne-lui le code et la question, pas ta conclusion.
- **Deux agents sur les mêmes fichiers** : ils s'écrasent. Un fichier, un seul agent à la fois.
