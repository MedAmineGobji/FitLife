import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:fitlife/app.dart';
import 'package:fitlife/core/routing/app_routes.dart';
import 'package:fitlife/data/data_source.dart';
import 'package:fitlife/data/models/app_notification.dart';
import 'package:fitlife/data/models/auth_user.dart';
import 'package:fitlife/data/models/exercise.dart';
import 'package:fitlife/data/models/goal.dart';
import 'package:fitlife/data/models/workout.dart';
import 'package:fitlife/data/services/push_service.dart';
import 'package:fitlife/features/auth/screens/login_screen.dart';
import 'package:fitlife/features/goals/screens/goals_screen.dart';
import 'package:fitlife/features/home/screens/home_screen.dart';
import 'package:fitlife/features/notifications/notification_target.dart';
import 'package:fitlife/features/notifications/screens/notifications_screen.dart';
import 'package:fitlife/features/progress/screens/progress_screen.dart';
import 'package:fitlife/features/workouts/providers/workout_provider.dart';
import 'package:fitlife/features/workouts/screens/active_workout_screen.dart';
import 'package:fitlife/features/workouts/screens/workout_summary_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_auth.dart';

class FakePush implements PushService {
  bool accepts = true;
  bool allowed = false;
  int asked = 0;
  bool registered = false;
  final shown = <({String title, String body, Map<String, dynamic> data})>[];
  final _registrations = StreamController<String>.broadcast();
  final tapped = StreamController<Map<String, dynamic>>();

  @override
  Future<void> start() async {}
  @override
  Future<bool> isAllowed() async => allowed;
  @override
  Future<bool> askPermission() async {
    asked++;
    return allowed = accepts;
  }

  @override
  Stream<String> get registrations => _registrations.stream;
  @override
  Future<void> register() async {
    registered = true;
    _registrations.add('appareil1');
  }

  @override
  Future<void> unregister() async => registered = false;
  @override
  Stream<Map<String, dynamic>> get taps => tapped.stream;
  @override
  Future<void> show({
    required String id,
    required String title,
    required String body,
    required String channelName,
    required Map<String, dynamic> data,
  }) async => shown.add((title: title, body: body, data: data));
}

const _alice = AuthUser(
  id: 'alice',
  email: 'alice@example.com',
  displayName: 'Alice',
);

void main() {
  late FakePush push;
  late DataSource local;
  late FakeFirebaseFirestore firestore;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> open(
    WidgetTester tester, {
    String route = AppRoutes.home,
    AuthUser? user,
    Map<String, Object> preferences = const {},
  }) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({
      'preferredLanguage': 'fr',
      ...preferences,
    });
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final store = await SharedPreferences.getInstance();
    local = DataSource.local(store);
    firestore = FakeFirebaseFirestore();
    await tester.pumpWidget(
      FitLifeApp(
        preferences: store,
        data: AppData(
          local: local,
          remote: DataSource.firestore(firestore),
          auth: FakeAuthRepository(user),
        ),
        push: push,
        initialRoute: route,
      ),
    );
    await settle(tester);
  }

  setUp(() => push = FakePush());

  Workout workout(String id) {
    final now = DateTime.now().add(const Duration(seconds: 1));
    return Workout(
      id: id,
      userId: 'local',
      title: 'Squats',
      category: ExerciseCategory.strength,
      startedAt: now,
      completedAt: now,
      durationSeconds: 125,
      estimatedCalories: 12,
      status: WorkoutStatus.completed,
      exerciseResults: const [],
    );
  }

  Future<void> save(WidgetTester tester, Workout workout) async {
    final context = tester.element(find.byType(HomeScreen));
    await context.read<WorkoutProvider>().save(workout);
    await settle(tester);
  }

  test('données de push : routes et identifiants vérifiés', () {
    (String, String?) parse(Map<String, dynamic> data) {
      final target = NotificationTarget.parse(data);
      return (target.route, target.id);
    }

    expect(parse({'targetRoute': '/workout-summary', 'workoutId': 'abc'}), (
      '/workout-summary',
      'abc',
    ));
    expect(parse({'targetRoute': '/goals'}), ('/goals', null));
    for (final data in <Map<String, dynamic>>[
      {},
      {'targetRoute': '/login'},
      {'targetRoute': 42},
      {'targetRoute': '/workout-summary'},
      {'targetRoute': '/workout-summary', 'targetId': '../users/x'},
      {'targetRoute': '/workout-summary', 'targetId': 'a' * 129},
    ]) {
      expect(parse(data), ('/notifications', null), reason: '$data');
    }
  });

  testWidgets('séance enregistrée : autorisation, notification, ouverture', (
    tester,
  ) async {
    await open(tester);
    expect(push.asked, 0, reason: 'rien n’est demandé au lancement');
    await save(tester, workout('w1'));
    expect(push.asked, 1);
    expect(push.shown.single.title, 'Séance enregistrée');
    expect(push.shown.single.body, 'Squats · 02:05 · 12 kcal');
    expect(find.text('1'), findsWidgets);

    push.tapped.add(push.shown.single.data);
    await settle(tester);
    expect(find.byType(WorkoutSummaryScreen), findsOneWidget);
    final items = await tester.runAsync(
      () => local.notifications.watch('local').first,
    );
    expect(items!.single.isRead, isTrue);

    // Déjà affichée : pas de deuxième écran identique.
    push.tapped.add(push.shown.single.data);
    await settle(tester);
    expect(
      find.byType(WorkoutSummaryScreen, skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('objectif atteint : une seule notification', (tester) async {
    await open(tester, preferences: {'notificationsEnabled': false});
    final now = DateTime.now();
    await local.goals.save(
      Goal(
        id: 'g1',
        userId: 'local',
        type: GoalType.workouts,
        startValue: 0,
        targetValue: 1,
        currentValue: 0,
        deadline: now.add(const Duration(days: 5)),
        status: GoalStatus.active,
        createdAt: now,
      ),
    );
    await settle(tester);
    await save(tester, workout('w1'));
    await save(tester, workout('w2'));
    final items = await tester.runAsync(
      () => local.notifications.watch('local').first,
    );
    expect(
      items!.where((item) => item.type == NotificationType.goalAchieved),
      hasLength(1),
    );
    expect(items, hasLength(3));
    expect(push.asked, 0, reason: 'choix déjà fait');
    expect(push.shown, isEmpty);
  });

  testWidgets('liste : vide, lecture, tout lire, suppression', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Notifications'));
    await settle(tester);
    expect(find.text('Aucune notification'), findsOneWidget);
    for (final (index, type) in NotificationType.values.indexed) {
      await local.notifications.save(
        AppNotification(
          id: 'n$index',
          userId: 'local',
          title: 'Titre $index',
          body: 'Texte',
          type: type,
          targetRoute: index == 0 ? '/progress' : '/goals',
          isRead: false,
          createdAt: DateTime.now().subtract(Duration(minutes: index)),
        ),
      );
    }
    await settle(tester);
    expect(find.text('Titre 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Tout marquer comme lu'));
    await settle(tester);
    expect(find.byTooltip('Tout marquer comme lu'), findsNothing);
    await tester.tap(find.byTooltip("Plus d'options").last);
    await settle(tester);
    await tester.tap(find.text('Supprimer'));
    await settle(tester);
    expect(find.text('Titre 2'), findsNothing);
    await tester.tap(find.text('Titre 0'));
    await settle(tester);
    expect(find.byType(NotificationsScreen), findsNothing);
    expect(find.byType(ProgressScreen), findsOneWidget);
  });

  testWidgets('refus du téléphone : expliqué, réglage inchangé', (
    tester,
  ) async {
    push.accepts = false;
    await open(tester, route: AppRoutes.settings);
    await tester.scrollUntilVisible(find.byType(Switch), 100);
    await tester.tap(find.byType(Switch));
    await settle(tester);
    expect(find.textContaining('Le téléphone bloque'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(push.registered, isFalse);
  });

  testWidgets('notification qui lance l’application', (tester) async {
    push.tapped.add({'targetRoute': '/goals'});
    await open(tester, route: AppRoutes.splash, user: _alice);
    await settle(tester);
    expect(find.byType(GoalsScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('la séance en cours n’est pas interrompue', (tester) async {
    await open(tester);
    await tester.tap(find.text("Voir l'exercice"));
    await settle(tester);
    await tester.tap(find.text("Démarrer l'exercice"));
    await settle(tester);
    push.tapped.add({'targetRoute': '/progress'});
    await settle(tester);
    expect(find.byType(ActiveWorkoutScreen), findsOneWidget);
    expect(find.text("Terminez d'abord votre séance."), findsOneWidget);
  });

  testWidgets('appareil associé au compte, puis dissocié à la déconnexion', (
    tester,
  ) async {
    Future<List<Map<String, dynamic>>> devices() async => [
      for (final document
          in (await firestore.collection('device_tokens').get()).docs)
        document.data(),
    ];
    push.allowed = true;
    await open(
      tester,
      user: _alice,
      route: AppRoutes.settings,
      preferences: {'notificationsEnabled': true},
    );
    expect(await devices(), [
      allOf(
        containsPair('token', 'appareil1'),
        containsPair('userId', 'alice'),
      ),
    ]);
    await tester.scrollUntilVisible(find.byType(Switch), 100);
    await tester.tap(find.byType(Switch));
    await settle(tester);
    expect(await devices(), isEmpty);
    expect(push.registered, isFalse);
    await tester.tap(find.byType(Switch));
    await settle(tester);
    expect(await devices(), hasLength(1));

    await tester.scrollUntilVisible(find.text('Se déconnecter'), 200);
    await tester.tap(find.text('Se déconnecter'));
    await settle(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(await devices(), isEmpty);
  });
}
