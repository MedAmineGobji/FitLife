import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @coachTitle.
  ///
  /// In fr, this message translates to:
  /// **'Coach IA'**
  String get coachTitle;

  /// No description provided for @coachCardHint.
  ///
  /// In fr, this message translates to:
  /// **'Une question, une séance sur mesure'**
  String get coachCardHint;

  /// No description provided for @coachNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle conversation'**
  String get coachNew;

  /// No description provided for @coachWelcome.
  ///
  /// In fr, this message translates to:
  /// **'Votre coach répond à vos questions et vous propose des séances.'**
  String get coachWelcome;

  /// No description provided for @coachPrivacySent.
  ///
  /// In fr, this message translates to:
  /// **'Envoyés à Google (Gemini) : vos messages, vos séances des 14 derniers jours et l\'avancement de vos objectifs.'**
  String get coachPrivacySent;

  /// No description provided for @coachPrivacyKept.
  ///
  /// In fr, this message translates to:
  /// **'Jamais ajoutés par FitLife : votre nom, votre email, votre taille et votre poids.'**
  String get coachPrivacyKept;

  /// No description provided for @coachPrivacyAdvice.
  ///
  /// In fr, this message translates to:
  /// **'N\'écrivez rien de personnel ou de confidentiel : Google peut utiliser les messages pour améliorer ses services.'**
  String get coachPrivacyAdvice;

  /// No description provided for @coachNotDoctor.
  ///
  /// In fr, this message translates to:
  /// **'Le coach peut se tromper et ne remplace pas un professionnel de santé.'**
  String get coachNotDoctor;

  /// No description provided for @coachAccept.
  ///
  /// In fr, this message translates to:
  /// **'Accepter et commencer'**
  String get coachAccept;

  /// No description provided for @coachEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Que voulez-vous savoir ?'**
  String get coachEmptyTitle;

  /// No description provided for @coachAskShort.
  ///
  /// In fr, this message translates to:
  /// **'Propose-moi une séance de 10 minutes'**
  String get coachAskShort;

  /// No description provided for @coachAskWeek.
  ///
  /// In fr, this message translates to:
  /// **'Que faire après mes dernières séances ?'**
  String get coachAskWeek;

  /// No description provided for @coachAskSquat.
  ///
  /// In fr, this message translates to:
  /// **'Comment bien faire un squat ?'**
  String get coachAskSquat;

  /// No description provided for @coachAskFood.
  ///
  /// In fr, this message translates to:
  /// **'Que manger avant de s\'entraîner ?'**
  String get coachAskFood;

  /// No description provided for @coachHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez votre question'**
  String get coachHint;

  /// No description provided for @coachSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get coachSend;

  /// No description provided for @coachThinking.
  ///
  /// In fr, this message translates to:
  /// **'Le coach réfléchit…'**
  String get coachThinking;

  /// No description provided for @coachDisclaimer.
  ///
  /// In fr, this message translates to:
  /// **'L\'IA peut se tromper. Ceci n\'est pas un avis médical.'**
  String get coachDisclaimer;

  /// No description provided for @coachErrorOffline.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion Internet.'**
  String get coachErrorOffline;

  /// No description provided for @coachErrorTimeout.
  ///
  /// In fr, this message translates to:
  /// **'Le coach met trop de temps à répondre.'**
  String get coachErrorTimeout;

  /// No description provided for @coachErrorBusy.
  ///
  /// In fr, this message translates to:
  /// **'Le coach est très demandé. Réessayez dans une minute.'**
  String get coachErrorBusy;

  /// No description provided for @coachErrorNotConfigured.
  ///
  /// In fr, this message translates to:
  /// **'Le coach n\'est pas encore activé sur cet appareil.'**
  String get coachErrorNotConfigured;

  /// No description provided for @coachErrorRefused.
  ///
  /// In fr, this message translates to:
  /// **'Le coach ne peut pas répondre à ce message. Reformulez-le.'**
  String get coachErrorRefused;

  /// No description provided for @coachErrorUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Le coach est indisponible pour le moment.'**
  String get coachErrorUnavailable;

  /// No description provided for @appTagline.
  ///
  /// In fr, this message translates to:
  /// **'Train · Track · Achieve'**
  String get appTagline;

  /// No description provided for @actionRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get actionRetry;

  /// No description provided for @actionSeeAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout voir'**
  String get actionSeeAll;

  /// No description provided for @actionStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get actionStart;

  /// No description provided for @actionBackHome.
  ///
  /// In fr, this message translates to:
  /// **'Retour à l\'accueil'**
  String get actionBackHome;

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navWorkouts.
  ///
  /// In fr, this message translates to:
  /// **'Entraînements'**
  String get navWorkouts;

  /// No description provided for @navProgress.
  ///
  /// In fr, this message translates to:
  /// **'Progression'**
  String get navProgress;

  /// No description provided for @navGoals.
  ///
  /// In fr, this message translates to:
  /// **'Objectifs'**
  String get navGoals;

  /// No description provided for @navNutrition.
  ///
  /// In fr, this message translates to:
  /// **'Nutrition'**
  String get navNutrition;

  /// No description provided for @navNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @navSettings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get navSettings;

  /// No description provided for @menuOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le menu'**
  String get menuOpen;

  /// No description provided for @loading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get loading;

  /// No description provided for @errorTitle.
  ///
  /// In fr, this message translates to:
  /// **'Un problème est survenu'**
  String get errorTitle;

  /// No description provided for @errorLoadExercises.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les exercices. Réessayez.'**
  String get errorLoadExercises;

  /// No description provided for @errorPageNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cette page est introuvable.'**
  String get errorPageNotFound;

  /// No description provided for @errorExerciseNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cet exercice est introuvable.'**
  String get errorExerciseNotFound;

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Chaque effort compte'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour reprendre l\'entraînement'**
  String get loginSubtitle;

  /// No description provided for @loginButton.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get loginButton;

  /// No description provided for @loginGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get loginGoogle;

  /// No description provided for @loginOr.
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get loginOr;

  /// No description provided for @loginForgot.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get loginForgot;

  /// No description provided for @loginNoAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ?'**
  String get loginNoAccount;

  /// No description provided for @loginCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get loginCreate;

  /// No description provided for @registerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Rejoignez la communauté FitLife'**
  String get registerSubtitle;

  /// No description provided for @registerButton.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire'**
  String get registerButton;

  /// No description provided for @registerHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ?'**
  String get registerHaveAccount;

  /// No description provided for @forgotTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre email pour recevoir un lien de réinitialisation.'**
  String get forgotSubtitle;

  /// No description provided for @forgotButton.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien'**
  String get forgotButton;

  /// No description provided for @fieldName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get fieldName;

  /// No description provided for @fieldEmail.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get fieldEmail;

  /// No description provided for @fieldPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get fieldPassword;

  /// No description provided for @fieldConfirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get fieldConfirmPassword;

  /// No description provided for @passwordShow.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get passwordHide;

  /// No description provided for @validationNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le nom est requis.'**
  String get validationNameRequired;

  /// No description provided for @validationEmailRequired.
  ///
  /// In fr, this message translates to:
  /// **'L\'email est requis.'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email invalide.'**
  String get validationEmailInvalid;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe est requis.'**
  String get validationPasswordRequired;

  /// No description provided for @validationPasswordWeak.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères minimum, avec une lettre et un chiffre.'**
  String get validationPasswordWeak;

  /// No description provided for @validationPasswordMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas.'**
  String get validationPasswordMismatch;

  /// No description provided for @demoEnter.
  ///
  /// In fr, this message translates to:
  /// **'Explorer en mode démo'**
  String get demoEnter;

  /// No description provided for @demoLeave.
  ///
  /// In fr, this message translates to:
  /// **'Quitter le mode démo'**
  String get demoLeave;

  /// No description provided for @demoUser.
  ///
  /// In fr, this message translates to:
  /// **'Invité'**
  String get demoUser;

  /// No description provided for @demoBadge.
  ///
  /// In fr, this message translates to:
  /// **'Mode démo'**
  String get demoBadge;

  /// No description provided for @homeGreeting.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour'**
  String get homeGreeting;

  /// No description provided for @homeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Prêt à progresser aujourd\'hui ?'**
  String get homeSubtitle;

  /// No description provided for @homeWeek.
  ///
  /// In fr, this message translates to:
  /// **'Votre semaine'**
  String get homeWeek;

  /// No description provided for @homeNoSessions.
  ///
  /// In fr, this message translates to:
  /// **'Aucune séance enregistrée cette semaine'**
  String get homeNoSessions;

  /// No description provided for @homeSuggestion.
  ///
  /// In fr, this message translates to:
  /// **'Suggestion du jour'**
  String get homeSuggestion;

  /// No description provided for @homeQuickAccess.
  ///
  /// In fr, this message translates to:
  /// **'Accès rapide'**
  String get homeQuickAccess;

  /// No description provided for @homeViewExercise.
  ///
  /// In fr, this message translates to:
  /// **'Voir l\'exercice'**
  String get homeViewExercise;

  /// No description provided for @statWorkouts.
  ///
  /// In fr, this message translates to:
  /// **'Séances'**
  String get statWorkouts;

  /// No description provided for @statCalories.
  ///
  /// In fr, this message translates to:
  /// **'Calories (est.)'**
  String get statCalories;

  /// No description provided for @categoriesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Catégories'**
  String get categoriesTitle;

  /// No description provided for @categoryStrength.
  ///
  /// In fr, this message translates to:
  /// **'Musculation'**
  String get categoryStrength;

  /// No description provided for @categoryCardio.
  ///
  /// In fr, this message translates to:
  /// **'Cardio'**
  String get categoryCardio;

  /// No description provided for @categoryYoga.
  ///
  /// In fr, this message translates to:
  /// **'Yoga'**
  String get categoryYoga;

  /// No description provided for @categoryStretching.
  ///
  /// In fr, this message translates to:
  /// **'Étirements'**
  String get categoryStretching;

  /// No description provided for @categoryAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get categoryAll;

  /// No description provided for @popularTitle.
  ///
  /// In fr, this message translates to:
  /// **'Exercices populaires'**
  String get popularTitle;

  /// No description provided for @exercisesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Exercices'**
  String get exercisesTitle;

  /// No description provided for @exercisesSearch.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un exercice'**
  String get exercisesSearch;

  /// No description provided for @exercisesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun exercice trouvé'**
  String get exercisesEmpty;

  /// No description provided for @exercisesEmptyHint.
  ///
  /// In fr, this message translates to:
  /// **'Essayez un autre mot ou une autre catégorie.'**
  String get exercisesEmptyHint;

  /// No description provided for @exercisesClear.
  ///
  /// In fr, this message translates to:
  /// **'Effacer les filtres'**
  String get exercisesClear;

  /// No description provided for @detailsMuscles.
  ///
  /// In fr, this message translates to:
  /// **'Muscles sollicités'**
  String get detailsMuscles;

  /// No description provided for @demoCorrect.
  ///
  /// In fr, this message translates to:
  /// **'Bon geste'**
  String get demoCorrect;

  /// No description provided for @demoMistake.
  ///
  /// In fr, this message translates to:
  /// **'Erreur'**
  String get demoMistake;

  /// No description provided for @demoPlay.
  ///
  /// In fr, this message translates to:
  /// **'Lancer la démonstration'**
  String get demoPlay;

  /// No description provided for @demoPause.
  ///
  /// In fr, this message translates to:
  /// **'Mettre en pause'**
  String get demoPause;

  /// No description provided for @demoLabel.
  ///
  /// In fr, this message translates to:
  /// **'Démonstration animée de l\'exercice'**
  String get demoLabel;

  /// No description provided for @guideMistake.
  ///
  /// In fr, this message translates to:
  /// **'À éviter'**
  String get guideMistake;

  /// No description provided for @guideBreath.
  ///
  /// In fr, this message translates to:
  /// **'Respiration'**
  String get guideBreath;

  /// No description provided for @guideAdapt.
  ///
  /// In fr, this message translates to:
  /// **'À votre niveau'**
  String get guideAdapt;

  /// No description provided for @guideEasier.
  ///
  /// In fr, this message translates to:
  /// **'Plus facile'**
  String get guideEasier;

  /// No description provided for @guideHarder.
  ///
  /// In fr, this message translates to:
  /// **'Plus difficile'**
  String get guideHarder;

  /// No description provided for @detailsHowTo.
  ///
  /// In fr, this message translates to:
  /// **'Consignes'**
  String get detailsHowTo;

  /// No description provided for @detailsVolume.
  ///
  /// In fr, this message translates to:
  /// **'Volume'**
  String get detailsVolume;

  /// No description provided for @detailsDuration.
  ///
  /// In fr, this message translates to:
  /// **'Durée'**
  String get detailsDuration;

  /// No description provided for @detailsStart.
  ///
  /// In fr, this message translates to:
  /// **'Démarrer l\'exercice'**
  String get detailsStart;

  /// No description provided for @detailsDisclaimer.
  ///
  /// In fr, this message translates to:
  /// **'Informations indicatives, sans valeur de conseil médical.'**
  String get detailsDisclaimer;

  /// No description provided for @difficultyBeginner.
  ///
  /// In fr, this message translates to:
  /// **'Débutant'**
  String get difficultyBeginner;

  /// No description provided for @difficultyIntermediate.
  ///
  /// In fr, this message translates to:
  /// **'Intermédiaire'**
  String get difficultyIntermediate;

  /// No description provided for @difficultyAdvanced.
  ///
  /// In fr, this message translates to:
  /// **'Avancé'**
  String get difficultyAdvanced;

  /// No description provided for @progressWeek.
  ///
  /// In fr, this message translates to:
  /// **'Semaine'**
  String get progressWeek;

  /// No description provided for @progressMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois'**
  String get progressMonth;

  /// No description provided for @progressYear.
  ///
  /// In fr, this message translates to:
  /// **'Année'**
  String get progressYear;

  /// No description provided for @progressEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune séance sur cette période'**
  String get progressEmpty;

  /// No description provided for @progressEmptyHint.
  ///
  /// In fr, this message translates to:
  /// **'Terminez une séance pour la voir ici.'**
  String get progressEmptyHint;

  /// No description provided for @progressExplore.
  ///
  /// In fr, this message translates to:
  /// **'Explorer les exercices'**
  String get progressExplore;

  /// No description provided for @homeKeepGoing.
  ///
  /// In fr, this message translates to:
  /// **'Continuez, vous êtes sur la bonne voie !'**
  String get homeKeepGoing;

  /// No description provided for @homeGoalReached.
  ///
  /// In fr, this message translates to:
  /// **'Objectif de la semaine atteint !'**
  String get homeGoalReached;

  /// No description provided for @workoutGetReady.
  ///
  /// In fr, this message translates to:
  /// **'Préparez-vous'**
  String get workoutGetReady;

  /// No description provided for @workoutRest.
  ///
  /// In fr, this message translates to:
  /// **'Repos'**
  String get workoutRest;

  /// No description provided for @workoutHold.
  ///
  /// In fr, this message translates to:
  /// **'Tenez !'**
  String get workoutHold;

  /// No description provided for @workoutReps.
  ///
  /// In fr, this message translates to:
  /// **'répétitions'**
  String get workoutReps;

  /// No description provided for @workoutPaused.
  ///
  /// In fr, this message translates to:
  /// **'En pause'**
  String get workoutPaused;

  /// No description provided for @workoutPause.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get workoutPause;

  /// No description provided for @workoutResume.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre'**
  String get workoutResume;

  /// No description provided for @workoutSetDone.
  ///
  /// In fr, this message translates to:
  /// **'Série terminée'**
  String get workoutSetDone;

  /// No description provided for @workoutSkipRest.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get workoutSkipRest;

  /// No description provided for @workoutSkipExercise.
  ///
  /// In fr, this message translates to:
  /// **'Exercice suivant'**
  String get workoutSkipExercise;

  /// No description provided for @workoutStop.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get workoutStop;

  /// No description provided for @workoutContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get workoutContinue;

  /// No description provided for @workoutStopTitle.
  ///
  /// In fr, this message translates to:
  /// **'Terminer la séance ?'**
  String get workoutStopTitle;

  /// No description provided for @workoutStopSaved.
  ///
  /// In fr, this message translates to:
  /// **'Les séries déjà faites seront enregistrées.'**
  String get workoutStopSaved;

  /// No description provided for @workoutStopNothing.
  ///
  /// In fr, this message translates to:
  /// **'Aucune série n\'est terminée : rien ne sera enregistré.'**
  String get workoutStopNothing;

  /// No description provided for @errorWorkoutNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cette séance est introuvable.'**
  String get errorWorkoutNotFound;

  /// No description provided for @errorLoadWorkouts.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger vos séances. Réessayez.'**
  String get errorLoadWorkouts;

  /// No description provided for @summaryCongrats.
  ///
  /// In fr, this message translates to:
  /// **'Séance terminée !'**
  String get summaryCongrats;

  /// No description provided for @summaryDuration.
  ///
  /// In fr, this message translates to:
  /// **'Durée'**
  String get summaryDuration;

  /// No description provided for @summarySaving.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement…'**
  String get summarySaving;

  /// No description provided for @summarySaved.
  ///
  /// In fr, this message translates to:
  /// **'Séance enregistrée'**
  String get summarySaved;

  /// No description provided for @summarySaveFailed.
  ///
  /// In fr, this message translates to:
  /// **'L\'enregistrement a échoué.'**
  String get summarySaveFailed;

  /// No description provided for @summaryViewProgress.
  ///
  /// In fr, this message translates to:
  /// **'Voir la progression'**
  String get summaryViewProgress;

  /// No description provided for @summaryCaloriesHint.
  ///
  /// In fr, this message translates to:
  /// **'Calories estimées selon la durée, le type d\'exercice et votre poids (70 kg par défaut).'**
  String get summaryCaloriesHint;

  /// No description provided for @actionCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get actionCancel;

  /// No description provided for @actionDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get actionDelete;

  /// No description provided for @actionEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get actionEdit;

  /// No description provided for @actionMore.
  ///
  /// In fr, this message translates to:
  /// **'Plus d\'options'**
  String get actionMore;

  /// No description provided for @goalsAdd.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel objectif'**
  String get goalsAdd;

  /// No description provided for @goalsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun objectif'**
  String get goalsEmpty;

  /// No description provided for @goalsEmptyHint.
  ///
  /// In fr, this message translates to:
  /// **'Fixez-vous un cap et suivez votre avancement.'**
  String get goalsEmptyHint;

  /// No description provided for @goalsCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Atteints'**
  String get goalsCompleted;

  /// No description provided for @goalEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'objectif'**
  String get goalEdit;

  /// No description provided for @goalSaved.
  ///
  /// In fr, this message translates to:
  /// **'Objectif enregistré.'**
  String get goalSaved;

  /// No description provided for @goalDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Objectif supprimé.'**
  String get goalDeleted;

  /// No description provided for @goalDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cet objectif ?'**
  String get goalDeleteTitle;

  /// No description provided for @goalDone.
  ///
  /// In fr, this message translates to:
  /// **'Objectif atteint'**
  String get goalDone;

  /// No description provided for @goalUpdateWeight.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à jour mon poids'**
  String get goalUpdateWeight;

  /// No description provided for @goalAutomaticHint.
  ///
  /// In fr, this message translates to:
  /// **'L\'avancement se calcule tout seul à partir des séances faites après la création de l\'objectif.'**
  String get goalAutomaticHint;

  /// No description provided for @goalTypeWeight.
  ///
  /// In fr, this message translates to:
  /// **'Poids'**
  String get goalTypeWeight;

  /// No description provided for @goalTypeWorkouts.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de séances'**
  String get goalTypeWorkouts;

  /// No description provided for @goalTypeMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Minutes d\'activité'**
  String get goalTypeMinutes;

  /// No description provided for @fieldGoalType.
  ///
  /// In fr, this message translates to:
  /// **'Type d\'objectif'**
  String get fieldGoalType;

  /// No description provided for @fieldCurrentWeight.
  ///
  /// In fr, this message translates to:
  /// **'Poids actuel (kg)'**
  String get fieldCurrentWeight;

  /// No description provided for @fieldTargetWeight.
  ///
  /// In fr, this message translates to:
  /// **'Poids visé (kg)'**
  String get fieldTargetWeight;

  /// No description provided for @fieldTargetWorkouts.
  ///
  /// In fr, this message translates to:
  /// **'Séances à faire'**
  String get fieldTargetWorkouts;

  /// No description provided for @fieldTargetMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Minutes à atteindre'**
  String get fieldTargetMinutes;

  /// No description provided for @fieldDeadline.
  ///
  /// In fr, this message translates to:
  /// **'Date limite'**
  String get fieldDeadline;

  /// No description provided for @validationPositiveInteger.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez un nombre entier positif.'**
  String get validationPositiveInteger;

  /// No description provided for @validationGoalSame.
  ///
  /// In fr, this message translates to:
  /// **'Le poids visé doit être différent.'**
  String get validationGoalSame;

  /// No description provided for @validationGoalTooLow.
  ///
  /// In fr, this message translates to:
  /// **'Ce poids est trop bas pour votre taille. Parlez-en à un professionnel de santé.'**
  String get validationGoalTooLow;

  /// No description provided for @validationDeadline.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une date à venir.'**
  String get validationDeadline;

  /// No description provided for @errorLoadGoals.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger vos objectifs. Réessayez.'**
  String get errorLoadGoals;

  /// No description provided for @errorGoalNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cet objectif est introuvable.'**
  String get errorGoalNotFound;

  /// No description provided for @mealBreakfast.
  ///
  /// In fr, this message translates to:
  /// **'Petit-déjeuner'**
  String get mealBreakfast;

  /// No description provided for @mealLunch.
  ///
  /// In fr, this message translates to:
  /// **'Déjeuner'**
  String get mealLunch;

  /// No description provided for @mealDinner.
  ///
  /// In fr, this message translates to:
  /// **'Dîner'**
  String get mealDinner;

  /// No description provided for @mealSnack.
  ///
  /// In fr, this message translates to:
  /// **'Collation'**
  String get mealSnack;

  /// No description provided for @nutritionToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get nutritionToday;

  /// No description provided for @nutritionPreviousDay.
  ///
  /// In fr, this message translates to:
  /// **'Jour précédent'**
  String get nutritionPreviousDay;

  /// No description provided for @nutritionNextDay.
  ///
  /// In fr, this message translates to:
  /// **'Jour suivant'**
  String get nutritionNextDay;

  /// No description provided for @nutritionAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un aliment'**
  String get nutritionAdd;

  /// No description provided for @nutritionEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'aliment'**
  String get nutritionEdit;

  /// No description provided for @nutritionEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun repas ce jour-là'**
  String get nutritionEmpty;

  /// No description provided for @nutritionEmptyHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez ce que vous avez mangé pour suivre vos calories.'**
  String get nutritionEmptyHint;

  /// No description provided for @nutritionTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total du jour'**
  String get nutritionTotal;

  /// No description provided for @nutritionSaved.
  ///
  /// In fr, this message translates to:
  /// **'Aliment enregistré.'**
  String get nutritionSaved;

  /// No description provided for @nutritionDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Aliment supprimé.'**
  String get nutritionDeleted;

  /// No description provided for @nutritionDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cet aliment ?'**
  String get nutritionDeleteTitle;

  /// No description provided for @nutritionCaloriesHint.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez les calories pour toute la quantité mangée.'**
  String get nutritionCaloriesHint;

  /// No description provided for @fieldMeal.
  ///
  /// In fr, this message translates to:
  /// **'Repas'**
  String get fieldMeal;

  /// No description provided for @fieldFood.
  ///
  /// In fr, this message translates to:
  /// **'Aliment'**
  String get fieldFood;

  /// No description provided for @fieldCalories.
  ///
  /// In fr, this message translates to:
  /// **'Calories (kcal)'**
  String get fieldCalories;

  /// No description provided for @fieldQuantity.
  ///
  /// In fr, this message translates to:
  /// **'Portions'**
  String get fieldQuantity;

  /// No description provided for @validationFoodRequired.
  ///
  /// In fr, this message translates to:
  /// **'L\'aliment est requis.'**
  String get validationFoodRequired;

  /// No description provided for @validationFoodTooLong.
  ///
  /// In fr, this message translates to:
  /// **'80 caractères maximum.'**
  String get validationFoodTooLong;

  /// No description provided for @validationCalories.
  ///
  /// In fr, this message translates to:
  /// **'Entre 1 et 10 000 kcal.'**
  String get validationCalories;

  /// No description provided for @validationQuantity.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez une quantité positive.'**
  String get validationQuantity;

  /// No description provided for @errorLoadNutrition.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger vos repas. Réessayez.'**
  String get errorLoadNutrition;

  /// No description provided for @errorEntryNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cet aliment est introuvable.'**
  String get errorEntryNotFound;

  /// No description provided for @progressMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Minutes'**
  String get progressMinutes;

  /// No description provided for @progressCalories.
  ///
  /// In fr, this message translates to:
  /// **'Calories (est.)'**
  String get progressCalories;

  /// No description provided for @progressHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get progressHistory;

  /// No description provided for @lessThanOneMinute.
  ///
  /// In fr, this message translates to:
  /// **'Moins d\'une minute'**
  String get lessThanOneMinute;

  /// No description provided for @actionEnable.
  ///
  /// In fr, this message translates to:
  /// **'Activer'**
  String get actionEnable;

  /// No description provided for @notificationsReadAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout marquer comme lu'**
  String get notificationsReadAll;

  /// No description provided for @notificationsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification'**
  String get notificationsEmpty;

  /// No description provided for @notificationsEmptyHint.
  ///
  /// In fr, this message translates to:
  /// **'Terminez une séance ou atteignez un objectif : vous serez prévenu ici.'**
  String get notificationsEmptyHint;

  /// No description provided for @notificationsOffHint.
  ///
  /// In fr, this message translates to:
  /// **'Les notifications sont coupées sur ce téléphone.'**
  String get notificationsOffHint;

  /// No description provided for @notificationsDenied.
  ///
  /// In fr, this message translates to:
  /// **'Le téléphone bloque les notifications. Autorisez FitLife dans ses réglages.'**
  String get notificationsDenied;

  /// No description provided for @notificationDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Notification supprimée.'**
  String get notificationDeleted;

  /// No description provided for @notificationDuringWorkout.
  ///
  /// In fr, this message translates to:
  /// **'Terminez d\'abord votre séance.'**
  String get notificationDuringWorkout;

  /// No description provided for @notificationWorkoutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Séance enregistrée'**
  String get notificationWorkoutTitle;

  /// No description provided for @notificationGoalTitle.
  ///
  /// In fr, this message translates to:
  /// **'Objectif atteint !'**
  String get notificationGoalTitle;

  /// No description provided for @notificationChannel.
  ///
  /// In fr, this message translates to:
  /// **'Séances et objectifs'**
  String get notificationChannel;

  /// No description provided for @errorLoadNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les notifications.'**
  String get errorLoadNotifications;

  /// No description provided for @adLabel.
  ///
  /// In fr, this message translates to:
  /// **'Publicité'**
  String get adLabel;

  /// No description provided for @voiceTurnOn.
  ///
  /// In fr, this message translates to:
  /// **'Activer le guide vocal'**
  String get voiceTurnOn;

  /// No description provided for @voiceTurnOff.
  ///
  /// In fr, this message translates to:
  /// **'Couper le guide vocal'**
  String get voiceTurnOff;

  /// No description provided for @voiceUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Guide vocal indisponible. Installez la voix dans les réglages du téléphone, rubrique Synthèse vocale.'**
  String get voiceUnavailable;

  /// No description provided for @voiceFinished.
  ///
  /// In fr, this message translates to:
  /// **'Séance terminée. Bravo !'**
  String get voiceFinished;

  /// No description provided for @actionChoose.
  ///
  /// In fr, this message translates to:
  /// **'Choisir'**
  String get actionChoose;

  /// No description provided for @foodSearchTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un aliment'**
  String get foodSearchTitle;

  /// No description provided for @foodSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Yaourt, riz, pomme…'**
  String get foodSearchHint;

  /// No description provided for @foodSearchTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez au moins 2 lettres.'**
  String get foodSearchTooShort;

  /// No description provided for @foodSearchEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun aliment trouvé'**
  String get foodSearchEmpty;

  /// No description provided for @foodSearchEmptyHint.
  ///
  /// In fr, this message translates to:
  /// **'Essayez un mot plus simple, ou saisissez l\'aliment à la main.'**
  String get foodSearchEmptyHint;

  /// No description provided for @foodSource.
  ///
  /// In fr, this message translates to:
  /// **'Données : Open Food Facts, licence ODbL. Valeurs saisies par ses contributeurs.'**
  String get foodSource;

  /// No description provided for @foodCommon.
  ///
  /// In fr, this message translates to:
  /// **'Aliments courants, valeurs moyennes'**
  String get foodCommon;

  /// No description provided for @foodOfflineResults.
  ///
  /// In fr, this message translates to:
  /// **'Voici nos aliments courants.'**
  String get foodOfflineResults;

  /// No description provided for @foodErrorOffline.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion à Internet.'**
  String get foodErrorOffline;

  /// No description provided for @foodErrorTimeout.
  ///
  /// In fr, this message translates to:
  /// **'Le service met trop de temps à répondre.'**
  String get foodErrorTimeout;

  /// No description provided for @foodErrorBusy.
  ///
  /// In fr, this message translates to:
  /// **'Trop de recherches. Patientez une minute.'**
  String get foodErrorBusy;

  /// No description provided for @foodErrorUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Le service est indisponible pour le moment.'**
  String get foodErrorUnavailable;

  /// No description provided for @fieldGrams.
  ///
  /// In fr, this message translates to:
  /// **'Quantité (g ou ml)'**
  String get fieldGrams;

  /// No description provided for @validationGrams.
  ///
  /// In fr, this message translates to:
  /// **'Entre 1 et 5 000.'**
  String get validationGrams;

  /// No description provided for @activeWorkoutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Séance en cours'**
  String get activeWorkoutTitle;

  /// No description provided for @summaryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Résumé de la séance'**
  String get summaryTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get settingsTheme;

  /// No description provided for @settingsThemeLight.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get settingsThemeDark;

  /// No description provided for @settingsNotificationsHint.
  ///
  /// In fr, this message translates to:
  /// **'Séances enregistrées et objectifs atteints'**
  String get settingsNotificationsHint;

  /// No description provided for @settingsNotificationsUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Indisponibles sur cet appareil'**
  String get settingsNotificationsUnavailable;

  /// No description provided for @settingsData.
  ///
  /// In fr, this message translates to:
  /// **'Données'**
  String get settingsData;

  /// No description provided for @settingsDataLocal.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrées sur cet appareil'**
  String get settingsDataLocal;

  /// No description provided for @settingsFirebaseReady.
  ///
  /// In fr, this message translates to:
  /// **'Firebase configuré'**
  String get settingsFirebaseReady;

  /// No description provided for @settingsFirebaseMissing.
  ///
  /// In fr, this message translates to:
  /// **'Firebase non configuré'**
  String get settingsFirebaseMissing;

  /// No description provided for @settingsDataCloud.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisées avec votre compte'**
  String get settingsDataCloud;

  /// No description provided for @settingsSignOut.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get settingsSignOut;

  /// No description provided for @actionSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get actionSave;

  /// No description provided for @errorOffline.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion. Vérifiez votre réseau et réessayez.'**
  String get errorOffline;

  /// No description provided for @errorPermission.
  ///
  /// In fr, this message translates to:
  /// **'Accès refusé. Déconnectez-vous, puis reconnectez-vous.'**
  String get errorPermission;

  /// No description provided for @errorUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Réessayez.'**
  String get errorUnknown;

  /// No description provided for @errorLoadProfile.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger votre profil. Réessayez.'**
  String get errorLoadProfile;

  /// No description provided for @savedOffline.
  ///
  /// In fr, this message translates to:
  /// **'Enregistré sur l\'appareil. L\'envoi se fera au retour du réseau.'**
  String get savedOffline;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'Email ou mot de passe incorrect.'**
  String get authInvalidCredentials;

  /// No description provided for @authEmailInUse.
  ///
  /// In fr, this message translates to:
  /// **'Un compte existe déjà avec cet email.'**
  String get authEmailInUse;

  /// No description provided for @authAccountDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte est désactivé.'**
  String get authAccountDisabled;

  /// No description provided for @authOtherMethod.
  ///
  /// In fr, this message translates to:
  /// **'Cet email utilise une autre méthode de connexion.'**
  String get authOtherMethod;

  /// No description provided for @authTooManyRequests.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Patientez quelques minutes.'**
  String get authTooManyRequests;

  /// No description provided for @authGoogleNotConfigured.
  ///
  /// In fr, this message translates to:
  /// **'La connexion Google n\'est pas encore configurée.'**
  String get authGoogleNotConfigured;

  /// No description provided for @authNotConfigured.
  ///
  /// In fr, this message translates to:
  /// **'La connexion n\'est pas configurée. Utilisez le mode démo.'**
  String get authNotConfigured;

  /// No description provided for @forgotSent.
  ///
  /// In fr, this message translates to:
  /// **'Si un compte existe pour cet email, vous allez recevoir un lien.'**
  String get forgotSent;

  /// No description provided for @validationNameTooLong.
  ///
  /// In fr, this message translates to:
  /// **'40 caractères maximum.'**
  String get validationNameTooLong;

  /// No description provided for @validationHeight.
  ///
  /// In fr, this message translates to:
  /// **'Entre 50 et 260 cm.'**
  String get validationHeight;

  /// No description provided for @validationWeight.
  ///
  /// In fr, this message translates to:
  /// **'Entre 20 et 400 kg.'**
  String get validationWeight;

  /// No description provided for @fieldHeight.
  ///
  /// In fr, this message translates to:
  /// **'Taille (cm)'**
  String get fieldHeight;

  /// No description provided for @fieldWeight.
  ///
  /// In fr, this message translates to:
  /// **'Poids (kg)'**
  String get fieldWeight;

  /// No description provided for @profileHeight.
  ///
  /// In fr, this message translates to:
  /// **'Taille'**
  String get profileHeight;

  /// No description provided for @profileWeight.
  ///
  /// In fr, this message translates to:
  /// **'Poids'**
  String get profileWeight;

  /// No description provided for @profileEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get profileEdit;

  /// No description provided for @profileSaved.
  ///
  /// In fr, this message translates to:
  /// **'Profil enregistré.'**
  String get profileSaved;

  /// No description provided for @settingsSaveError.
  ///
  /// In fr, this message translates to:
  /// **'Le réglage n\'a pas pu être enregistré.'**
  String get settingsSaveError;

  /// No description provided for @muscleChest.
  ///
  /// In fr, this message translates to:
  /// **'Pectoraux'**
  String get muscleChest;

  /// No description provided for @muscleTriceps.
  ///
  /// In fr, this message translates to:
  /// **'Triceps'**
  String get muscleTriceps;

  /// No description provided for @muscleShoulders.
  ///
  /// In fr, this message translates to:
  /// **'Épaules'**
  String get muscleShoulders;

  /// No description provided for @muscleCore.
  ///
  /// In fr, this message translates to:
  /// **'Abdos et gainage'**
  String get muscleCore;

  /// No description provided for @muscleQuads.
  ///
  /// In fr, this message translates to:
  /// **'Quadriceps'**
  String get muscleQuads;

  /// No description provided for @muscleGlutes.
  ///
  /// In fr, this message translates to:
  /// **'Fessiers'**
  String get muscleGlutes;

  /// No description provided for @muscleHamstrings.
  ///
  /// In fr, this message translates to:
  /// **'Ischio-jambiers'**
  String get muscleHamstrings;

  /// No description provided for @muscleCalves.
  ///
  /// In fr, this message translates to:
  /// **'Mollets'**
  String get muscleCalves;

  /// No description provided for @muscleBack.
  ///
  /// In fr, this message translates to:
  /// **'Dos'**
  String get muscleBack;

  /// No description provided for @muscleFullBody.
  ///
  /// In fr, this message translates to:
  /// **'Corps entier'**
  String get muscleFullBody;

  /// No description provided for @exercisePushUps.
  ///
  /// In fr, this message translates to:
  /// **'Pompes'**
  String get exercisePushUps;

  /// No description provided for @exercisePushUpsDesc.
  ///
  /// In fr, this message translates to:
  /// **'Mains sous les épaules, corps aligné de la tête aux talons. Descendez la poitrine près du sol, puis poussez sans creuser le dos.'**
  String get exercisePushUpsDesc;

  /// No description provided for @exerciseSquats.
  ///
  /// In fr, this message translates to:
  /// **'Squats'**
  String get exerciseSquats;

  /// No description provided for @exerciseSquatsDesc.
  ///
  /// In fr, this message translates to:
  /// **'Pieds à largeur d\'épaules, dos droit. Poussez les hanches en arrière, pliez les genoux, puis remontez en appuyant sur les talons.'**
  String get exerciseSquatsDesc;

  /// No description provided for @exercisePlank.
  ///
  /// In fr, this message translates to:
  /// **'Planche'**
  String get exercisePlank;

  /// No description provided for @exercisePlankDesc.
  ///
  /// In fr, this message translates to:
  /// **'Appuyez-vous sur les avant-bras et les orteils. Gardez le bassin aligné, contractez les abdominaux et respirez régulièrement.'**
  String get exercisePlankDesc;

  /// No description provided for @exerciseLunges.
  ///
  /// In fr, this message translates to:
  /// **'Fentes'**
  String get exerciseLunges;

  /// No description provided for @exerciseLungesDesc.
  ///
  /// In fr, this message translates to:
  /// **'Faites un grand pas en avant et descendez jusqu\'à plier les deux genoux. Remontez, puis changez de jambe.'**
  String get exerciseLungesDesc;

  /// No description provided for @exerciseJumpingJacks.
  ///
  /// In fr, this message translates to:
  /// **'Jumping jacks'**
  String get exerciseJumpingJacks;

  /// No description provided for @exerciseJumpingJacksDesc.
  ///
  /// In fr, this message translates to:
  /// **'Sautez en écartant les jambes et en levant les bras, puis revenez. Réceptionnez-vous en souplesse.'**
  String get exerciseJumpingJacksDesc;

  /// No description provided for @exerciseHighKnees.
  ///
  /// In fr, this message translates to:
  /// **'Montées de genoux'**
  String get exerciseHighKnees;

  /// No description provided for @exerciseHighKneesDesc.
  ///
  /// In fr, this message translates to:
  /// **'Courez sur place en montant les genoux à hauteur de hanches. Gardez le buste droit et balancez les bras.'**
  String get exerciseHighKneesDesc;

  /// No description provided for @exerciseBurpees.
  ///
  /// In fr, this message translates to:
  /// **'Burpees'**
  String get exerciseBurpees;

  /// No description provided for @exerciseBurpeesDesc.
  ///
  /// In fr, this message translates to:
  /// **'Accroupissez-vous, posez les mains et lancez les pieds en arrière. Ramenez-les, puis terminez par un saut.'**
  String get exerciseBurpeesDesc;

  /// No description provided for @exerciseChildsPose.
  ///
  /// In fr, this message translates to:
  /// **'Posture de l\'enfant'**
  String get exerciseChildsPose;

  /// No description provided for @exerciseChildsPoseDesc.
  ///
  /// In fr, this message translates to:
  /// **'À genoux, asseyez-vous sur les talons et allongez les bras devant vous. Relâchez le dos en respirant lentement.'**
  String get exerciseChildsPoseDesc;

  /// No description provided for @exerciseDownwardDog.
  ///
  /// In fr, this message translates to:
  /// **'Chien tête en bas'**
  String get exerciseDownwardDog;

  /// No description provided for @exerciseDownwardDogDesc.
  ///
  /// In fr, this message translates to:
  /// **'À quatre pattes, levez les hanches pour former un V inversé. Allongez le dos et gardez les genoux souples.'**
  String get exerciseDownwardDogDesc;

  /// No description provided for @exerciseHamstringStretch.
  ///
  /// In fr, this message translates to:
  /// **'Étirement des ischio-jambiers'**
  String get exerciseHamstringStretch;

  /// No description provided for @exerciseHamstringStretchDesc.
  ///
  /// In fr, this message translates to:
  /// **'Assis, une jambe tendue, penchez-vous vers l\'avant sans arrondir le dos. Maintenez sans à-coups, puis changez de jambe.'**
  String get exerciseHamstringStretchDesc;

  /// No description provided for @exerciseShoulderStretch.
  ///
  /// In fr, this message translates to:
  /// **'Étirement des épaules'**
  String get exerciseShoulderStretch;

  /// No description provided for @exerciseShoulderStretchDesc.
  ///
  /// In fr, this message translates to:
  /// **'Passez un bras devant la poitrine et maintenez-le avec l\'autre. Gardez l\'épaule basse, puis changez de côté.'**
  String get exerciseShoulderStretchDesc;

  /// No description provided for @guidePushUpsSteps.
  ///
  /// In fr, this message translates to:
  /// **'Mains un peu plus larges que les épaules, corps bien aligné.\nDescendez en pliant les coudes, la poitrine près du sol.\nPoussez dans les mains jusqu\'à tendre les bras.'**
  String get guidePushUpsSteps;

  /// No description provided for @guidePushUpsMistake.
  ///
  /// In fr, this message translates to:
  /// **'Laisser le bassin tomber et creuser le bas du dos.'**
  String get guidePushUpsMistake;

  /// No description provided for @guidePushUpsEasier.
  ///
  /// In fr, this message translates to:
  /// **'Posez les genoux au sol, ou poussez contre un mur.'**
  String get guidePushUpsEasier;

  /// No description provided for @guidePushUpsHarder.
  ///
  /// In fr, this message translates to:
  /// **'Descendez en trois secondes, ou surélevez les pieds.'**
  String get guidePushUpsHarder;

  /// No description provided for @guidePushUpsBreath.
  ///
  /// In fr, this message translates to:
  /// **'Inspirez en descendant, soufflez en poussant.'**
  String get guidePushUpsBreath;

  /// No description provided for @guideSquatsSteps.
  ///
  /// In fr, this message translates to:
  /// **'Debout, pieds à largeur d\'épaules, dos droit.\nPoussez les hanches en arrière et pliez les genoux.\nRemontez en appuyant sur les talons.'**
  String get guideSquatsSteps;

  /// No description provided for @guideSquatsMistake.
  ///
  /// In fr, this message translates to:
  /// **'Décoller les talons et arrondir le dos.'**
  String get guideSquatsMistake;

  /// No description provided for @guideSquatsEasier.
  ///
  /// In fr, this message translates to:
  /// **'Asseyez-vous sur une chaise, puis relevez-vous.'**
  String get guideSquatsEasier;

  /// No description provided for @guideSquatsHarder.
  ///
  /// In fr, this message translates to:
  /// **'Restez deux secondes en bas avant de remonter.'**
  String get guideSquatsHarder;

  /// No description provided for @guideSquatsBreath.
  ///
  /// In fr, this message translates to:
  /// **'Inspirez en descendant, soufflez en remontant.'**
  String get guideSquatsBreath;

  /// No description provided for @guidePlankSteps.
  ///
  /// In fr, this message translates to:
  /// **'Avant-bras au sol, coudes sous les épaules.\nDécollez les genoux et alignez tout le corps.\nSerrez le ventre et tenez la position.'**
  String get guidePlankSteps;

  /// No description provided for @guidePlankMistake.
  ///
  /// In fr, this message translates to:
  /// **'Monter les fesses trop haut, ou les laisser tomber.'**
  String get guidePlankMistake;

  /// No description provided for @guidePlankEasier.
  ///
  /// In fr, this message translates to:
  /// **'Gardez les genoux au sol.'**
  String get guidePlankEasier;

  /// No description provided for @guidePlankHarder.
  ///
  /// In fr, this message translates to:
  /// **'Levez un pied de quelques centimètres, puis l\'autre.'**
  String get guidePlankHarder;

  /// No description provided for @guidePlankBreath.
  ///
  /// In fr, this message translates to:
  /// **'Respirez lentement, sans bloquer l\'air.'**
  String get guidePlankBreath;

  /// No description provided for @guideLungesSteps.
  ///
  /// In fr, this message translates to:
  /// **'Debout, buste droit, regard devant vous.\nFaites un grand pas en avant et pliez les deux genoux.\nPoussez sur le pied avant pour revenir, puis changez de jambe.'**
  String get guideLungesSteps;

  /// No description provided for @guideLungesMistake.
  ///
  /// In fr, this message translates to:
  /// **'Pencher le buste et décoller le talon avant.'**
  String get guideLungesMistake;

  /// No description provided for @guideLungesEasier.
  ///
  /// In fr, this message translates to:
  /// **'Tenez un mur et descendez moins bas.'**
  String get guideLungesEasier;

  /// No description provided for @guideLungesHarder.
  ///
  /// In fr, this message translates to:
  /// **'Enchaînez en marchant, sans revenir en arrière.'**
  String get guideLungesHarder;

  /// No description provided for @guideLungesBreath.
  ///
  /// In fr, this message translates to:
  /// **'Inspirez en descendant, soufflez en revenant.'**
  String get guideLungesBreath;

  /// No description provided for @guideJumpingJacksSteps.
  ///
  /// In fr, this message translates to:
  /// **'Debout, pieds joints, bras le long du corps.\nSautez : écartez les pieds et montez les bras.\nSautez encore pour revenir au départ.'**
  String get guideJumpingJacksSteps;

  /// No description provided for @guideJumpingJacksMistake.
  ///
  /// In fr, this message translates to:
  /// **'Ne monter les bras qu\'à moitié et retomber lourdement.'**
  String get guideJumpingJacksMistake;

  /// No description provided for @guideJumpingJacksEasier.
  ///
  /// In fr, this message translates to:
  /// **'Écartez un pied après l\'autre, sans sauter.'**
  String get guideJumpingJacksEasier;

  /// No description provided for @guideJumpingJacksHarder.
  ///
  /// In fr, this message translates to:
  /// **'Accélérez, ou pliez davantage les genoux.'**
  String get guideJumpingJacksHarder;

  /// No description provided for @guideJumpingJacksBreath.
  ///
  /// In fr, this message translates to:
  /// **'Respirez régulièrement, au rythme des sauts.'**
  String get guideJumpingJacksBreath;

  /// No description provided for @guideHighKneesSteps.
  ///
  /// In fr, this message translates to:
  /// **'Debout, buste droit, ventre serré.\nMontez un genou à hauteur de hanche.\nChangez de jambe en rythme, avec les bras.'**
  String get guideHighKneesSteps;

  /// No description provided for @guideHighKneesMistake.
  ///
  /// In fr, this message translates to:
  /// **'Se pencher en arrière et lever à peine les genoux.'**
  String get guideHighKneesMistake;

  /// No description provided for @guideHighKneesEasier.
  ///
  /// In fr, this message translates to:
  /// **'Marchez sur place en montant les genoux.'**
  String get guideHighKneesEasier;

  /// No description provided for @guideHighKneesHarder.
  ///
  /// In fr, this message translates to:
  /// **'Accélérez pendant dix secondes, puis ralentissez.'**
  String get guideHighKneesHarder;

  /// No description provided for @guideHighKneesBreath.
  ///
  /// In fr, this message translates to:
  /// **'Soufflez souvent et court, sans bloquer l\'air.'**
  String get guideHighKneesBreath;

  /// No description provided for @guideBurpeesSteps.
  ///
  /// In fr, this message translates to:
  /// **'Accroupissez-vous et posez les mains au sol.\nLancez les pieds en arrière, puis ramenez-les.\nRelevez-vous et sautez, bras vers le haut.'**
  String get guideBurpeesSteps;

  /// No description provided for @guideBurpeesMistake.
  ///
  /// In fr, this message translates to:
  /// **'Laisser le bassin tomber quand les pieds partent en arrière.'**
  String get guideBurpeesMistake;

  /// No description provided for @guideBurpeesEasier.
  ///
  /// In fr, this message translates to:
  /// **'Reculez un pied après l\'autre et ne sautez pas.'**
  String get guideBurpeesEasier;

  /// No description provided for @guideBurpeesHarder.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez une pompe avant de ramener les pieds.'**
  String get guideBurpeesHarder;

  /// No description provided for @guideBurpeesBreath.
  ///
  /// In fr, this message translates to:
  /// **'Inspirez en descendant, soufflez en sautant.'**
  String get guideBurpeesBreath;

  /// No description provided for @guideChildsPoseSteps.
  ///
  /// In fr, this message translates to:
  /// **'À genoux, assis sur les talons.\nPenchez-vous et allongez les bras devant vous.\nPosez le front et relâchez le dos.'**
  String get guideChildsPoseSteps;

  /// No description provided for @guideChildsPoseMistake.
  ///
  /// In fr, this message translates to:
  /// **'Décoller les fesses des talons et crisper les épaules.'**
  String get guideChildsPoseMistake;

  /// No description provided for @guideChildsPoseEasier.
  ///
  /// In fr, this message translates to:
  /// **'Glissez un coussin sous les fesses ou le front.'**
  String get guideChildsPoseEasier;

  /// No description provided for @guideChildsPoseHarder.
  ///
  /// In fr, this message translates to:
  /// **'Déplacez les mains d\'un côté, puis de l\'autre.'**
  String get guideChildsPoseHarder;

  /// No description provided for @guideChildsPoseBreath.
  ///
  /// In fr, this message translates to:
  /// **'Respirez lentement et profondément.'**
  String get guideChildsPoseBreath;

  /// No description provided for @guideDownwardDogSteps.
  ///
  /// In fr, this message translates to:
  /// **'À quatre pattes, mains devant les épaules.\nLevez les hanches et allongez le dos.\nApprochez les talons du sol, sans forcer.'**
  String get guideDownwardDogSteps;

  /// No description provided for @guideDownwardDogMistake.
  ///
  /// In fr, this message translates to:
  /// **'Arrondir le dos et regarder devant soi.'**
  String get guideDownwardDogMistake;

  /// No description provided for @guideDownwardDogEasier.
  ///
  /// In fr, this message translates to:
  /// **'Gardez les genoux pliés et les talons levés.'**
  String get guideDownwardDogEasier;

  /// No description provided for @guideDownwardDogHarder.
  ///
  /// In fr, this message translates to:
  /// **'Levez une jambe tendue, puis l\'autre.'**
  String get guideDownwardDogHarder;

  /// No description provided for @guideDownwardDogBreath.
  ///
  /// In fr, this message translates to:
  /// **'Respirez lentement par le nez.'**
  String get guideDownwardDogBreath;

  /// No description provided for @guideHamstringStretchSteps.
  ///
  /// In fr, this message translates to:
  /// **'Assis, une jambe tendue, l\'autre pliée.\nPenchez le buste vers l\'avant, dos long.\nTenez sans à-coups, puis changez de jambe.'**
  String get guideHamstringStretchSteps;

  /// No description provided for @guideHamstringStretchMistake.
  ///
  /// In fr, this message translates to:
  /// **'Arrondir le dos pour toucher ses pieds.'**
  String get guideHamstringStretchMistake;

  /// No description provided for @guideHamstringStretchEasier.
  ///
  /// In fr, this message translates to:
  /// **'Pliez un peu le genou, ou passez une serviette sous le pied.'**
  String get guideHamstringStretchEasier;

  /// No description provided for @guideHamstringStretchHarder.
  ///
  /// In fr, this message translates to:
  /// **'Penchez-vous un peu plus à chaque expiration.'**
  String get guideHamstringStretchHarder;

  /// No description provided for @guideHamstringStretchBreath.
  ///
  /// In fr, this message translates to:
  /// **'Soufflez doucement en vous penchant.'**
  String get guideHamstringStretchBreath;

  /// No description provided for @guideShoulderStretchSteps.
  ///
  /// In fr, this message translates to:
  /// **'Debout, passez un bras devant la poitrine.\nRapprochez-le avec l\'autre bras et tenez.\nRelâchez, puis changez de côté.'**
  String get guideShoulderStretchSteps;

  /// No description provided for @guideShoulderStretchMistake.
  ///
  /// In fr, this message translates to:
  /// **'Monter les épaules vers les oreilles.'**
  String get guideShoulderStretchMistake;

  /// No description provided for @guideShoulderStretchEasier.
  ///
  /// In fr, this message translates to:
  /// **'Tirez moins fort, ou gardez le coude plié.'**
  String get guideShoulderStretchEasier;

  /// No description provided for @guideShoulderStretchHarder.
  ///
  /// In fr, this message translates to:
  /// **'Tenez quinze secondes de plus de chaque côté.'**
  String get guideShoulderStretchHarder;

  /// No description provided for @guideShoulderStretchBreath.
  ///
  /// In fr, this message translates to:
  /// **'Respirez calmement et relâchez les épaules.'**
  String get guideShoulderStretchBreath;

  /// No description provided for @unitCm.
  ///
  /// In fr, this message translates to:
  /// **'{value} cm'**
  String unitCm(double value);

  /// No description provided for @unitKg.
  ///
  /// In fr, this message translates to:
  /// **'{value} kg'**
  String unitKg(double value);

  /// No description provided for @homeGreetingName.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {name}'**
  String homeGreetingName(String name);

  /// No description provided for @homeWeekProgress.
  ///
  /// In fr, this message translates to:
  /// **'{done} / {goal} séances'**
  String homeWeekProgress(int done, int goal);

  /// No description provided for @unitKcal.
  ///
  /// In fr, this message translates to:
  /// **'{count} kcal'**
  String unitKcal(int count);

  /// No description provided for @workoutSetOf.
  ///
  /// In fr, this message translates to:
  /// **'Série {current}/{total}'**
  String workoutSetOf(int current, int total);

  /// No description provided for @workoutExerciseOf.
  ///
  /// In fr, this message translates to:
  /// **'Exercice {current}/{total}'**
  String workoutExerciseOf(int current, int total);

  /// No description provided for @workoutSetsDone.
  ///
  /// In fr, this message translates to:
  /// **'{done}/{total} séries terminées'**
  String workoutSetsDone(int done, int total);

  /// No description provided for @summaryExercises.
  ///
  /// In fr, this message translates to:
  /// **'Exercices terminés : {done}/{total}'**
  String summaryExercises(int done, int total);

  /// No description provided for @workoutStartAll.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{Démarrer la séance} other{Démarrer la séance ({count} exercices)}}'**
  String workoutStartAll(int count);

  /// No description provided for @goalUntil.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'au {date}'**
  String goalUntil(String date);

  /// No description provided for @goalLate.
  ///
  /// In fr, this message translates to:
  /// **'En retard : {date}'**
  String goalLate(String date);

  /// No description provided for @goalReachWeight.
  ///
  /// In fr, this message translates to:
  /// **'Atteindre {weight} kg'**
  String goalReachWeight(double weight);

  /// No description provided for @goalWeightStatus.
  ///
  /// In fr, this message translates to:
  /// **'{current} kg · départ {start} kg'**
  String goalWeightStatus(double current, double start);

  /// No description provided for @goalDoWorkouts.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{Faire 1 séance} other{Faire {count} séances}}'**
  String goalDoWorkouts(int count);

  /// No description provided for @goalDoMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{Bouger 1 minute} other{Bouger {count} minutes}}'**
  String goalDoMinutes(int count);

  /// No description provided for @goalCountStatus.
  ///
  /// In fr, this message translates to:
  /// **'{current} / {target}'**
  String goalCountStatus(int current, int target);

  /// No description provided for @nutritionReference.
  ///
  /// In fr, this message translates to:
  /// **'Repère moyen indicatif : {count} kcal'**
  String nutritionReference(int count);

  /// No description provided for @portions.
  ///
  /// In fr, this message translates to:
  /// **'Quantité : {count}'**
  String portions(double count);

  /// No description provided for @notificationWorkoutBody.
  ///
  /// In fr, this message translates to:
  /// **'{title} · {duration} · {calories} kcal'**
  String notificationWorkoutBody(String title, String duration, int calories);

  /// No description provided for @voiceRest.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{Repos, {count} seconde.} other{Repos, {count} secondes.}}'**
  String voiceRest(int count);

  /// No description provided for @voiceNext.
  ///
  /// In fr, this message translates to:
  /// **'Prochain exercice : {name}.'**
  String voiceNext(String name);

  /// No description provided for @voiceHold.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{Tenez {count} seconde.} other{Tenez {count} secondes.}}'**
  String voiceHold(int count);

  /// No description provided for @voiceReps.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{C\'est parti : {count} répétition.} other{C\'est parti : {count} répétitions.}}'**
  String voiceReps(int count);

  /// No description provided for @unitGrams.
  ///
  /// In fr, this message translates to:
  /// **'{value} g'**
  String unitGrams(double value);

  /// No description provided for @foodPer100g.
  ///
  /// In fr, this message translates to:
  /// **'{count} kcal pour 100 g'**
  String foodPer100g(int count);

  /// No description provided for @unitMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{count} min'**
  String unitMinutes(int count);

  /// No description provided for @volumeReps.
  ///
  /// In fr, this message translates to:
  /// **'{sets} × {reps} reps'**
  String volumeReps(int sets, int reps);

  /// No description provided for @volumeHold.
  ///
  /// In fr, this message translates to:
  /// **'{sets} × {seconds} s'**
  String volumeHold(int sets, int seconds);

  /// No description provided for @percentValue.
  ///
  /// In fr, this message translates to:
  /// **'{value}'**
  String percentValue(double value);

  /// No description provided for @exercisesCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun exercice} one{{count} exercice} other{{count} exercices}}'**
  String exercisesCount(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
