import 'dart:async';

import 'package:fitlife/data/models/auth_user.dart';
import 'package:fitlife/data/repositories/auth_repository.dart';

/// Comptes en mémoire, avec le même déroulé que Firebase : la session
/// s'ouvre dès la création du compte, avant l'enregistrement du nom.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository([this._user]);

  AuthUser? _user;
  AuthFailure? nextFailure;
  Completer<void>? gate;
  String? resetEmail;
  final _changes = StreamController<AuthUser?>.broadcast();

  void _emit(AuthUser? user) {
    _user = user;
    _changes.add(user);
  }

  /// Fin de session décidée par le serveur.
  void expire() => _emit(null);

  Future<void> _step() async {
    await (gate?.future ?? Future<void>.value());
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw AuthException(failure);
  }

  @override
  Stream<AuthUser?> get changes async* {
    yield _user;
    yield* _changes.stream;
  }

  @override
  AuthUser? get currentUser => _user;

  @override
  Future<void> signIn({required String email, required String password}) async {
    await _step();
    _emit(AuthUser(id: 'alice', email: email, displayName: 'Alice Ben Ali'));
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await _step();
    _emit(AuthUser(id: 'new', email: email));
    await Future<void>.delayed(const Duration(milliseconds: 10));
    _user = AuthUser(id: 'new', email: email, displayName: name);
  }

  @override
  Future<void> signInWithGoogle() async {
    await _step();
    _emit(const AuthUser(id: 'google', email: 'g@gmail.com'));
  }

  @override
  Future<void> sendPasswordReset(
    String email, {
    required String languageCode,
  }) async {
    await _step();
    resetEmail = '$email/$languageCode';
  }

  @override
  Future<void> signOut() async {
    await _step();
    _emit(null);
  }
}
