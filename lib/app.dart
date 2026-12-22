import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/routing/app_router.dart';
import 'core/routing/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'data/data_source.dart';
import 'features/settings/providers/locale_provider.dart';
import 'features/settings/providers/theme_provider.dart';
import 'features/workouts/providers/exercise_provider.dart';
import 'l10n/app_localizations.dart';

class FitLifeApp extends StatelessWidget {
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
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider.value(value: data),
      ChangeNotifierProvider(create: (_) => ThemeProvider(preferences)),
      ChangeNotifierProvider(create: (_) => LocaleProvider(preferences)),
      ChangeNotifierProvider(
        create: (_) => ExerciseProvider(data.local.exercises)..load(),
      ),
    ],
    child: Consumer2<ThemeProvider, LocaleProvider>(
      builder: (context, theme, locale, _) => MaterialApp(
        title: 'FitLife',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: theme.mode,
        locale: locale.locale,
        localeListResolutionCallback: LocaleProvider.resolve,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        initialRoute: initialRoute,
        // Une seule route au démarrage, sans empiler « / » dessous.
        onGenerateInitialRoutes: (name) => [
          AppRouter.root(RouteSettings(name: name)),
        ],
        onGenerateRoute: AppRouter.root,
      ),
    ),
  );
}
