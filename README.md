# FitLife

Train · Track · Achieve. Application Flutter (Android/iOS) de fitness et de suivi du bien-être.

> Les durées et calories affichées sont indicatives et ne constituent pas un conseil médical.

## Lancer le projet

Prérequis : **Flutter 3.47 ou plus récent** (développé avec la version stable 3.50.4). Vérifiez avec `flutter --version`, puis `flutter upgrade` si besoin.

```bash
flutter pub get
flutter run
```

À l'écran de connexion, touchez **Explorer en mode démo** : les comptes seront activés avec Firebase.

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

## Organisation

```text
assets/seed/        exercices de démonstration (JSON)
firebase/           tests des règles et envoi des exercices (Node)
firestore.rules     règles de sécurité
lib/core/           thème, routes, traductions, validateurs, widgets communs
lib/data/           modèles et repositories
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
| `fake_cloud_firestore` (tests) | Firestore simulé pour tester les repositories |
| `cupertino_icons` | Icônes iOS |

## Données

Les écrans passent par des repositories, qui existent en deux versions interchangeables :

- **locale** (`SharedPreferences`), pour le mode démo ;
- **Firestore**, pour les utilisateurs connectés, à partir de l'étape 5.

Paramètres > Données indique si Firebase est configuré. Sans configuration, l'application reste en local et fonctionne normalement.

Trois champs complètent le schéma : `goals.startValue` (nécessaire pour calculer l'avancement d'une perte de poids), `notifications.targetId` (élément à ouvrir) et `exercises.holdSeconds` (durée des postures).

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

### Pour les étapes suivantes

- Étape 5 : activer Authentication (email/mot de passe et Google). Pour Google sur Android, ajouter l'empreinte SHA-1 de chaque membre (`cd android`, puis `gradlew signingReport`, après un premier `flutter run`).
- Étape 10 : le déploiement d'une Cloud Function demande l'offre Firebase Blaze.
