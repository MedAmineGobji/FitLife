import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/auth_user.dart';
import 'auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;
  Future<void>? _googleReady;

  @override
  Stream<AuthUser?> get changes => _auth.authStateChanges().map(_toUser);

  @override
  AuthUser? get currentUser => _toUser(_auth.currentUser);

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(
        () =>
            _auth.signInWithEmailAndPassword(email: email, password: password),
      );

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) => _guard(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    try {
      await credential.user?.updateDisplayName(name);
      await credential.user?.reload();
    } catch (error) {
      // Le compte existe déjà : un nom manquant ne doit pas faire échouer
      // l'inscription, il reste modifiable dans le profil.
      debugPrint('Nom non enregistré : $error');
    }
  });

  @override
  Future<void> signInWithGoogle() => _guard(() async {
    final google = GoogleSignIn.instance;
    try {
      await (_googleReady ??= google.initialize());
    } catch (_) {
      _googleReady = null;
      rethrow;
    }
    final account = await google.authenticate();
    await _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: account.authentication.idToken),
    );
  });

  @override
  Future<void> sendPasswordReset(
    String email, {
    required String languageCode,
  }) => _guard(() async {
    await _auth.setLanguageCode(languageCode);
    await _auth.sendPasswordResetEmail(email: email);
  });

  @override
  Future<void> signOut() => _guard(() async {
    // Permet de choisir un autre compte Google à la prochaine connexion.
    if (_googleReady != null) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (error) {
        debugPrint('Déconnexion Google : $error');
      }
    }
    await _auth.signOut();
  });

  static AuthUser? _toUser(User? user) => user == null
      ? null
      : AuthUser(
          id: user.uid,
          email: user.email,
          displayName: user.displayName,
          photoUrl: user.photoURL,
        );

  static Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      throw toAuthException(error);
    }
  }
}

@visibleForTesting
AuthException toAuthException(Object error) => AuthException(switch (error) {
  AuthException(:final failure) => failure,
  FirebaseAuthException(:final code) => switch (code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => AuthFailure.invalidCredentials,
    'email-already-in-use' => AuthFailure.emailInUse,
    'weak-password' ||
    'password-does-not-meet-requirements' => AuthFailure.weakPassword,
    'invalid-email' => AuthFailure.invalidEmail,
    'user-disabled' => AuthFailure.accountDisabled,
    'account-exists-with-different-credential' =>
      AuthFailure.accountExistsWithOtherMethod,
    'too-many-requests' => AuthFailure.tooManyRequests,
    'network-request-failed' => AuthFailure.offline,
    'operation-not-allowed' ||
    'configuration-not-found' => AuthFailure.notConfigured,
    _ => AuthFailure.unknown,
  },
  GoogleSignInException(:final code) => switch (code) {
    GoogleSignInExceptionCode.canceled ||
    GoogleSignInExceptionCode.interrupted => AuthFailure.cancelled,
    GoogleSignInExceptionCode.clientConfigurationError ||
    GoogleSignInExceptionCode.providerConfigurationError =>
      AuthFailure.googleNotConfigured,
    _ => AuthFailure.unknown,
  },
  _ => AuthFailure.unknown,
}, error);
