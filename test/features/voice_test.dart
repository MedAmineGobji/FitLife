import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:fitlife/app.dart';
import 'package:fitlife/core/routing/app_routes.dart';
import 'package:fitlife/data/data_source.dart';
import 'package:fitlife/data/models/exercise.dart';
import 'package:fitlife/data/services/voice_service.dart';
import 'package:fitlife/features/workouts/providers/workout_session.dart';
import 'package:fitlife/features/workouts/voice/workout_coach.dart';
import 'package:fitlife/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeVoice implements VoiceService {
  Set<String> languages = {'fr', 'en', 'ar'};
  final said = <String>[];
  int stops = 0;
  final broken = StreamController<void>.broadcast();

  @override
  Stream<void> get failures => broken.stream;

  @override
  Future<bool> prepare(String language) async => languages.contains(language);
  @override
  Future<void> speak(String text) async => said.add(text);
  @override
  Future<void> stop() async => stops++;
}

Exercise _exercise(String id, String name, {int? reps, int? hold}) => Exercise(
  id: id,
  nameKey: name,
  descriptionKey: '${name}Desc',
  category: ExerciseCategory.strength,
  muscleGroups: const [MuscleGroup.core],
  difficulty: Difficulty.beginner,
  durationMinutes: 5,
  defaultSets: 2,
  defaultReps: reps,
  holdSeconds: hold,
);

void main() {
  test('déroulé complet : consignes, étapes une seule fois, décomptes', () {
    final l10n = lookupAppLocalizations(const Locale('fr'));
    fakeAsync((async) {
      withClock(async.getClock(DateTime(2026)), () {
        final session = WorkoutSession([
          _exercise('squats', 'exerciseSquats', reps: 15),
          _exercise('plank', 'exercisePlank', hold: 20),
        ]);
        final coach = WorkoutCoach(session);
        final said = <String>[];
        void talk() {
          if (coach.next(l10n) case final text?) said.add(text);
        }

        session.addListener(talk);
        talk();
        async.elapse(const Duration(seconds: 6));
        expect(said, [
          'Préparez-vous. Squats.',
          '3',
          '2',
          '1',
          startsWith("C'est parti : 15 répétitions. Debout, pieds"),
        ]);
        said.clear();
        async.elapse(const Duration(seconds: 30));
        expect(said, isEmpty, reason: 'pas de décompte pour des répétitions');

        session.next();
        expect(said, ['Repos, 30 secondes.']);
        session.next();
        expect(said.last, "C'est parti : 15 répétitions.");
        session.next();
        expect(said.last, 'Repos, 30 secondes. Prochain exercice : Planche.');
        session.next();
        expect(said.last, startsWith('Tenez 20 secondes. Avant-bras au sol'));

        said.clear();
        session.togglePause();
        async.elapse(const Duration(seconds: 60));
        expect(said, isEmpty, reason: 'silence en pause');
        session.togglePause();
        async.elapse(const Duration(seconds: 21));
        expect(said, ['3', '2', '1', 'Repos, 30 secondes.']);
        session.finish();
        expect(said.last, 'Séance terminée. Bravo !');
        session.dispose();
      });
    });
  });

  late FakeVoice voice;
  setUp(() => voice = FakeVoice());

  Future<void> step(WidgetTester tester, [int times = 4]) async {
    for (var i = 0; i < times; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  Future<void> start(WidgetTester tester, {String language = 'fr'}) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({'preferredLanguage': language});
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      FitLifeApp(
        preferences: preferences,
        data: AppData(local: DataSource.local(preferences)),
        voice: voice,
        initialRoute: AppRoutes.workouts,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(language == 'fr' ? 'Squats' : 'القرفصاء'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(language == 'fr' ? "Démarrer l'exercice" : 'ابدأ التمرين'),
    );
    await step(tester);
  }

  testWidgets('parle, se coupe, reste coupé, puis se rallume', (tester) async {
    await start(tester);
    expect(voice.said, ['Préparez-vous. Squats.']);
    await tester.tap(find.byTooltip('Couper le guide vocal'));
    await step(tester);
    expect(voice.stops, 1);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('voiceEnabled'), isFalse);
    voice.said.clear();
    await tester.tap(find.text('Passer'));
    await step(tester);
    expect(voice.said, isEmpty);

    await tester.tap(find.byTooltip('Activer le guide vocal'));
    await step(tester);
    expect(voice.said.single, startsWith("C'est parti : 15 répétitions."));

    await tester.tap(find.text('Pause'));
    await step(tester);
    expect(voice.stops, 2);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('langue sans voix : séance normale et message clair', (
    tester,
  ) async {
    voice.languages = {'fr', 'en'};
    await start(tester, language: 'ar');
    expect(voice.said, isEmpty);
    // Dit dès le départ, puis à nouveau si on insiste.
    expect(find.textContaining('الإرشاد الصوتي غير متاح'), findsOneWidget);
    await tester.tap(find.byTooltip('تشغيل الإرشاد الصوتي'));
    await step(tester);
    expect(find.textContaining('الإرشاد الصوتي غير متاح'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('voix en panne : prévenu une fois, séance normale', (
    tester,
  ) async {
    await start(tester);
    voice.broken.add(null);
    await step(tester);
    expect(find.textContaining('Guide vocal indisponible'), findsOneWidget);
    expect(find.byTooltip('Activer le guide vocal'), findsOneWidget);
    voice.said.clear();
    await tester.tap(find.text('Passer'));
    await step(tester);
    expect(voice.said, isEmpty);
    expect(find.text('répétitions'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('choix de la voix Android', () {
    Map<String, String> v(
      String name,
      String locale, {
      String online = '0',
      String quality = 'normal',
      String features = '',
    }) => {
      'name': name,
      'locale': locale,
      'network_required': online,
      'quality': quality,
      'features': features,
    };
    String? choose(List<Map<String, String>> voices) =>
        chooseVoice(voices, 'fr')?['name'];

    expect(
      choose([
        v('en', 'en-US'),
        v('en ligne', 'fr-FR', online: '1', quality: 'very high'),
        v('basse', 'fr-CA', quality: 'low'),
        v('locale', 'fr-FR', quality: 'high'),
      ]),
      'locale',
    );
    expect(
      choose([
        v('absente', 'fr-FR', features: 'x\tnotInstalled'),
        v('en ligne', 'fr-FR', online: '1'),
      ]),
      'en ligne',
    );
    expect(choose([v('absente', 'fr-FR', features: 'notInstalled')]), isNull);
    expect(choose([v('en', 'en-US')]), isNull);
    expect(chooseVoice(null, 'fr'), isNull);
  });
}
