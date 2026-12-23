import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/routing/app_router.dart';
import 'core/routing/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'data/data_source.dart';
import 'data/repositories/food_repository.dart';
import 'data/services/ad_service.dart';
import 'data/services/coach_service.dart';
import 'data/services/push_service.dart';
import 'data/services/voice_service.dart';
import 'features/ads/workout_ads.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/widgets/session_navigator.dart';
import 'features/coach/providers/coach_provider.dart';
import 'features/goals/providers/goals_provider.dart';
import 'features/notifications/providers/notification_provider.dart';
import 'features/notifications/widgets/notification_events.dart';
import 'features/nutrition/providers/nutrition_provider.dart';
import 'features/profile/providers/profile_provider.dart';
import 'features/settings/providers/locale_provider.dart';
import 'features/settings/providers/theme_provider.dart';
import 'features/workouts/providers/exercise_provider.dart';
import 'features/workouts/providers/workout_provider.dart';
import 'features/workouts/voice/voice_provider.dart';
import 'l10n/app_localizations.dart';

class FitLifeApp extends StatefulWidget {
  const FitLifeApp({
    super.key,
    required this.preferences,
    required this.data,
    this.foods,
    this.push,
    this.ads,
    this.voice,
    this.coach,
    this.initialRoute = AppRoutes.splash,
  });

  final SharedPreferences preferences;
  final AppData data;
  final FoodRepository? foods;

  /// `null` : pas de notifications sur l'appareil, la liste reste disponible.
  final PushService? push;

  /// `null` : aucune publicité.
  final AdService? ads;

  /// `null` : pas de guide vocal.
  final VoiceService? voice;

  /// `null` : pas de coach IA, ses entrées sont masquées.
  final CoachService? coach;
  final String initialRoute;

  @override
  State<FitLifeApp> createState() => _FitLifeAppState();
}

class _FitLifeAppState extends State<FitLifeApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider.value(value: widget.data),
      Provider(create: (_) => widget.foods ?? FoodRepository()),
      Provider<AdService?>.value(value: widget.ads),
      Provider(create: (_) => WorkoutAds(widget.preferences, widget.ads)),
      ChangeNotifierProvider(
        create: (_) => VoiceProvider(widget.preferences, widget.voice),
      ),
      ChangeNotifierProvider(create: (_) => ThemeProvider(widget.preferences)),
      ChangeNotifierProvider(create: (_) => LocaleProvider(widget.preferences)),
      ChangeNotifierProvider(create: (_) => AuthProvider(widget.data)),
      ChangeNotifierProxyProvider<AuthProvider, ExerciseProvider>(
        create: (_) => ExerciseProvider(widget.data.local.exercises)..load(),
        update: (_, auth, exercises) => exercises!..follow(auth.data.exercises),
      ),
      ChangeNotifierProxyProvider<AuthProvider, WorkoutProvider>(
        create: (_) => WorkoutProvider(),
        update: (_, auth, workouts) => workouts!..follow(auth),
      ),
      ChangeNotifierProxyProvider2<
        AuthProvider,
        WorkoutProvider,
        GoalsProvider
      >(
        // Actif dès le lancement : une séance fait avancer les objectifs
        // même si leur écran n'est pas ouvert.
        lazy: false,
        create: (_) => GoalsProvider(),
        update: (_, auth, workouts, goals) => goals!..follow(auth, workouts),
      ),
      ChangeNotifierProxyProvider<AuthProvider, NutritionProvider>(
        create: (_) => NutritionProvider(),
        update: (_, auth, nutrition) => nutrition!..follow(auth),
      ),
      ChangeNotifierProxyProvider<AuthProvider, NotificationProvider>(
        // Actif dès le lancement : une notification a pu ouvrir l'application.
        lazy: false,
        create: (_) => NotificationProvider(widget.preferences, widget.push),
        update: (_, auth, notifications) => notifications!..follow(auth),
      ),
      ChangeNotifierProxyProvider<AuthProvider, CoachProvider>(
        create: (_) => CoachProvider(widget.preferences, widget.coach),
        update: (_, auth, coach) => coach!..follow(auth),
      ),
      ChangeNotifierProxyProvider<AuthProvider, ProfileProvider>(
        create: (_) => ProfileProvider(),
        update: (_, auth, profile) => profile!..follow(auth),
      ),
    ],
    child: Consumer2<ThemeProvider, LocaleProvider>(
      builder: (context, theme, locale, _) => MaterialApp(
        title: 'FitLife',
        navigatorKey: _navigatorKey,
        builder: (_, child) => SessionNavigator(
          navigatorKey: _navigatorKey,
          child: NotificationEvents(child: child!),
        ),
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: theme.mode,
        locale: locale.locale,
        localeListResolutionCallback: LocaleProvider.resolve,
        supportedLocales: AppLocalizations.supportedLocales,
        // Pas `AppLocalizations.localizationsDelegates` : selon la version de
        // Flutter, cette liste vise l'ancien Material et plante en français
        // et en arabe.
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        initialRoute: widget.initialRoute,
        // Une seule route au démarrage, sans empiler « / » dessous.
        onGenerateInitialRoutes: (name) => [
          AppRouter.root(RouteSettings(name: name)),
        ],
        onGenerateRoute: AppRouter.root,
      ),
    ),
  );
}
