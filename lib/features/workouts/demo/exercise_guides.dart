import '../../../l10n/app_localizations.dart';

/// Conseils d'un exercice, dans la langue choisie.
typedef ExerciseGuide = ({
  List<String> steps,
  String mistake,
  String easier,
  String harder,
  String breath,
});

extension ExerciseGuideL10n on AppLocalizations {
  /// `null` pour un exercice ajouté dans Firestore sans guide.
  ExerciseGuide? exerciseGuide(String id) => switch (id) {
    'push_ups' => (
      steps: _lines(guidePushUpsSteps),
      mistake: guidePushUpsMistake,
      easier: guidePushUpsEasier,
      harder: guidePushUpsHarder,
      breath: guidePushUpsBreath,
    ),
    'squats' => (
      steps: _lines(guideSquatsSteps),
      mistake: guideSquatsMistake,
      easier: guideSquatsEasier,
      harder: guideSquatsHarder,
      breath: guideSquatsBreath,
    ),
    'plank' => (
      steps: _lines(guidePlankSteps),
      mistake: guidePlankMistake,
      easier: guidePlankEasier,
      harder: guidePlankHarder,
      breath: guidePlankBreath,
    ),
    'lunges' => (
      steps: _lines(guideLungesSteps),
      mistake: guideLungesMistake,
      easier: guideLungesEasier,
      harder: guideLungesHarder,
      breath: guideLungesBreath,
    ),
    'jumping_jacks' => (
      steps: _lines(guideJumpingJacksSteps),
      mistake: guideJumpingJacksMistake,
      easier: guideJumpingJacksEasier,
      harder: guideJumpingJacksHarder,
      breath: guideJumpingJacksBreath,
    ),
    'high_knees' => (
      steps: _lines(guideHighKneesSteps),
      mistake: guideHighKneesMistake,
      easier: guideHighKneesEasier,
      harder: guideHighKneesHarder,
      breath: guideHighKneesBreath,
    ),
    'burpees' => (
      steps: _lines(guideBurpeesSteps),
      mistake: guideBurpeesMistake,
      easier: guideBurpeesEasier,
      harder: guideBurpeesHarder,
      breath: guideBurpeesBreath,
    ),
    'childs_pose' => (
      steps: _lines(guideChildsPoseSteps),
      mistake: guideChildsPoseMistake,
      easier: guideChildsPoseEasier,
      harder: guideChildsPoseHarder,
      breath: guideChildsPoseBreath,
    ),
    'downward_dog' => (
      steps: _lines(guideDownwardDogSteps),
      mistake: guideDownwardDogMistake,
      easier: guideDownwardDogEasier,
      harder: guideDownwardDogHarder,
      breath: guideDownwardDogBreath,
    ),
    'hamstring_stretch' => (
      steps: _lines(guideHamstringStretchSteps),
      mistake: guideHamstringStretchMistake,
      easier: guideHamstringStretchEasier,
      harder: guideHamstringStretchHarder,
      breath: guideHamstringStretchBreath,
    ),
    'shoulder_stretch' => (
      steps: _lines(guideShoulderStretchSteps),
      mistake: guideShoulderStretchMistake,
      easier: guideShoulderStretchEasier,
      harder: guideShoulderStretchHarder,
      breath: guideShoulderStretchBreath,
    ),
    _ => null,
  };
}

/// Une étape par ligne dans les fichiers de traduction.
List<String> _lines(String text) => text.split('\n');
