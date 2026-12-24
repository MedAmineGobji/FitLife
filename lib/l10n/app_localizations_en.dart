// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get coachTitle => 'AI coach';

  @override
  String get coachCardHint => 'Ask a question, get a tailored workout';

  @override
  String get coachNew => 'New conversation';

  @override
  String get coachWelcome =>
      'Your coach answers your questions and suggests workouts.';

  @override
  String get coachPrivacySent =>
      'Sent to Google (Gemini): your messages, your workouts from the last 14 days and your goal progress.';

  @override
  String get coachPrivacyKept =>
      'Never added by FitLife: your name, email, height and weight.';

  @override
  String get coachPrivacyAdvice =>
      'Don\'t write anything personal or confidential: Google may use messages to improve its services.';

  @override
  String get coachNotDoctor =>
      'The coach can make mistakes and doesn\'t replace a health professional.';

  @override
  String get coachAccept => 'Accept and start';

  @override
  String get coachEmptyTitle => 'What would you like to know?';

  @override
  String get coachAskShort => 'Suggest a 10-minute workout';

  @override
  String get coachAskWeek => 'What should I do after my recent workouts?';

  @override
  String get coachAskSquat => 'How do I do a proper squat?';

  @override
  String get coachAskFood => 'What should I eat before a workout?';

  @override
  String get coachHint => 'Type your question';

  @override
  String get coachSend => 'Send';

  @override
  String get coachThinking => 'The coach is thinking…';

  @override
  String get coachDisclaimer =>
      'AI can make mistakes. This is not medical advice.';

  @override
  String get coachErrorOffline => 'No internet connection.';

  @override
  String get coachErrorTimeout => 'The coach is taking too long to answer.';

  @override
  String get coachErrorBusy => 'The coach is very busy. Try again in a minute.';

  @override
  String get coachErrorNotConfigured =>
      'The coach isn\'t enabled on this device yet.';

  @override
  String get coachErrorRefused =>
      'The coach can\'t answer this message. Try rephrasing it.';

  @override
  String get coachErrorUnavailable => 'The coach is unavailable right now.';

  @override
  String get appTagline => 'Train · Track · Achieve';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionSeeAll => 'See all';

  @override
  String get actionStart => 'Start';

  @override
  String get actionBackHome => 'Back to home';

  @override
  String get navHome => 'Home';

  @override
  String get navWorkouts => 'Workouts';

  @override
  String get navProgress => 'Progress';

  @override
  String get navGoals => 'Goals';

  @override
  String get navNutrition => 'Nutrition';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navProfile => 'Profile';

  @override
  String get navSettings => 'Settings';

  @override
  String get menuOpen => 'Open menu';

  @override
  String get loading => 'Loading…';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorLoadExercises =>
      'Couldn\'t load the exercises. Please try again.';

  @override
  String get errorPageNotFound => 'This page can\'t be found.';

  @override
  String get errorExerciseNotFound => 'This exercise can\'t be found.';

  @override
  String get loginTitle => 'Every effort counts';

  @override
  String get loginSubtitle => 'Sign in to get back to training';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginGoogle => 'Continue with Google';

  @override
  String get loginOr => 'or';

  @override
  String get loginForgot => 'Forgot password?';

  @override
  String get loginNoAccount => 'Don\'t have an account?';

  @override
  String get loginCreate => 'Sign up';

  @override
  String get registerTitle => 'Create account';

  @override
  String get registerSubtitle => 'Join the FitLife community';

  @override
  String get registerButton => 'Register';

  @override
  String get registerHaveAccount => 'Already have an account?';

  @override
  String get forgotTitle => 'Forgot password';

  @override
  String get forgotSubtitle => 'Enter your email to receive a reset link.';

  @override
  String get forgotButton => 'Send link';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldConfirmPassword => 'Confirm password';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get validationNameRequired => 'Name is required.';

  @override
  String get validationEmailRequired => 'Email is required.';

  @override
  String get validationEmailInvalid => 'Invalid email address.';

  @override
  String get validationPasswordRequired => 'Password is required.';

  @override
  String get validationPasswordWeak =>
      'At least 8 characters, with a letter and a number.';

  @override
  String get validationPasswordMismatch => 'Passwords don\'t match.';

  @override
  String get demoEnter => 'Explore in demo mode';

  @override
  String get demoLeave => 'Leave demo mode';

  @override
  String get demoUser => 'Guest';

  @override
  String get demoBadge => 'Demo mode';

  @override
  String get homeGreeting => 'Hello';

  @override
  String get homeSubtitle => 'Let\'s get stronger!';

  @override
  String get homeWeek => 'Your week';

  @override
  String get homeNoSessions => 'No workouts recorded this week';

  @override
  String get homeSuggestion => 'Today\'s suggestion';

  @override
  String get homeQuickAccess => 'Quick access';

  @override
  String get homeViewExercise => 'View exercise';

  @override
  String get statWorkouts => 'Workouts';

  @override
  String get statCalories => 'Calories (est.)';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoryStrength => 'Strength';

  @override
  String get categoryCardio => 'Cardio';

  @override
  String get categoryYoga => 'Yoga';

  @override
  String get categoryStretching => 'Stretching';

  @override
  String get categoryAll => 'All';

  @override
  String get popularTitle => 'Popular exercises';

  @override
  String get exercisesTitle => 'Exercises';

  @override
  String get exercisesSearch => 'Search exercises';

  @override
  String get exercisesEmpty => 'No exercises found';

  @override
  String get exercisesEmptyHint => 'Try another word or category.';

  @override
  String get exercisesClear => 'Clear filters';

  @override
  String get detailsMuscles => 'Target muscles';

  @override
  String get demoCorrect => 'Correct';

  @override
  String get demoMistake => 'Mistake';

  @override
  String get demoPlay => 'Play the demonstration';

  @override
  String get demoPause => 'Pause';

  @override
  String get demoLabel => 'Animated demonstration of the exercise';

  @override
  String get guideMistake => 'Avoid this';

  @override
  String get guideBreath => 'Breathing';

  @override
  String get guideAdapt => 'At your level';

  @override
  String get guideEasier => 'Easier';

  @override
  String get guideHarder => 'Harder';

  @override
  String get detailsHowTo => 'How to do it';

  @override
  String get detailsVolume => 'Volume';

  @override
  String get detailsDuration => 'Duration';

  @override
  String get detailsStart => 'Start exercise';

  @override
  String get detailsDisclaimer =>
      'For information only. This is not medical advice.';

  @override
  String get difficultyBeginner => 'Beginner';

  @override
  String get difficultyIntermediate => 'Intermediate';

  @override
  String get difficultyAdvanced => 'Advanced';

  @override
  String get progressWeek => 'Week';

  @override
  String get progressMonth => 'Month';

  @override
  String get progressYear => 'Year';

  @override
  String get progressEmpty => 'No workouts in this period';

  @override
  String get progressEmptyHint => 'Finish a workout to see it here.';

  @override
  String get progressExplore => 'Browse exercises';

  @override
  String get homeKeepGoing => 'Keep going, you\'re on track!';

  @override
  String get homeGoalReached => 'Weekly goal reached!';

  @override
  String get workoutGetReady => 'Get ready';

  @override
  String get workoutRest => 'Rest';

  @override
  String get workoutHold => 'Hold!';

  @override
  String get workoutReps => 'reps';

  @override
  String get workoutPaused => 'Paused';

  @override
  String get workoutPause => 'Pause';

  @override
  String get workoutResume => 'Resume';

  @override
  String get workoutSetDone => 'Set done';

  @override
  String get workoutSkipRest => 'Skip';

  @override
  String get workoutSkipExercise => 'Next exercise';

  @override
  String get workoutStop => 'Finish';

  @override
  String get workoutContinue => 'Keep going';

  @override
  String get workoutStopTitle => 'Finish the workout?';

  @override
  String get workoutStopSaved => 'The sets you\'ve done will be saved.';

  @override
  String get workoutStopNothing =>
      'No set is done yet, so nothing will be saved.';

  @override
  String get errorWorkoutNotFound => 'This workout can\'t be found.';

  @override
  String get errorLoadWorkouts =>
      'Couldn\'t load your workouts. Please try again.';

  @override
  String get summaryCongrats => 'Workout complete!';

  @override
  String get summaryDuration => 'Duration';

  @override
  String get summarySaving => 'Saving…';

  @override
  String get summarySaved => 'Workout saved';

  @override
  String get summarySaveFailed => 'Saving failed.';

  @override
  String get summaryViewProgress => 'View progress';

  @override
  String get summaryCaloriesHint =>
      'Calories are estimated from the duration, exercise type and your weight (70 kg by default).';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionMore => 'More options';

  @override
  String get goalsAdd => 'New goal';

  @override
  String get goalsEmpty => 'No goals yet';

  @override
  String get goalsEmptyHint => 'Set a target and track your progress.';

  @override
  String get goalsCompleted => 'Achieved';

  @override
  String get goalEdit => 'Edit goal';

  @override
  String get goalSaved => 'Goal saved.';

  @override
  String get goalDeleted => 'Goal deleted.';

  @override
  String get goalDeleteTitle => 'Delete this goal?';

  @override
  String get goalDone => 'Goal achieved';

  @override
  String get goalUpdateWeight => 'Update my weight';

  @override
  String get goalAutomaticHint =>
      'Progress is calculated automatically from workouts done after you create the goal.';

  @override
  String get goalTypeWeight => 'Weight';

  @override
  String get goalTypeWorkouts => 'Number of workouts';

  @override
  String get goalTypeMinutes => 'Active minutes';

  @override
  String get fieldGoalType => 'Goal type';

  @override
  String get fieldCurrentWeight => 'Current weight (kg)';

  @override
  String get fieldTargetWeight => 'Target weight (kg)';

  @override
  String get fieldTargetWorkouts => 'Workouts to do';

  @override
  String get fieldTargetMinutes => 'Minutes to reach';

  @override
  String get fieldDeadline => 'Deadline';

  @override
  String get validationPositiveInteger => 'Enter a positive whole number.';

  @override
  String get validationGoalSame => 'The target weight must be different.';

  @override
  String get validationGoalTooLow =>
      'This weight is too low for your height. Talk to a health professional.';

  @override
  String get validationDeadline => 'Choose an upcoming date.';

  @override
  String get errorLoadGoals => 'Couldn\'t load your goals. Please try again.';

  @override
  String get errorGoalNotFound => 'This goal can\'t be found.';

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get mealSnack => 'Snack';

  @override
  String get nutritionToday => 'Today';

  @override
  String get nutritionPreviousDay => 'Previous day';

  @override
  String get nutritionNextDay => 'Next day';

  @override
  String get nutritionAdd => 'Add food';

  @override
  String get nutritionEdit => 'Edit food';

  @override
  String get nutritionEmpty => 'No meals on this day';

  @override
  String get nutritionEmptyHint => 'Add what you ate to track your calories.';

  @override
  String get nutritionTotal => 'Daily total';

  @override
  String get nutritionSaved => 'Food saved.';

  @override
  String get nutritionDeleted => 'Food deleted.';

  @override
  String get nutritionDeleteTitle => 'Delete this food?';

  @override
  String get nutritionCaloriesHint =>
      'Enter the calories for the whole amount you ate.';

  @override
  String get fieldMeal => 'Meal';

  @override
  String get fieldFood => 'Food';

  @override
  String get fieldCalories => 'Calories (kcal)';

  @override
  String get fieldQuantity => 'Servings';

  @override
  String get validationFoodRequired => 'Food is required.';

  @override
  String get validationFoodTooLong => '80 characters maximum.';

  @override
  String get validationCalories => 'Between 1 and 10,000 kcal.';

  @override
  String get validationQuantity => 'Enter a positive amount.';

  @override
  String get errorLoadNutrition =>
      'Couldn\'t load your meals. Please try again.';

  @override
  String get errorEntryNotFound => 'This food can\'t be found.';

  @override
  String get progressMinutes => 'Minutes';

  @override
  String get progressCalories => 'Calories (est.)';

  @override
  String get progressHistory => 'History';

  @override
  String get lessThanOneMinute => 'Less than a minute';

  @override
  String get actionEnable => 'Turn on';

  @override
  String get notificationsReadAll => 'Mark all as read';

  @override
  String get notificationsEmpty => 'No notifications';

  @override
  String get notificationsEmptyHint =>
      'Finish a workout or reach a goal and it will show up here.';

  @override
  String get notificationsOffHint => 'Notifications are off on this phone.';

  @override
  String get notificationsDenied =>
      'Your phone is blocking notifications. Allow FitLife in its settings.';

  @override
  String get notificationDeleted => 'Notification deleted.';

  @override
  String get notificationDuringWorkout => 'Finish your workout first.';

  @override
  String get notificationWorkoutTitle => 'Workout saved';

  @override
  String get notificationGoalTitle => 'Goal reached!';

  @override
  String get notificationChannel => 'Workouts and goals';

  @override
  String get errorLoadNotifications => 'Couldn\'t load your notifications.';

  @override
  String get adLabel => 'Advertisement';

  @override
  String get voiceTurnOn => 'Turn on voice guidance';

  @override
  String get voiceTurnOff => 'Turn off voice guidance';

  @override
  String get voiceUnavailable =>
      'Voice guidance is unavailable. Install the voice in your phone settings, under Text-to-speech.';

  @override
  String get voiceFinished => 'Workout complete. Well done!';

  @override
  String get actionChoose => 'Choose';

  @override
  String get foodSearchTitle => 'Search for a food';

  @override
  String get foodSearchHint => 'Yogurt, rice, apple…';

  @override
  String get foodSearchTooShort => 'Enter at least 2 letters.';

  @override
  String get foodSearchEmpty => 'No food found';

  @override
  String get foodSearchEmptyHint =>
      'Try a simpler word, or enter the food yourself.';

  @override
  String get foodSource =>
      'Data: Open Food Facts, ODbL licence. Values entered by its contributors.';

  @override
  String get foodCommon => 'Common foods, average values';

  @override
  String get foodOfflineResults => 'Here are our common foods.';

  @override
  String get foodErrorOffline => 'No internet connection.';

  @override
  String get foodErrorTimeout => 'The service is taking too long to respond.';

  @override
  String get foodErrorBusy => 'Too many searches. Wait a minute.';

  @override
  String get foodErrorUnavailable => 'The service is unavailable right now.';

  @override
  String get fieldGrams => 'Amount (g or ml)';

  @override
  String get validationGrams => 'Between 1 and 5,000.';

  @override
  String get activeWorkoutTitle => 'Active workout';

  @override
  String get summaryTitle => 'Workout summary';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsNotificationsHint => 'Saved workouts and goals reached';

  @override
  String get settingsNotificationsUnavailable => 'Not available on this device';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsDataLocal => 'Stored on this device';

  @override
  String get settingsFirebaseReady => 'Firebase is set up';

  @override
  String get settingsFirebaseMissing => 'Firebase isn\'t set up';

  @override
  String get settingsDataCloud => 'Synced with your account';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get actionSave => 'Save';

  @override
  String get errorOffline => 'No connection. Check your network and try again.';

  @override
  String get errorPermission => 'Access denied. Sign out, then sign in again.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get errorLoadProfile =>
      'Couldn\'t load your profile. Please try again.';

  @override
  String get savedOffline =>
      'Saved on this device. It will sync when you\'re back online.';

  @override
  String get authInvalidCredentials => 'Incorrect email or password.';

  @override
  String get authEmailInUse => 'An account already exists with this email.';

  @override
  String get authAccountDisabled => 'This account is disabled.';

  @override
  String get authOtherMethod => 'This email uses another sign-in method.';

  @override
  String get authTooManyRequests => 'Too many attempts. Wait a few minutes.';

  @override
  String get authGoogleNotConfigured => 'Google sign-in isn\'t set up yet.';

  @override
  String get authNotConfigured => 'Sign-in isn\'t set up. Use demo mode.';

  @override
  String get forgotSent =>
      'If an account exists for this email, you\'ll receive a link.';

  @override
  String get validationNameTooLong => '40 characters maximum.';

  @override
  String get validationHeight => 'Between 50 and 260 cm.';

  @override
  String get validationWeight => 'Between 20 and 400 kg.';

  @override
  String get fieldHeight => 'Height (cm)';

  @override
  String get fieldWeight => 'Weight (kg)';

  @override
  String get profileHeight => 'Height';

  @override
  String get profileWeight => 'Weight';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String get settingsSaveError => 'The setting couldn\'t be saved.';

  @override
  String get muscleChest => 'Chest';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleShoulders => 'Shoulders';

  @override
  String get muscleCore => 'Core';

  @override
  String get muscleQuads => 'Quads';

  @override
  String get muscleGlutes => 'Glutes';

  @override
  String get muscleHamstrings => 'Hamstrings';

  @override
  String get muscleCalves => 'Calves';

  @override
  String get muscleBack => 'Back';

  @override
  String get muscleFullBody => 'Full body';

  @override
  String get exercisePushUps => 'Push-ups';

  @override
  String get exercisePushUpsDesc =>
      'Place your hands under your shoulders and keep a straight line from head to heels. Lower your chest close to the floor, then push up without arching your back.';

  @override
  String get exerciseSquats => 'Squats';

  @override
  String get exerciseSquatsDesc =>
      'Stand with feet shoulder-width apart and back straight. Push your hips back, bend your knees, then drive up through your heels.';

  @override
  String get exercisePlank => 'Plank';

  @override
  String get exercisePlankDesc =>
      'Rest on your forearms and toes. Keep your hips level, brace your abs and breathe steadily.';

  @override
  String get exerciseLunges => 'Lunges';

  @override
  String get exerciseLungesDesc =>
      'Take a long step forward and lower until both knees are bent. Push back up, then switch legs.';

  @override
  String get exerciseJumpingJacks => 'Jumping jacks';

  @override
  String get exerciseJumpingJacksDesc =>
      'Jump your feet apart while raising your arms, then return. Land softly.';

  @override
  String get exerciseHighKnees => 'High knees';

  @override
  String get exerciseHighKneesDesc =>
      'Run on the spot, lifting your knees to hip height. Keep your chest up and swing your arms.';

  @override
  String get exerciseBurpees => 'Burpees';

  @override
  String get exerciseBurpeesDesc =>
      'Squat down, place your hands on the floor and kick your feet back. Bring them in, then finish with a jump.';

  @override
  String get exerciseChildsPose => 'Child\'s pose';

  @override
  String get exerciseChildsPoseDesc =>
      'Kneel, sit back on your heels and stretch your arms forward. Relax your back and breathe slowly.';

  @override
  String get exerciseDownwardDog => 'Downward dog';

  @override
  String get exerciseDownwardDogDesc =>
      'From all fours, lift your hips into an inverted V. Lengthen your back and keep your knees soft.';

  @override
  String get exerciseHamstringStretch => 'Hamstring stretch';

  @override
  String get exerciseHamstringStretchDesc =>
      'Sit with one leg straight and lean forward without rounding your back. Hold without bouncing, then switch legs.';

  @override
  String get exerciseShoulderStretch => 'Shoulder stretch';

  @override
  String get exerciseShoulderStretchDesc =>
      'Bring one arm across your chest and hold it with the other. Keep your shoulder down, then switch sides.';

  @override
  String get guidePushUpsSteps =>
      'Set your hands slightly wider than your shoulders, body in one line.\nBend your elbows and lower your chest close to the floor.\nPush through your hands until your arms are straight.';

  @override
  String get guidePushUpsMistake =>
      'Letting your hips sag and your lower back arch.';

  @override
  String get guidePushUpsEasier =>
      'Rest your knees on the floor, or push against a wall.';

  @override
  String get guidePushUpsHarder =>
      'Take three seconds to go down, or raise your feet.';

  @override
  String get guidePushUpsBreath =>
      'Breathe in on the way down, out as you push.';

  @override
  String get guideSquatsSteps =>
      'Stand tall with your feet shoulder-width apart.\nPush your hips back and bend your knees.\nStand up by pressing through your heels.';

  @override
  String get guideSquatsMistake => 'Lifting your heels and rounding your back.';

  @override
  String get guideSquatsEasier => 'Sit down on a chair, then stand back up.';

  @override
  String get guideSquatsHarder =>
      'Hold for two seconds at the bottom before standing up.';

  @override
  String get guideSquatsBreath =>
      'Breathe in on the way down, out on the way up.';

  @override
  String get guidePlankSteps =>
      'Place your forearms on the floor, elbows under your shoulders.\nLift your knees and bring your whole body into line.\nBrace your stomach and hold.';

  @override
  String get guidePlankMistake =>
      'Raising your hips too high, or letting them drop.';

  @override
  String get guidePlankEasier => 'Keep your knees on the floor.';

  @override
  String get guidePlankHarder =>
      'Lift one foot a few centimetres, then the other.';

  @override
  String get guidePlankBreath => 'Breathe slowly and never hold your breath.';

  @override
  String get guideLungesSteps =>
      'Stand tall and look straight ahead.\nTake a long step forward and bend both knees.\nPush off your front foot to come back, then switch legs.';

  @override
  String get guideLungesMistake =>
      'Leaning forward and lifting your front heel.';

  @override
  String get guideLungesEasier =>
      'Hold on to a wall and do not go down as far.';

  @override
  String get guideLungesHarder => 'Walk forward from one lunge to the next.';

  @override
  String get guideLungesBreath =>
      'Breathe in on the way down, out as you come back.';

  @override
  String get guideJumpingJacksSteps =>
      'Stand with your feet together, arms by your sides.\nJump your feet apart and raise your arms.\nJump again to return to the start.';

  @override
  String get guideJumpingJacksMistake =>
      'Raising your arms only halfway and landing heavily.';

  @override
  String get guideJumpingJacksEasier =>
      'Step out one foot at a time, without jumping.';

  @override
  String get guideJumpingJacksHarder => 'Speed up, or bend your knees more.';

  @override
  String get guideJumpingJacksBreath =>
      'Breathe steadily, in time with your jumps.';

  @override
  String get guideHighKneesSteps =>
      'Stand tall and brace your stomach.\nLift one knee to hip height.\nSwitch legs in rhythm, moving your arms too.';

  @override
  String get guideHighKneesMistake =>
      'Leaning back and barely lifting your knees.';

  @override
  String get guideHighKneesEasier => 'March on the spot, lifting your knees.';

  @override
  String get guideHighKneesHarder =>
      'Go faster for ten seconds, then slow down.';

  @override
  String get guideHighKneesBreath =>
      'Take short, quick breaths and never hold them.';

  @override
  String get guideBurpeesSteps =>
      'Squat down and put your hands on the floor.\nKick your feet back, then bring them in again.\nStand up and jump with your arms overhead.';

  @override
  String get guideBurpeesMistake =>
      'Letting your hips sag when your feet go back.';

  @override
  String get guideBurpeesEasier =>
      'Step back one foot at a time and skip the jump.';

  @override
  String get guideBurpeesHarder =>
      'Add a push-up before bringing your feet in.';

  @override
  String get guideBurpeesBreath =>
      'Breathe in on the way down, out as you jump.';

  @override
  String get guideChildsPoseSteps =>
      'Kneel and sit back on your heels.\nFold forward and stretch your arms in front of you.\nRest your forehead down and relax your back.';

  @override
  String get guideChildsPoseMistake =>
      'Lifting your hips off your heels and tensing your shoulders.';

  @override
  String get guideChildsPoseEasier =>
      'Slide a cushion under your hips or forehead.';

  @override
  String get guideChildsPoseHarder =>
      'Walk your hands to one side, then the other.';

  @override
  String get guideChildsPoseBreath => 'Take slow, deep breaths.';

  @override
  String get guideDownwardDogSteps =>
      'Start on all fours, hands just in front of your shoulders.\nLift your hips and lengthen your back.\nBring your heels towards the floor without forcing.';

  @override
  String get guideDownwardDogMistake => 'Rounding your back and looking ahead.';

  @override
  String get guideDownwardDogEasier =>
      'Keep your knees bent and your heels up.';

  @override
  String get guideDownwardDogHarder =>
      'Raise one straight leg, then the other.';

  @override
  String get guideDownwardDogBreath => 'Breathe slowly through your nose.';

  @override
  String get guideHamstringStretchSteps =>
      'Sit with one leg straight and the other bent.\nLean forward from your hips, keeping your back long.\nHold without bouncing, then switch legs.';

  @override
  String get guideHamstringStretchMistake =>
      'Rounding your back to reach your toes.';

  @override
  String get guideHamstringStretchEasier =>
      'Bend your knee a little, or loop a towel around your foot.';

  @override
  String get guideHamstringStretchHarder =>
      'Lean in slightly further with each breath out.';

  @override
  String get guideHamstringStretchBreath =>
      'Breathe out gently as you lean forward.';

  @override
  String get guideShoulderStretchSteps =>
      'Stand and bring one arm across your chest.\nDraw it closer with your other arm and hold.\nRelease, then switch sides.';

  @override
  String get guideShoulderStretchMistake =>
      'Raising your shoulders towards your ears.';

  @override
  String get guideShoulderStretchEasier =>
      'Pull more gently, or keep your elbow bent.';

  @override
  String get guideShoulderStretchHarder =>
      'Hold for fifteen more seconds on each side.';

  @override
  String get guideShoulderStretchBreath =>
      'Breathe calmly and let your shoulders drop.';

  @override
  String unitCm(double value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString cm';
  }

  @override
  String unitKg(double value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString kg';
  }

  @override
  String homeGreetingName(String name) {
    return 'Hello, $name';
  }

  @override
  String homeWeekProgress(int done, int goal) {
    final intl.NumberFormat doneNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String doneString = doneNumberFormat.format(done);
    final intl.NumberFormat goalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String goalString = goalNumberFormat.format(goal);

    return '$doneString / $goalString workouts';
  }

  @override
  String unitKcal(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString kcal';
  }

  @override
  String workoutSetOf(int current, int total) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Set $currentString/$totalString';
  }

  @override
  String workoutExerciseOf(int current, int total) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Exercise $currentString/$totalString';
  }

  @override
  String workoutSetsDone(int done, int total) {
    final intl.NumberFormat doneNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String doneString = doneNumberFormat.format(done);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$doneString/$totalString sets done';
  }

  @override
  String summaryExercises(int done, int total) {
    final intl.NumberFormat doneNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String doneString = doneNumberFormat.format(done);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Exercises completed: $doneString/$totalString';
  }

  @override
  String workoutStartAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Start workout ($count exercises)',
      one: 'Start workout',
    );
    return '$_temp0';
  }

  @override
  String goalUntil(String date) {
    return 'Until $date';
  }

  @override
  String goalLate(String date) {
    return 'Overdue: $date';
  }

  @override
  String goalReachWeight(double weight) {
    final intl.NumberFormat weightNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String weightString = weightNumberFormat.format(weight);

    return 'Reach $weightString kg';
  }

  @override
  String goalWeightStatus(double current, double start) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat startNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String startString = startNumberFormat.format(start);

    return '$currentString kg · started at $startString kg';
  }

  @override
  String goalDoWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Do $count workouts',
      one: 'Do 1 workout',
    );
    return '$_temp0';
  }

  @override
  String goalDoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Be active for $count minutes',
      one: 'Be active for 1 minute',
    );
    return '$_temp0';
  }

  @override
  String goalCountStatus(int current, int target) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return '$currentString / $targetString';
  }

  @override
  String nutritionReference(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Indicative average: $countString kcal';
  }

  @override
  String portions(double count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Amount: $countString';
  }

  @override
  String notificationWorkoutBody(String title, String duration, int calories) {
    final intl.NumberFormat caloriesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String caloriesString = caloriesNumberFormat.format(calories);

    return '$title · $duration · $caloriesString kcal';
  }

  @override
  String voiceRest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rest, $count seconds.',
      one: 'Rest, $count second.',
    );
    return '$_temp0';
  }

  @override
  String voiceNext(String name) {
    return 'Next exercise: $name.';
  }

  @override
  String voiceHold(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hold for $count seconds.',
      one: 'Hold for $count second.',
    );
    return '$_temp0';
  }

  @override
  String voiceReps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Let\'s go: $count reps.',
      one: 'Let\'s go: $count rep.',
    );
    return '$_temp0';
  }

  @override
  String unitGrams(double value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString g';
  }

  @override
  String foodPer100g(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString kcal per 100 g';
  }

  @override
  String unitMinutes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString min';
  }

  @override
  String volumeReps(int sets, int reps) {
    final intl.NumberFormat setsNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String setsString = setsNumberFormat.format(sets);
    final intl.NumberFormat repsNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String repsString = repsNumberFormat.format(reps);

    return '$setsString × $repsString reps';
  }

  @override
  String volumeHold(int sets, int seconds) {
    final intl.NumberFormat setsNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String setsString = setsNumberFormat.format(sets);
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return '$setsString × $secondsString s';
  }

  @override
  String percentValue(double value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString';
  }

  @override
  String exercisesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '$count exercise',
      zero: 'No exercises',
    );
    return '$_temp0';
  }
}
