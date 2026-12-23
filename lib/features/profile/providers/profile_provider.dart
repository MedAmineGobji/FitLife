import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/utils/view_state.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/user_record_repository.dart';
import '../../../data/repositories/user_repository.dart';
import '../../auth/providers/auth_provider.dart';

/// Profil du compte connecté. Vide en mode démo ou hors connexion.
class ProfileProvider extends ChangeNotifier {
  String? _userId;
  UserRepository? _users;
  UserProfile? _fallback;
  StreamSubscription<UserProfile?>? _subscription;
  ViewState<UserProfile> _state = const ViewEmpty();

  ViewState<UserProfile> get state => _state;

  /// Profil enregistré, ou construit depuis le compte s'il n'existe pas encore.
  UserProfile? get profile => switch (_state) {
    ViewData(:final value) => value,
    _ => _fallback,
  };

  /// Suit la session. Appelé pendant la construction : ne notifie pas ici.
  void follow(AuthProvider auth) {
    final user = auth.user;
    final email = user?.email;
    _fallback = user == null || email == null
        ? null
        : AuthProvider.newProfile(user, email);
    if (user?.id == _userId) return;
    _userId = user?.id;
    _subscription?.cancel();
    _subscription = null;
    if (user == null) {
      _users = null;
      _state = const ViewEmpty();
    } else {
      _users = auth.data.users;
      _state = const ViewLoading();
      _listen();
    }
  }

  void retry() {
    _subscription?.cancel();
    _state = const ViewLoading();
    notifyListeners();
    _listen();
  }

  void _listen() {
    _subscription = _users!
        .watch(_userId!)
        .listen(
          (profile) =>
              _set(profile == null ? const ViewEmpty() : ViewData(profile)),
          onError: (Object error) {
            debugPrint('ProfileProvider : $error');
            _set(const ViewError());
          },
        );
  }

  /// Échoue avec une `DataException`.
  Future<SaveResult> save(UserProfile profile) async {
    final users = _users!;
    if (_state is! ViewData) await users.createIfMissing(profile);
    return users.update(profile);
  }

  void _set(ViewState<UserProfile> state) {
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
