# FitLife

[![Tests](https://github.com/MedAmineGobji/FitLife/actions/workflows/tests.yml/badge.svg)](https://github.com/MedAmineGobji/FitLife/actions/workflows/tests.yml)

Application mobile de fitness faite avec **Flutter** et **Firebase** : exercices animés, séances guidées, suivi des progrès et coach IA, en français, anglais et arabe.

*FitLife is a fitness app built with Flutter and Firebase: animated exercises, guided workouts, progress tracking and an AI coach, in French, English and Arabic.*

<p>
  <img src="docs/screenshots/fr_sombre_02_login.png" width="19%" alt="Écran de connexion">
  <img src="docs/screenshots/fr_sombre_14_home_user.png" width="19%" alt="Accueil">
  <img src="docs/screenshots/fr_sombre_08_details.png" width="19%" alt="Fiche d'un exercice">
  <img src="docs/screenshots/fr_sombre_22_work.png" width="19%" alt="Séance en cours">
  <img src="docs/screenshots/ar_clair_05_home.png" width="19%" alt="Accueil en arabe, thème clair">
</p>

## Fonctionnalités

- **11 exercices animés**, dessinés par le code : bon geste, erreur à éviter et consignes
- **Séance guidée** : séries, repos, pause et voix
- **Coach IA** (Gemini) : il propose une séance avec les exercices de l'application
- **Suivi** : historique, graphiques, objectifs et nutrition avec l'API Open Food Facts
- **Notifications** push et locales, qui ouvrent le bon écran
- **Comptes** par email ou Google, et un mode démo sans compte
- **Trois langues**, dont l'arabe de droite à gauche, et thème clair ou sombre

Technologies : Flutter, Provider, Firebase (Auth, Firestore, Messaging, App Check, AI Logic), Dio, Google Mobile Ads. Toutes les captures sont dans [docs/screenshots](docs/screenshots).

> Les durées et calories affichées sont indicatives et ne constituent pas un conseil médical.

## Lancer le projet

Prérequis : **Flutter 3.47 ou plus récent** (développé avec la version stable 3.50.4). Vérifiez avec `flutter --version`, puis `flutter upgrade` si besoin.

```bash
flutter pub get
flutter run
```

Créez un compte, ou touchez **Explorer en mode démo** pour essayer sans compte. En mode démo, les données restent sur l'appareil.

Pour la connexion Google, chaque développeur lance une fois `activer_connexion_google.cmd` sur son PC, après un premier `flutter run` et un `firebase login`.

## Vérifier

```bash
flutter analyze
flutter test
```

À contrôler à la main sur un téléphone ou un émulateur :

1. Paramètres : changer le thème et la langue, fermer l'application, la rouvrir. Les choix sont conservés.
2. Passer en arabe : menu, flèches et textes s'inversent.
3. Ouvrir Entraînements > Cardio, aller sur Accueil, revenir : l'onglet a gardé sa place.
4. Bouton retour Android : écran précédent, puis Accueil, puis fermeture.
5. Créer un compte, fermer l'application, la rouvrir : la session est conservée.
6. Profil > Modifier le profil : la taille et le poids apparaissent dans Firestore, collection `users`.
7. Faire une séance : elle apparaît dans Progression et sur l'accueil, et dans la collection `workouts` si vous avez un compte.
8. Créer un objectif de séances, puis faire une séance : l'avancement change tout seul.
9. Ajouter un aliment dans Nutrition, changer de jour, revenir.
10. Nutrition > Ajouter un aliment > Rechercher un aliment : chercher « yaourt », choisir un produit, les calories se remplissent. Recommencer en mode avion avec « riz ».
11. Finir une séance : le téléphone demande l'autorisation, affiche « Séance enregistrée », et toucher la notification ouvre le résumé.
12. Envoyer un push depuis la console (voir « Notifications ») : application ouverte, en arrière-plan, puis fermée.
13. Entraînements : une bannière « Test Ad » s'affiche en bas de la page. Finir trois séances : une annonce de test plein écran s'ouvre en quittant le troisième résumé.
14. Se tromper de mot de passe, puis couper le réseau : un message clair s'affiche.

## Organisation

```text
assets/seed/        exercices et aliments courants (JSON)
firebase/           tests des règles et envoi des exercices (Node)
firestore.rules     règles de sécurité
lib/core/           thème, routes, traductions, validateurs, widgets communs
lib/data/           modèles, repositories et services (API, stockage)
lib/features/       un dossier par fonctionnalité (screens, providers, widgets)
lib/l10n/           fichiers ARB fr, en, ar et code généré
test/               tests unitaires et de navigation
```

- **Ajouter un texte** : l'écrire dans les trois fichiers `lib/l10n/app_*.arb`, puis lancer `flutter gen-l10n`. Un test vérifie que les trois langues ont les mêmes clés.
- **Changer une couleur** : uniquement dans `lib/core/theme/app_colors.dart`.
- **Import Material** : `package:material_ui/material_ui.dart`. Depuis Flutter 3.47, `package:flutter/material.dart` est déprécié.

## Packages

| Package | Rôle |
|---|---|
| `material_ui` | Composants Material, désormais séparés de Flutter |
| `provider` | Gestion d'état (ChangeNotifier) |
| `shared_preferences` | Conservation du thème et de la langue |
| `flutter_localizations`, `intl` | Traductions, sens de lecture, formats de nombres |
| `firebase_core`, `cloud_firestore` | Connexion à Firebase et base de données |
| `firebase_auth`, `google_sign_in` | Comptes par email et connexion Google |
| `dio` | Requêtes vers l'API Open Food Facts |
| `firebase_messaging` | Réception des notifications push |
| `flutter_local_notifications` | Notifications créées par l'application, et push reçus au premier plan |
| `google_mobile_ads` | Publicités de test |
| `flutter_tts` | Guide vocal, avec la voix du téléphone |
| `firebase_ai`, `firebase_app_check` | Coach IA (Gemini) et protection de ses appels |
| `fake_cloud_firestore` (tests) | Firestore simulé pour tester les repositories |
| `clock`, `fake_async` (tests) | Heure remplaçable, pour tester le chronomètre |
| `cupertino_icons` | Icônes iOS |

## Données

Les écrans passent par des repositories, qui existent en deux versions interchangeables :

- **locale** (`SharedPreferences`), pour le mode démo ;
- **Firestore**, pour les utilisateurs connectés.

Paramètres > Données indique si Firebase est configuré. Sans configuration, l'application reste en local et fonctionne normalement.

Trois champs complètent le schéma : `goals.startValue` (nécessaire pour calculer l'avancement d'une perte de poids), `notifications.targetId` (élément à ouvrir) et `exercises.holdSeconds` (durée des postures).

### Déroulé d'une séance

5 secondes de préparation, puis pour chaque série : répétitions validées à la main ou posture chronométrée, et 30 secondes de repos. Ces durées sont dans `workout_session.dart`.

Les calories sont une estimation : MET × 3,5 × poids ÷ 200 par minute, avec un MET moyen par catégorie (`calorie_estimate.dart`) et 70 kg si le poids n'est pas renseigné.

### Démonstrations animées

La fiche de chaque exercice montre un personnage animé : bon geste ou erreur courante, étapes qui s'éclairent au bon moment, respiration, version plus facile et plus difficile.

| Fichier (`lib/features/workouts/demo/`) | Rôle |
|---|---|
| `pose.dart` | Une pose, le calcul des coudes et genoux, le passage d'une pose à l'autre |
| `exercise_demos.dart` | Les poses des 11 exercices, bon geste et erreur |
| `figure_painter.dart` | Le dessin de l'athlète (`CustomPainter`), de profil et de face |
| `athlete_shapes.dart` | Tête, baskets et membres, communs avec l'écran de connexion |
| `demo_figure.dart` | Le personnage pendant la séance, et la vignette des listes |
| `exercise_guides.dart` | Les conseils traduits |
| `exercise_demo_view.dart` | L'affichage et les boutons |

Pendant la séance, le personnage accompagne chaque série : il répète le geste, ou respire doucement dans la posture pour un exercice chronométré. Il attend au repos et en pause.

Tout est dessiné par l'application : ni vidéo, ni connexion, ni droit d'auteur. La démonstration s'arrête après cinq répétitions, et ne démarre pas seule si le téléphone réduit les animations.

**Ajouter un exercice** : ses données dans `assets/seed/exercises.json`, ses poses dans `exercise_demos.dart`, ses textes dans les trois fichiers ARB et une ligne dans `exercise_guides.dart`. Un test signale ce qui manque.

### Guide vocal

Pendant une séance, le téléphone annonce l'exercice, lit les étapes à la première série, compte « 3, 2, 1 » et annonce le repos. Le bouton haut-parleur le coupe, et ce choix est conservé.

- `voice/workout_coach.dart` choisit la phrase, `data/services/voice_service.dart` la fait lire.
- La voix est celle du téléphone, dans la langue de l'application. Si elle manque, la séance continue sans voix et un message l'explique.
- La compilation Android affiche un avertissement sur `flutter_tts` (Kotlin) : il est sans effet avec les réglages actuels de `gradle.properties`.

### Coach IA

L'utilisateur pose une question en français, anglais ou arabe. Le coach répond et peut proposer des exercices de FitLife, à lancer directement en séance.

| Fichier | Rôle |
|---|---|
| `lib/core/config/ai_config.dart` | Modèle Gemini, délai, protection |
| `lib/data/services/gemini_coach_service.dart` | Appel à Gemini par Firebase AI Logic, contrôle de la réponse |
| `lib/features/coach/coach_prompt.dart` | Consignes : style, limites de sécurité, exercices permis |
| `lib/features/coach/` | Conversation et écrans |

- **Clé Gemini** : gardée par Firebase, absente de l'application et du dépôt.
- **Données envoyées à Google** : les messages, les séances des 14 derniers jours et l'avancement des objectifs en pourcentage. FitLife n'ajoute ni nom, ni email, ni taille, ni poids. L'utilisateur accepte avant le premier message.
- **Réponse contrôlée** : le modèle répond en JSON ; un exercice hors du catalogue est ignoré.
- **Conversation** : gardée en mémoire seulement, effacée au changement de compte.

#### Activer le coach

1. Console Firebase > AI Services > AI Logic > Commencer, puis choisir **Gemini Developer API** (déjà fait pour `fitlife-ba44d`). Si la page reste bloquée, la recharger et recommencer. L'activation prend quelques minutes.
2. Sur chaque PC, lancer `activer_coach_ia.cmd` : il crée `app_check.json`, un jeton de développement qui ne doit pas être partagé, et le copie.
3. Console > Security > App Check > Apps > FitLife Android > menu > **Manage debug tokens** : coller ce jeton.
4. Lancer `flutter run --release --dart-define-from-file=app_check.json`.

Une version publiée sur le Play Store se construit sans ce fichier et utilise Play Integrity.

### Objectifs et nutrition

- Les objectifs de séances et de minutes se calculent depuis les séances faites après leur création. Le poids se met à jour à la main.
- Si la taille est renseignée dans le profil, un objectif de perte de poids sous un IMC de 18,5 est refusé.
- Le repère de 2 000 kcal de l'écran Nutrition est une moyenne indicative, pas un objectif personnel.

### Recherche d'aliments (API REST)

L'écran « Rechercher un aliment » interroge [Open Food Facts](https://openfoodfacts.github.io/openfoodfacts-server/api/), une base collaborative, gratuite et sans clé.

| Fichier | Rôle |
|---|---|
| `lib/data/services/food_api.dart` | Requête Dio, délais (8 s puis 12 s), erreurs HTTP |
| `lib/data/models/food.dart` | Lecture du JSON, produits sans calories écartés |
| `lib/data/repositories/food_repository.dart` | Mémoire des recherches, repli sur `assets/seed/foods.json` |
| `lib/features/nutrition/screens/food_search_screen.dart` | `FutureBuilder` et `ListView.builder` |

- **Limite** : 10 recherches par minute. La recherche part donc à la validation, pas à chaque lettre.
- **Licence** : ODbL, la source est citée sous le champ de recherche.
- **Contact** : le service demande une adresse email dans l'en-tête `User-Agent`. Ajoutez la vôtre dans `food_api.dart`.
- **Panne ou hors ligne** : l'application propose 23 aliments courants, aux valeurs moyennes indicatives.

### Notifications

| Événement | Ce qui se passe | Écran ouvert |
|---|---|---|
| Séance enregistrée | Ajout dans `notifications` et notification du téléphone | Résumé de la séance |
| Objectif atteint | Pareil | Objectifs |
| Push envoyé par Firebase | Notification du téléphone | Selon `targetRoute` |

| Fichier | Rôle |
|---|---|
| `lib/data/services/push_service.dart` | Firebase Messaging, notifications locales, messages reçus en arrière-plan |
| `lib/features/notifications/providers/notification_provider.dart` | Liste, autorisation, identifiant de l'appareil |
| `lib/features/notifications/widgets/notification_events.dart` | Transforme une séance ou un objectif en notification |
| `lib/features/notifications/notification_target.dart` | Vérifie les données d'un push avant d'ouvrir un écran |

- **Autorisation** : demandée après la première séance enregistrée, ou dans Paramètres.
- **Identifiant de l'appareil** : Firebase a remplacé les anciens « tokens FCM » par un identifiant d'installation (FID). Il est enregistré dans `device_tokens`, champ `token`, puis supprimé à la déconnexion.
- **Limite** : la confirmation de séance est une notification locale, créée par l'application. Un vrai push automatique demande un serveur, par exemple une Cloud Function, donc l'offre Firebase Blaze. Aucune clé serveur ne doit aller dans l'application.
- **Push et liste** : un push envoyé depuis la console s'affiche sur le téléphone, mais n'est pas ajouté à l'écran Notifications.

#### Envoyer un push de test

1. Se connecter avec un compte dans l'application, puis activer Paramètres > Notifications.
2. Console Firebase > Firestore > `device_tokens` : copier la valeur du champ `token`.
3. Console > Messaging > nouvelle campagne > notification. Saisir un titre et un texte, puis « Envoyer un message de test » et coller l'identifiant.
4. Pour choisir l'écran ouvert, ajouter une donnée personnalisée : clé `targetRoute`, valeur `/goals`, `/progress`, `/nutrition`, `/workouts` ou `/home`. Pour une séance : `targetRoute` = `/workout-summary` et `workoutId` = son identifiant. Toute autre valeur ouvre l'écran Notifications.

Sur iOS, les push demandent un compte Apple Developer, une clé APNs dans la console Firebase et la capacité « Push Notifications » dans Xcode.

### Publicités

Toutes les annonces utilisent les [identifiants de test de Google](https://developers.google.com/admob/flutter/test-ads). Un test échoue si un autre identifiant est ajouté.

| Format | Où et quand |
|---|---|
| Bannière | Bas de la page Entraînements, avec la mention « Publicité » |
| Interstitielle | En quittant le résumé d'une séance, au plus une fois toutes les trois séances |

| Fichier | Rôle |
|---|---|
| `lib/core/config/ad_config.dart` | Identifiants de test et fréquence |
| `lib/data/services/admob_service.dart` | Chargement et affichage |
| `lib/features/ads/` | Bannière, et règle d'affichage après une séance |

- **Sans annonce** (hors ligne, échec) : la bannière n'occupe aucune place et l'interstitielle est reportée. L'application n'attend jamais une publicité.
- **Vie privée** : les annonces demandées sont non personnalisées, et aucune donnée de sport ou de santé n'est transmise.
- **Version release** : `android/app/proguard-rules.pro` garde deux classes dont les publicités ont besoin. Sans ce fichier, l'application se ferme dès l'ouverture.
- **Avant une vraie publication** : il faudrait un compte AdMob, de vrais identifiants et un message de consentement (UMP) pour les pays qui l'exigent.

### Icône et images

L'icône et le logo (une haltère) ont été dessinés pour ce projet : aucun droit à demander. Les démonstrations des exercices sont aussi dessinées par l'application (voir ci-dessous). Les autres illustrations sont des icônes Material.

## Relier Firebase

Ne partagez jamais de clé de compte de service et ne la mettez pas dans le dépôt.

1. Créer un projet sur la console Firebase, puis une base Cloud Firestore en **mode production**. Choisir la région avec soin : elle n'est plus modifiable ensuite.
2. Installer les outils, avec Node.js :

   ```bash
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   ```

3. À la racine du projet :

   ```bash
   flutterfire configure --platforms=android,ios
   ```

   La commande remplace `lib/firebase_options.dart`, un fichier provisoire. L'identifiant Android et le bundle iOS sont `com.fitlife.fitlife`.
4. Publier les règles et les index :

   ```bash
   firebase deploy --only firestore --project <id-du-projet>
   ```

5. Relancer l'application : Paramètres doit afficher « Firebase configuré ».

### Envoyer les exercices (facultatif)

Sans cet envoi, l'application utilise les exercices embarqués. Dans la console : Paramètres du projet > Comptes de service > Générer une clé, à enregistrer **hors du projet**. Puis, sous PowerShell :

```powershell
cd firebase
npm install
$env:GOOGLE_APPLICATION_CREDENTIALS = "C:\chemin\hors\du\projet\cle.json"
npm run seed -- <id-du-projet>
```

### Tester les règles

L'émulateur tourne sur votre ordinateur, sans projet Firebase. Il faut Node.js et Java 21 ou plus récent.

```bash
cd firebase
npm install
npm test
```

### Connexion Google

Les méthodes « Email/mot de passe » et « Google » sont activées dans la console. Google n'accepte que les PC dont l'empreinte SHA-1 est enregistrée : c'est le rôle de `activer_connexion_google.cmd`. Sur un PC non enregistré, la fenêtre Google se ferme souvent sans message.

Sur iOS, il faudra ajouter l'identifiant client et le schéma d'URL Google dans `ios/Runner/Info.plist`, depuis un Mac.
