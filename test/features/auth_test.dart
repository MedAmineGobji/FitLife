import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:fitlife/app.dart';
import 'package:fitlife/core/routing/app_routes.dart';
import 'package:fitlife/data/data_source.dart';
import 'package:fitlife/data/models/auth_user.dart';
import 'package:fitlife/data/repositories/auth_repository.dart';
import 'package:fitlife/data/repositories/firebase_auth_repository.dart';
import 'package:fitlife/features/auth/screens/forgot_password_screen.dart';
import 'package:fitlife/features/auth/screens/login_screen.dart';
import 'package:fitlife/features/home/screens/home_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_auth.dart';

const _alice = AuthUser(
  id: 'alice',
  email: 'alice@example.com',
  displayName: 'Alice Ben Ali',
);

void main() {
  late FakeAuthRepository auth;
  late FakeFirebaseFirestore firestore;

  Future<void> open(
    WidgetTester tester, {
    AuthUser? user,
    String route = AppRoutes.splash,
  }) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({'preferredLanguage': 'fr'});
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    auth = FakeAuthRepository(user);
    firestore = FakeFirebaseFirestore();
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      FitLifeApp(
        preferences: preferences,
        data: AppData(
          local: DataSource.local(preferences),
          remote: DataSource.firestore(firestore),
          auth: auth,
        ),
        initialRoute: route,
      ),
    );
    if (route == AppRoutes.splash) {
      await tester.pump(const Duration(seconds: 2));
    }
    await _settle(tester);
  }

  Future<Map<String, dynamic>?> profile(String id) async =>
      (await firestore.collection('users').doc(id).get()).data();

  Future<void> fill(WidgetTester tester, List<String> values) async {
    for (final (index, value) in values.indexed) {
      await tester.enterText(find.byType(TextFormField).at(index), value);
    }
  }

  testWidgets('une session ouverte mène directement à l’accueil', (
    tester,
  ) async {
    await open(tester, user: _alice);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Bonjour Alice'), findsOneWidget);
  });

  testWidgets('connexion, profil créé, puis déconnexion', (tester) async {
    await open(tester);
    await fill(tester, ['alice@example.com', 'secret12']);
    await tester.tap(find.text('Se connecter'));
    await _settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect((await profile('alice'))!['email'], 'alice@example.com');

    await tester.tap(find.byTooltip('Ouvrir le menu'));
    await _settle(tester);
    await tester.tap(find.text('Paramètres').last);
    await _settle(tester);
    expect(find.text('Synchronisées avec votre compte'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Se déconnecter'), 200);
    await _settle(tester);
    await tester.tap(find.text('Se déconnecter'));
    await _settle(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(auth.currentUser, isNull);
  });

  testWidgets('identifiants refusés : message et formulaire conservé', (
    tester,
  ) async {
    await open(tester);
    auth.nextFailure = AuthFailure.invalidCredentials;
    await fill(tester, ['alice@example.com', 'mauvais1']);
    await tester.tap(find.text('Se connecter'));
    await _settle(tester);
    expect(find.text('Email ou mot de passe incorrect.'), findsOneWidget);
    expect(find.text('alice@example.com'), findsOneWidget);

    await tester.tap(find.text('Se connecter'));
    await _settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    await _settle(
      tester,
    ); // Fin de l'animation de fermeture (< 4 s d'affichage).
    expect(find.text('Email ou mot de passe incorrect.'), findsNothing);
  });

  testWidgets('pendant l’envoi, les boutons sont bloqués', (tester) async {
    await open(tester);
    auth.gate = Completer<void>();
    await fill(tester, ['alice@example.com', 'secret12']);
    await tester.tap(find.text('Se connecter'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );
    auth.gate!.complete();
    await _settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('inscription : le nom saisi est dans le profil', (tester) async {
    await open(tester);
    await tester.ensureVisible(find.text('Créer un compte'));
    await tester.pump();
    await tester.tap(find.text('Créer un compte'));
    await _settle(tester);
    await fill(tester, [
      'Amine G',
      'amine@example.com',
      'secret12',
      'secret12',
    ]);
    await tester.tap(find.text("S'inscrire"));
    await _settle(tester);
    expect(find.text('Bonjour Amine'), findsOneWidget);
    expect((await profile('new'))!['displayName'], 'Amine G');
  });

  testWidgets('Google annulé : aucun message', (tester) async {
    await open(tester);
    auth.nextFailure = AuthFailure.cancelled;
    await tester.tap(find.text('Continuer avec Google'));
    await _settle(tester);
    expect(find.byType(SnackBar), findsNothing);
    await tester.tap(find.text('Continuer avec Google'));
    await _settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('mot de passe oublié, dans la langue de l’application', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Mot de passe oublié ?'));
    await _settle(tester);
    await fill(tester, ['alice@example.com']);
    await tester.tap(find.text('Envoyer le lien'));
    await _settle(tester);
    expect(auth.resetEmail, 'alice@example.com/fr');
    expect(find.byType(ForgotPasswordScreen), findsNothing);
    expect(find.textContaining('Si un compte existe'), findsOneWidget);
  });

  testWidgets('session expirée : retour à la connexion', (tester) async {
    await open(tester, user: _alice);
    auth.expire();
    await _settle(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('modification du profil', (tester) async {
    await open(tester, user: _alice);
    await tester.tap(find.text('Profil'));
    await _settle(tester);
    await tester.tap(find.text('Modifier le profil'));
    await _settle(tester);
    await fill(tester, ['Alice B', '12', '64,5']);
    await tester.tap(find.text('Enregistrer'));
    await _settle(tester);
    expect(find.text('Entre 50 et 260 cm.'), findsOneWidget);

    await fill(tester, ['Alice B', '168', '64,5']);
    await tester.tap(find.text('Enregistrer'));
    await _settle(tester);
    expect(find.text('Profil enregistré.'), findsOneWidget);
    expect(find.text('Alice B'), findsOneWidget);
    expect(find.text('64,5 kg'), findsOneWidget);
    expect((await profile('alice'))!['heightCm'], 168);
  });

  test('les erreurs Firebase et Google sont reconnues', () {
    AuthFailure firebase(String code) =>
        toAuthException(FirebaseAuthException(code: code)).failure;
    expect(firebase('invalid-credential'), AuthFailure.invalidCredentials);
    expect(firebase('email-already-in-use'), AuthFailure.emailInUse);
    expect(firebase('network-request-failed'), AuthFailure.offline);
    expect(firebase('autre'), AuthFailure.unknown);
    AuthFailure google(GoogleSignInExceptionCode code) =>
        toAuthException(GoogleSignInException(code: code)).failure;
    expect(google(GoogleSignInExceptionCode.canceled), AuthFailure.cancelled);
    expect(
      google(GoogleSignInExceptionCode.clientConfigurationError),
      AuthFailure.googleNotConfigured,
    );
  });
}

/// Les données (assets, Firestore simulé) arrivent en temps réel, hors de
/// l'horloge des tests.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }
}
