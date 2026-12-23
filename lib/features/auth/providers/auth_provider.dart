import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/data_source.dart';
import '../../../data/models/auth_user.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/auth_repository.dart';

sealed class Session {
  const Session();
}

/// Firebase n'a pas encore indiqué si une session est ouverte.
class SessionUnknown extends Session {
  const SessionUnknown();
}

class SessionSignedOut extends Session {
  const SessionSignedOut();
}

/// Sans compte, données conservées sur l'appareil.
class SessionDemo extends Session {
  const SessionDemo();
}

class SessionUser extends Session {
  const SessionUser(this.user);
  final AuthUser user;
}

enum AuthAction { email, google, passwordReset, signOut }

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._data) {
    final auth = _data.auth;
    if (auth == null) {
      _session = const SessionSignedOut();
    } else {
      _subscription = auth.changes.listen(
        (user) {
          // Pendant une action, l'état final est appliqué par _run : à
          // l'inscription, le nom n'est connu qu'après la création du compte.
          if (_running == null) _apply(user);
        },
        onError: (Object error) {
          debugPrint('Session : $error');
          _apply(null);
        },
      );
    }
  }

  static const demoUserId = 'local';

  final AppData _data;
  StreamSubscription<AuthUser?>? _subscription;
  Session _session = const SessionUnknown();
  AuthAction? _running;

  /// À exécuter tant que le compte a encore accès à ses données.
  Future<void> Function()? beforeSignOut;

  Session get session => _session;

  /// Action en cours, pour afficher son indicateur et bloquer les autres.
  AuthAction? get running => _running;

  AuthUser? get user => switch (_session) {
    SessionUser(:final user) => user,
    _ => null,
  };

  /// Données de la session : Firestore si connecté, sinon l'appareil.
  DataSource get data => user == null ? _data.local : _data.remote!;

  String get userId => user?.id ?? demoUserId;

  /// Renvoie la cause d'un échec, ou `null` en cas de réussite.
  Future<AuthFailure?> signIn(String email, String password) => _run(
    AuthAction.email,
    (auth) => auth.signIn(email: email.trim(), password: password),
  );

  Future<AuthFailure?> register(String name, String email, String password) =>
      _run(
        AuthAction.email,
        (auth) => auth.register(
          name: name.trim(),
          email: email.trim(),
          password: password,
        ),
      );

  Future<AuthFailure?> signInWithGoogle() =>
      _run(AuthAction.google, (auth) => auth.signInWithGoogle());

  Future<AuthFailure?> sendPasswordReset(String email, String languageCode) =>
      _run(
        AuthAction.passwordReset,
        (auth) =>
            auth.sendPasswordReset(email.trim(), languageCode: languageCode),
      );

  void enterDemo() {
    _session = const SessionDemo();
    notifyListeners();
  }

  Future<AuthFailure?> signOut() async {
    if (_session is SessionDemo) {
      _session = const SessionSignedOut();
      notifyListeners();
      return null;
    }
    return _run(AuthAction.signOut, (auth) async {
      await beforeSignOut?.call();
      await auth.signOut();
    });
  }

  Future<AuthFailure?> _run(
    AuthAction action,
    Future<void> Function(AuthRepository auth) body,
  ) async {
    final auth = _data.auth;
    if (auth == null) return AuthFailure.notConfigured;
    if (_running != null) return AuthFailure.cancelled;
    _running = action;
    notifyListeners();
    AuthFailure? failure;
    try {
      await body(auth);
    } on AuthException catch (error) {
      debugPrint('$error');
      failure = error.failure;
    }
    _running = null;
    _apply(auth.currentUser);
    notifyListeners();
    return failure;
  }

  void _apply(AuthUser? next) {
    final previous = user;
    if (next == null) {
      if (_session is SessionDemo) return;
      _session = const SessionSignedOut();
    } else {
      if (next == previous) return;
      _session = SessionUser(next);
      if (next.id != previous?.id) unawaited(_createProfile(next));
    }
    notifyListeners();
  }

  /// Crée `users/{uid}` s'il manque. Un échec (hors ligne) ne bloque pas la
  /// connexion : nouvel essai au prochain lancement.
  Future<void> _createProfile(AuthUser user) async {
    final email = user.email;
    if (email == null) return;
    try {
      await _data.remote!.users.createIfMissing(newProfile(user, email));
    } catch (error) {
      debugPrint('Profil non créé : $error');
    }
  }

  static UserProfile newProfile(AuthUser user, String email) => UserProfile(
    id: user.id,
    // Limite des règles Firestore.
    displayName: String.fromCharCodes(user.name.runes.take(40)),
    email: email,
    photoUrl: user.photoUrl,
    createdAt: DateTime.now(),
  );

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
