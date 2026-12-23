import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/utils/view_state.dart';
import '../../../data/models/app_notification.dart';
import '../../../data/models/device_token.dart';
import '../../../data/repositories/user_record_repository.dart';
import '../../../data/services/push_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../notification_target.dart';

/// Liste des notifications, réglage du téléphone et écran à ouvrir.
class NotificationProvider extends ChangeNotifier {
  NotificationProvider(this._preferences, [this._push]) {
    unawaited(_start());
  }

  static const _enabledKey = 'notificationsEnabled';
  static const _deviceKey = 'notificationsDevice';

  final SharedPreferences _preferences;
  final PushService? _push;
  final _pushSubscriptions = <StreamSubscription<void>>[];

  AuthProvider? _auth;
  String? _userId;
  UserRecordRepository<AppNotification>? _repository;
  UserRecordRepository<DeviceToken>? _devices;
  StreamSubscription<List<AppNotification>>? _subscription;
  ViewState<List<AppNotification>> _state = const ViewLoading();

  bool _allowed = false;
  bool _changing = false;
  bool _disposed = false;
  String? _registration;
  NotificationTarget? _pending;

  /// Notification touchée avant que la liste ne soit chargée.
  String? _opened;

  // ---------- Liste ----------

  ViewState<List<AppNotification>> get state => _state;

  List<AppNotification> get _items => switch (_state) {
    ViewData(:final value) => value,
    _ => const [],
  };

  int get unreadCount => _items.where((item) => !item.isRead).length;

  /// Appelé pendant la construction : ne notifie pas ici.
  void follow(AuthProvider auth) {
    _auth = auth;
    auth.beforeSignOut = _forgetDevice;
    final repository = auth.data.notifications;
    if (identical(repository, _repository) && auth.userId == _userId) return;
    _repository = repository;
    _devices = auth.user == null ? null : auth.data.deviceTokens;
    _userId = auth.userId;
    _state = const ViewLoading();
    _listen();
    if (auth.user != null) unawaited(_register());
  }

  void retry() {
    _state = const ViewLoading();
    notifyListeners();
    _listen();
  }

  void _listen() {
    _subscription?.cancel();
    final now = clock.now();
    _subscription = _repository!
        .watch(_userId!, from: DateTime(now.year, now.month - 3, now.day))
        .listen(
          (items) {
            _state = items.isEmpty ? const ViewEmpty() : ViewData(items);
            notifyListeners();
            _markOpened();
          },
          onError: (Object error) {
            debugPrint('NotificationProvider : $error');
            _state = const ViewError();
            notifyListeners();
          },
        );
  }

  /// Les écritures échouent avec une `DataException`.
  Future<SaveResult> delete(AppNotification item) =>
      _repository!.delete(item.id);

  Future<void> markRead(Iterable<AppNotification> items) => Future.wait([
    for (final item in items)
      if (!item.isRead) _saveQuietly(item.markAsRead()),
  ]);

  Future<void> markAllRead() => markRead(_items);

  void _markOpened() {
    final id = _opened;
    if (id == null) return;
    for (final item in _items) {
      if (item.id != id) continue;
      _opened = null;
      unawaited(markRead([item]));
      return;
    }
  }

  /// Une notification perdue ne doit pas gêner l'action qui l'a créée.
  Future<void> _saveQuietly(AppNotification item) async {
    try {
      await _repository!.save(item);
    } catch (error) {
      debugPrint('Notification ${item.id} non enregistrée : $error');
    }
  }

  // ---------- Actions de l'utilisateur ----------

  /// Ajoute la notification à la liste et l'affiche sur le téléphone.
  ///
  /// [id] vient de l'élément concerné : deux appareils qui constatent le même
  /// événement ne créent qu'une notification.
  Future<void> announce({
    required String id,
    required NotificationType type,
    required String title,
    required String body,
    required String targetRoute,
    required String channelName,
    String? targetId,
  }) async {
    final item = AppNotification(
      id: id,
      userId: _userId!,
      // Limites de firestore.rules.
      title: _cut(title, 120),
      body: _cut(body, 500),
      type: type,
      targetRoute: targetRoute,
      targetId: targetId,
      isRead: false,
      createdAt: clock.now(),
    );
    unawaited(_saveQuietly(item));
    // Première action réussie : le bon moment pour proposer les notifications.
    if (_choice == null) await setEnabled(true);
    if (!isEnabled) return;
    try {
      await _push!.show(
        id: id,
        title: item.title,
        body: item.body,
        channelName: channelName,
        data: {
          'notificationId': id,
          'type': type.name,
          'targetRoute': targetRoute,
          'targetId': ?targetId,
        },
      );
    } catch (error) {
      debugPrint('Notification non affichée : $error');
    }
  }

  static String _cut(String text, int length) =>
      String.fromCharCodes(text.runes.take(length));

  // ---------- Réglage du téléphone ----------

  bool get isSupported => _push != null;

  /// Choix de l'utilisateur, `null` tant qu'on ne lui a pas demandé.
  bool? get _choice => _preferences.getBool(_enabledKey);

  /// Activées dans l'application et autorisées par le téléphone.
  bool get isEnabled => isSupported && _choice == true && _allowed;

  bool get isChanging => _changing;

  /// Renvoie `false` si le téléphone refuse les notifications.
  Future<bool> setEnabled(bool enabled) async {
    final push = _push;
    if (push == null || _changing) return false;
    _changing = true;
    _notify();
    try {
      if (enabled) _allowed = await push.askPermission();
      await _preferences.setBool(_enabledKey, enabled && _allowed);
      if (isEnabled) {
        unawaited(_register());
      } else if (!enabled) {
        await _forgetDevice();
        await push.unregister();
      }
    } catch (error) {
      debugPrint('Réglage des notifications : $error');
    } finally {
      _changing = false;
      _notify();
    }
    return !enabled || isEnabled;
  }

  /// L'autorisation a pu changer dans les réglages du téléphone.
  Future<void> refreshPermission() async {
    final push = _push;
    if (push == null || _changing) return;
    try {
      final allowed = await push.isAllowed();
      if (allowed == _allowed) return;
      _allowed = allowed;
      _notify();
      unawaited(_register());
    } catch (error) {
      debugPrint('Autorisation inconnue : $error');
    }
  }

  Future<void> _start() async {
    final push = _push;
    if (push == null) return;
    _pushSubscriptions
      ..add(push.taps.listen(_onTap))
      ..add(
        push.registrations.listen((id) {
          _registration = id;
          unawaited(_saveDevice());
        }),
      );
    try {
      await push.start();
    } catch (error) {
      debugPrint('Notifications indisponibles : $error');
    }
    await refreshPermission();
  }

  Future<void> _register() async {
    if (!isEnabled) return;
    try {
      await _push!.register();
    } catch (error) {
      // Ex. appareil sans services Google : le reste fonctionne.
      debugPrint('Appareil non enregistré : $error');
    }
  }

  /// Associe cet appareil au compte connecté, pour les envois ciblés.
  Future<void> _saveDevice() async {
    final registration = _registration;
    final devices = _devices;
    if (registration == null || devices == null || !isEnabled) return;
    final id = '${_userId}_$registration';
    final previous = _preferences.getString(_deviceKey);
    try {
      if (previous != null &&
          previous != id &&
          previous.startsWith('${_userId}_')) {
        await devices.delete(previous);
      }
      await devices.save(
        DeviceToken(
          id: id,
          userId: _userId!,
          token: registration,
          platform: defaultTargetPlatform == TargetPlatform.iOS
              ? 'ios'
              : 'android',
          updatedAt: clock.now(),
        ),
      );
      await _preferences.setString(_deviceKey, id);
    } catch (error) {
      debugPrint('Appareil non associé au compte : $error');
    }
  }

  /// Avant la déconnexion : le compte n'envoie plus rien à ce téléphone.
  Future<void> _forgetDevice() async {
    final id = _preferences.getString(_deviceKey);
    final devices = _devices;
    if (id == null || devices == null) return;
    await _preferences.remove(_deviceKey);
    try {
      await devices.delete(id).timeout(const Duration(seconds: 3));
    } catch (error) {
      debugPrint('Appareil non dissocié : $error');
    }
  }

  // ---------- Ouverture ----------

  void _onTap(Map<String, dynamic> data) {
    final id = data['notificationId'];
    if (id is String) {
      _opened = id;
      _markOpened();
    }
    open(NotificationTarget.parse(data));
  }

  /// Demande l'ouverture d'un écran. `MainShell` s'en charge dès qu'il est
  /// affiché, donc après le lancement et la connexion.
  void open(NotificationTarget target) {
    _pending = target;
    _notify();
  }

  NotificationTarget? takePending() {
    final target = _pending;
    _pending = null;
    return target;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _auth?.beforeSignOut = null;
    _subscription?.cancel();
    for (final subscription in _pushSubscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}
