# 8. Leçons apprises à la dure

Ce que des mois d'usage quotidien ont appris, pour que tu n'aies pas à le payer toi-même.
Chaque leçon vient d'un vrai incident.

## Secrets

**Un vieux commit suffit.** Un mot de passe commité un jour « juste pour tester », puis supprimé au
commit suivant, est resté lisible dans l'historique d'un dépôt. Des mois plus tard, il a servi à
entrer sur des machines. Ce mot de passe était réutilisé ailleurs.
- gitleaks dès le premier commit, et un scan de tout l'historique avant de rendre un dépôt public.
- Un mot de passe différent par service. Un gestionnaire de mots de passe rend ça facile.

**Les notes de travail de Claude finissent dans git.** Plans, comptes rendus de session, fichiers
`todo.md` : Claude les écrit volontiers à la racine du projet, avec des adresses de serveurs, des
noms de clients, parfois des accès. Range-les hors du dépôt (par exemple `~/notes/<projet>/`) et
dis-le dans ton CLAUDE.md global. Le modèle fourni le fait.

**Un récit d'incident n'a rien à faire dans un dépôt.** Commit, pull request, commentaire de code :
on y écrit la règle (« les clés expirent après 90 jours »), pas l'histoire (« le serveur X a été
compromis par... »). Le dépôt sera peut-être public un jour.

## Faire confiance, vérifier

**« C'est fait » ne veut pas dire « ça marche ».** Claude, ou un sous-agent, rapporte un succès avec
la même assurance qu'un échec. Relis toi-même ce qu'un agent a produit avant de le présenter ou
de le déployer. Demande la sortie réelle des commandes, pas un résumé.

**Un test qui recalcule comme le code ne teste rien.** Si la valeur attendue est calculée de la
même façon que dans le code, le test passe par construction, même quand le calcul est faux. La
valeur attendue vient d'ailleurs : un exemple calculé à la main, la spécification, un littéral.

**Les fumées vertes mentent.** Tous les tests passaient, la page était illisible sur téléphone.
Si ton projet a une interface, teste-la à la taille d'un téléphone (390 px de large) et d'une
tablette, pas seulement sur ton grand écran.

**Les options automatiques ne font pas toujours ce que leur nom dit.** Une option « fusion
automatique quand les contrôles sont verts » a fusionné immédiatement, contrôles en cours. Avant
de confier une action irréversible à un automatisme, vérifie son comportement réel sur un cas sans
enjeu.

## Ce qui coûte cher à rattraper

**Les textes en dur.** Tu crois que ton appli restera en français. Le jour où il faut une deuxième
langue, ce sont des centaines de chaînes à reprendre une par une. Dès la première ligne, passe les
textes affichés par une fonction de traduction, même avec une seule langue.

**Les formulaires de connexion « maison ».** Un login construit en JavaScript sans vrai `<form>`
casse les gestionnaires de mots de passe, et pousse les utilisateurs vers des mots de passe faibles.
Utilise un `<form method="post">` standard, des champs nommés, `autocomplete="username"` et
`autocomplete="current-password"`, et place le formulaire dans un `<main>` plutôt que directement
sous `<body>`.

**Les décisions non écrites.** Une décision prise dans une conversation disparaît au `/clear`.
Trois semaines plus tard, Claude propose l'inverse et tu ne sais plus pourquoi tu avais tranché.
Écris les décisions qui comptent dans un fichier (`docs/decisions.md` suffit), avec le pourquoi.

## Travailler avec Claude

**Un défaut qui revient devient un contrôle automatique.** Si tu corriges trois fois la même
erreur, une consigne écrite ne suffit plus : transforme-la en règle de lint, en hook ou en
vérification CI. Les consignes écrites restent pour ce qui demande du jugement.

**Une relecture, une correction, et on s'arrête.** Faire relire un travail, corriger, puis faire
relire encore et encore mène à des boucles sur des détails de forme. Un cycle, puis tu tranches
les points restants toi-même.

**Un deuxième avis vaut mieux qu'un seul.** Pour une décision importante, demande l'avis de deux
modèles différents. Leurs désaccords sont exactement les points où ton jugement est nécessaire.

**Vider le contexte au bon moment.** Pas au milieu d'une tâche (tu perds le fil), mais entre deux
étapes, après avoir écrit ce qui a été décidé.

**Ne jamais écrire directement dans la base d'une application.** Même si Claude sait le faire en
deux lignes de SQL. Passe par l'API ou l'interface : la base a des règles que tu ne vois pas.
