import '../models/auth_user.dart';

enum AuthFailure {
  invalidCredentials,
  emailInUse,
  weakPassword,
  invalidEmail,
  accountDisabled,
  accountExistsWithOtherMethod,
  tooManyRequests,
  offline,
  googleNotConfigured,
  notConfigured,

  /// L'utilisateur a fermé la fenêtre Google : rien à signaler.
  cancelled,
  unknown,
}

class AuthException implements Exception {
  const AuthException(this.failure, [this.cause]);

  final AuthFailure failure;
  final Object? cause;

  @override
  String toString() => 'AuthException(${failure.name}): $cause';
}

/// Toutes les méthodes échouent avec une [AuthException].
abstract interface class AuthRepository {
  /// Émet la session actuelle, puis chaque changement.
  Stream<AuthUser?> get changes;

  AuthUser? get currentUser;

  Future<void> signIn({required String email, required String password});

  Future<void> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signInWithGoogle();

  Future<void> sendPasswordReset(String email, {required String languageCode});

  Future<void> signOut();
}
