import 'dart:convert';
import 'dart:io';

import 'package:fitlife/app.dart';
import 'package:fitlife/core/routing/app_routes.dart';
import 'package:fitlife/data/data_source.dart';
import 'package:fitlife/features/workouts/demo/demo_figure.dart';
import 'package:fitlife/features/workouts/demo/exercise_demos.dart';
import 'package:fitlife/features/workouts/demo/exercise_guides.dart';
import 'package:fitlife/features/workouts/demo/figure_painter.dart';
import 'package:fitlife/features/workouts/demo/pose.dart';
import 'package:fitlife/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final ids = [
    for (final item in jsonDecode(
      File('assets/seed/exercises.json').readAsStringSync(),
    ) as List)
      (item as Map)['id'] as String,
  ];

  test('chaque exercice a sa démonstration et son guide complet', () {
    expect(exerciseDemos.keys, unorderedEquals(ids));
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final id in ids) {
        final guide = l10n.exerciseGuide(id)!;
        expect(guide.steps, hasLength(3), reason: '$locale $id');
        expect([
          ...guide.steps,
          guide.mistake,
          guide.easier,
          guide.harder,
          guide.breath,
        ], everyElement(isNotEmpty));
      }
      expect(l10n.exerciseGuide('inconnu'), isNull);
    }
  });

  test('mouvements : en boucle, dans le cadre, étapes valides', () {
    for (final MapEntry(key: id, value: demo) in exerciseDemos.entries) {
      for (final motion in [demo.correct, demo.mistake]) {
        final (first, last) = (motion.frames.first, motion.frames.last);
        expect(last.pose.hip, first.pose.hip, reason: id);
        expect(last.pose.hand, first.pose.hand, reason: id);
        for (var time = 0.0; time < motion.seconds; time += 0.05) {
          final now = motion.at(time);
          expect(now.step, inInclusiveRange(0, 2), reason: id);
          final Pose(:hip, :chest, :head, :hand, :foot, :farHand, :farFoot) =
              now.pose;
          for (final point in [
            hip,
            chest,
            head,
            hand,
            foot,
            farHand,
            farFoot,
          ]) {
            expect(point.dx, inInclusiveRange(5, 235), reason: '$id $time');
            expect(
              point.dy - now.lift,
              inInclusiveRange(demo.top, Pose.floor),
              reason: '$id $time',
            );
          }
        }
      }
      // Le bon geste montre les trois consignes.
      expect(
        {for (final frame in demo.correct.frames) frame.step},
        {0, 1, 2},
        reason: id,
      );
    }
  });

  Future<void> open(WidgetTester tester) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({'preferredLanguage': 'fr'});
    tester.view
      ..physicalSize = const Size(1080, 4200)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      FitLifeApp(
        preferences: preferences,
        data: AppData(local: DataSource.local(preferences)),
        initialRoute: AppRoutes.workouts,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Squats'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Offset hip(WidgetTester tester) => tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((widget) => widget.painter)
      .whereType<FigurePainter>()
      .first
      .pose
      .hip;

  testWidgets('la démonstration bouge, se met en pause et montre l’erreur', (
    tester,
  ) async {
    await open(tester);
    expect(
      find.text('Debout, pieds à largeur d\'épaules, dos droit.'),
      findsOneWidget,
    );
    expect(find.text('Plus facile'), findsOneWidget);
    expect(find.textContaining('Inspirez en descendant'), findsOneWidget);

    final before = hip(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(hip(tester), isNot(before));

    await tester.tap(find.byTooltip('Mettre en pause'));
    await tester.pump();
    final paused = hip(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(hip(tester), paused);

    await tester.tap(find.text('Erreur'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byTooltip('Mettre en pause'), findsOneWidget);

    // S'arrête seule après quelques répétitions, puis se relance.
    await tester.pumpAndSettle();
    expect(find.byTooltip('Lancer la démonstration'), findsOneWidget);
    await tester.tap(find.byTooltip('Lancer la démonstration'));
    await tester.pump();
    final restarted = hip(tester);
    await tester.pump(const Duration(milliseconds: 1500));
    expect(hip(tester), isNot(restarted));
    await tester.pumpAndSettle();
  });

  testWidgets('animations réduites : ne démarre pas toute seule', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(tester);
    expect(find.byTooltip('Lancer la démonstration'), findsOneWidget);
  });

  testWidgets('pendant la séance : bouge à l’effort, attend au repos', (
    tester,
  ) async {
    await open(tester);
    expect(find.byType(DemoThumbnail, skipOffstage: false), findsWidgets);
    Future<void> step([int times = 4]) async {
      for (var i = 0; i < times; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
    }

    Offset companion() => tester
        .widget<CustomPaint>(
          find.descendant(
            of: find.byType(DemoCompanion),
            matching: find.byType(CustomPaint),
          ),
        )
        .painter
        .let((painter) => (painter! as FigurePainter).pose.hip);

    Future<bool> moves() async {
      final seen = <Offset>{};
      for (var i = 0; i < 8; i++) {
        seen.add(companion());
        await step(1);
      }
      return seen.length > 1;
    }

    await tester.tap(find.text("Démarrer l'exercice"));
    await step();
    expect(find.text('Préparez-vous'), findsOneWidget);
    expect(await moves(), isTrue);
    await tester.tap(find.text('Passer'));
    await step();
    expect(find.text('répétitions'), findsOneWidget);
    expect(await moves(), isTrue);
    await tester.tap(find.text('Pause'));
    await step();
    expect(await moves(), isFalse);
    await tester.tap(find.text('Reprendre'));
    await step();
    expect(await moves(), isTrue);
    await tester.tap(find.text('Série terminée'));
    await step();
    expect(find.text('Repos'), findsOneWidget);
    expect(await moves(), isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  test('posture tenue pour les exercices chronométrés sans mouvement', () {
    final held = {
      for (final MapEntry(:key, :value) in exerciseDemos.entries)
        if (value.holding != null) key,
    };
    for (final demo in exerciseDemos.values) {
      final motion = demo.holding;
      if (motion == null) continue;
      // Le mouvement se voit, mais les pieds restent en place.
      final heads = [
        for (var time = 0.0; time < motion.seconds; time += 0.1)
          motion.at(time).pose.head,
      ];
      final travel = heads.map((head) => (head - heads.first).distance);
      expect(travel.reduce((a, b) => a > b ? a : b), inInclusiveRange(2, 14));
      expect(motion.frames.last.pose.head, motion.frames.first.pose.head);
      for (final frame in motion.frames) {
        final moved = frame.pose.foot - motion.frames.first.pose.foot;
        expect(moved.distance, lessThan(5));
      }
    }
    expect(held, {
      'plank',
      'childs_pose',
      'downward_dog',
      'hamstring_stretch',
      'shoulder_stretch',
    });
  });
}

extension<T> on T {
  R let<R>(R Function(T value) use) => use(this);
}
