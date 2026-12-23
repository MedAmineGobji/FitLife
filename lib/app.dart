import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/routing/app_router.dart';
import 'core/routing/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'data/data_source.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/widgets/session_navigator.dart';
import 'features/profile/providers/profile_provider.dart';
import 'features/settings/providers/locale_provider.dart';
import 'features/settings/providers/theme_provider.dart';
import 'features/workouts/providers/exercise_provider.dart';
import 'features/workouts/providers/workout_provider.dart';
import 'l10n/app_localizations.dart';

class FitLifeApp extends StatefulWidget {
  const FitLifeApp({
    super.key,
    required this.preferences,
    required this.data,
    this.initialRoute = AppRoutes.splash,
  });

  final SharedPreferences preferences;
  final AppData data;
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
      ChangeNotifierProxyProvider<AuthProvider, ProfileProvider>(
        create: (_) => ProfileProvider(),
        update: (_, auth, profile) => profile!..follow(auth),
      ),
    ],
    child: Consumer2<ThemeProvider, LocaleProvider>(
      builder: (context, theme, locale, _) => MaterialApp(
        title: 'FitLife',
        navigatorKey: _navigatorKey,
        builder: (_, child) =>
            SessionNavigator(navigatorKey: _navigatorKey, child: child!),
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: theme.mode,
        locale: locale.locale,
        localeListResolutionCallback: LocaleProvider.resolve,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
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
