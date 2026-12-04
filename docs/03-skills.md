# 3. Créer un skill

Un skill est un dossier avec un fichier `SKILL.md` : des instructions que Claude charge **seulement
quand la tâche en a besoin**. CLAUDE.md est lu à chaque fois ; un skill, à la demande. C'est ce qui
permet d'avoir beaucoup de savoir-faire sans saturer le contexte.

## Quand écrire un skill

- Tu as expliqué la même procédure à Claude trois fois.
- La tâche suit des étapes précises (publier un article, préparer une release, écrire un message de commit).
- Elle demande un script ou un modèle de document que Claude ne peut pas deviner.

Si c'est une règle courte valable tout le temps, c'est du CLAUDE.md, pas un skill.

## Où le ranger

| Emplacement | Portée |
|---|---|
| `~/.claude/skills/<nom>/SKILL.md` | Pour toi, dans tous tes projets |
| `<projet>/.claude/skills/<nom>/SKILL.md` | Pour ce projet, partagé via git |

## Anatomie

```
mon-skill/
  SKILL.md          obligatoire : en-tête + instructions
  references/       optionnel : docs détaillées lues seulement si besoin
  scripts/          optionnel : scripts que Claude exécute
  modeles/          optionnel : fichiers de départ à copier
```

```markdown
---
name: message-de-commit
description: Rédige un message de commit clair à partir des changements en cours. Utiliser quand
  l'utilisateur demande de commiter, de préparer un commit ou d'écrire un message de commit.
---

# Message de commit

1. Lire `git diff --staged` ...
```

Exemple complet : [modeles/skills/message-de-commit](../modeles/skills/message-de-commit/SKILL.md).
Squelette vide : [modeles/skills/_squelette](../modeles/skills/_squelette/SKILL.md).

## Les règles qui font un bon skill

### 1. La description est le déclencheur

Claude ne lit que `name` et `description` de tous les skills pour décider lequel charger. Une
description vague, et le skill ne se déclenche jamais.

- Dis **ce qu'il fait** et **quand l'utiliser**.
- Mets les mots que tu emploies vraiment : « commit », « release », « facture », « déploie ».
- Mauvais : `description: Aide pour git.`
- Bon : `description: Rédige un message de commit... Utiliser quand l'utilisateur demande de commiter...`

### 2. Un skill, un métier

« message-de-commit » et « préparer-une-release » sont deux skills. Un skill fourre-tout se
déclenche n'importe quand et dit tout à moitié.

### 3. Court, et le détail à côté

Garde `SKILL.md` sous 500 lignes. Le reste va dans `references/` avec une phrase qui dit quand le
lire : « pour les cas de fusion, lire `references/fusions.md` ». Claude ne charge ces fichiers que
s'il en a besoin.

### 4. Des étapes, pas de la prose

Numérote les étapes. Écris à l'impératif. Donne un exemple de résultat attendu. Dis quoi faire
quand ça échoue.

### 5. Un script vaut mieux qu'une explication

Si une étape est mécanique (convertir, valider, calculer), mets un script dans `scripts/` et dis à
Claude de l'exécuter. C'est plus fiable et moins coûteux que de lui faire réécrire le code à chaque fois.

### 6. Aucun secret dans un skill

Un skill se partage, se commite, se copie. Il dit **où** trouver le secret (« la clé est dans la
variable `STRIPE_KEY` »), jamais sa valeur.

### 7. Limiter les outils si utile

Le champ optionnel `allowed-tools` restreint ce que Claude peut faire pendant le skill. Pratique
pour un skill de lecture seule.

## Tester un skill

1. Ouvre une nouvelle conversation (`/clear`).
2. Demande la tâche **avec tes mots habituels**, sans nommer le skill.
3. Vérifie qu'il se déclenche. Sinon, enrichis la description avec les mots que tu viens d'employer.
4. Vérifie le résultat sur deux ou trois cas différents, dont un cas qui doit échouer proprement.

## Se faire aider

Demande simplement à Claude : « aide-moi à créer un skill qui fait X ». Il existe aussi un skill
officiel `skill-creator` qui guide la création pas à pas.

## Aller plus loin

- Sous-agents (`~/.claude/agents/`) : un assistant spécialisé avec son propre contexte, par exemple
  un relecteur. Modèle : [modeles/agents/relecteur.md](../modeles/agents/relecteur.md).
- Plugins : un paquet de skills, agents et hooks qu'on installe d'un coup. Utile quand tu veux
  partager tout un ensemble.
