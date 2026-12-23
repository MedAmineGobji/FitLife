import 'dart:io';

import 'package:fitlife/app.dart';
import 'package:fitlife/core/config/ad_config.dart';
import 'package:fitlife/core/routing/app_routes.dart';
import 'package:fitlife/data/data_source.dart';
import 'package:fitlife/data/services/ad_service.dart';
import 'package:fitlife/features/ads/ad_banner.dart';
import 'package:fitlife/features/home/screens/home_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAds implements AdService {
  bool available = true;
  int banners = 0;
  int disposed = 0;
  int prepared = 0;
  int shown = 0;

  @override
  Future<LoadedBanner?> loadBanner(int width) async {
    banners++;
    if (!available) return null;
    return LoadedBanner(
      child: const ColoredBox(color: Color(0xFF888888)),
      size: Size(width.toDouble(), 60),
      dispose: () => disposed++,
    );
  }

  @override
  Future<void> prepareInterstitial() async => prepared++;

  @override
  Future<bool> showInterstitial() async {
    if (available) shown++;
    return available;
  }
}

void main() {
  late FakeAds ads;
  setUp(() => ads = FakeAds());

  Future<void> open(WidgetTester tester, String route) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({
      'preferredLanguage': 'fr',
      'notificationsEnabled': false,
    });
    tester.view
      ..physicalSize = const Size(1080, 2700)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      FitLifeApp(
        preferences: preferences,
        data: AppData(local: DataSource.local(preferences)),
        ads: ads,
        initialRoute: route,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> step(WidgetTester tester, [int times = 3]) async {
    for (var i = 0; i < times; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> finishWorkout(WidgetTester tester) async {
    await tester.tap(find.text("Voir l'exercice"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Démarrer l'exercice"));
    await step(tester);
    await tester.tap(find.text('Passer'));
    await step(tester);
    await tester.tap(find.text('Série terminée'));
    await step(tester);
    expect(ads.shown, lessThanOrEqualTo(1));
    await tester.tap(find.text('Terminer'));
    await step(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Terminer').last);
    await step(tester);
    await tester.tap(find.text("Retour à l'accueil"));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  }

  test('uniquement des identifiants de test Google', () {
    const publisher = 'ca-app-pub-3940256099942544';
    expect({
      AdConfig.androidBanner,
      AdConfig.iosBanner,
      AdConfig.androidInterstitial,
      AdConfig.iosInterstitial,
    }, everyElement(startsWith('$publisher/')));

    final files = [
      File('android/app/src/main/AndroidManifest.xml'),
      File('ios/Runner/Info.plist'),
      ...Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart')),
    ];
    final found = [
      for (final file in files)
        for (final match in RegExp(
          r'ca-app-pub-\d+',
        ).allMatches(file.readAsStringSync()))
          match[0],
    ];
    expect(found, hasLength(greaterThanOrEqualTo(6)));
    expect(found, everyElement(publisher));
  });

  testWidgets('bannière : chargée seulement quand l’onglet est visible', (
    tester,
  ) async {
    await open(tester, AppRoutes.home);
    expect(ads.banners, 0);
    await tester.tap(find.text('Entraînements'));
    await tester.pumpAndSettle();
    expect(ads.banners, 1);
    expect(find.text('Publicité'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(ads.disposed, 1);
  });

  testWidgets('bannière indisponible : aucun espace vide', (tester) async {
    ads.available = false;
    await open(tester, AppRoutes.workouts);
    expect(ads.banners, 1);
    expect(find.text('Publicité'), findsNothing);
    expect(tester.getSize(find.byType(AdBanner)).height, 0);
  });

  testWidgets('interstitielle : toutes les trois séances, puis repart à zéro', (
    tester,
  ) async {
    await open(tester, AppRoutes.home);
    await finishWorkout(tester);
    await finishWorkout(tester);
    expect((ads.prepared, ads.shown), (0, 0));
    ads.available = false;
    await finishWorkout(tester);
    expect((ads.prepared, ads.shown), (1, 0), reason: 'pas prête : reportée');
    ads.available = true;
    await finishWorkout(tester);
    expect((ads.prepared, ads.shown), (2, 1));
    await finishWorkout(tester);
    expect(ads.shown, 1);
  });
}
