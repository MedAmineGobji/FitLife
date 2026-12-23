import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../firebase_options.dart';

/// Notifications du téléphone : push Firebase et notifications locales.
abstract interface class PushService {
  /// Branche les écoutes. N'affiche aucune demande d'autorisation.
  Future<void> start();

  Future<bool> isAllowed();

  /// Affiche la demande du système si elle est encore possible.
  Future<bool> askPermission();

  /// Identifiant de l'appareil auprès de Firebase, à chaque enregistrement.
  Stream<String> get registrations;

  /// Demande l'enregistrement ; la réponse arrive par [registrations].
  Future<void> register();

  Future<void> unregister();

  /// Données des notifications touchées, y compris celle qui a ouvert
  /// l'application.
  Stream<Map<String, dynamic>> get taps;

  Future<void> show({
    required String id,
    required String title,
    required String body,
    required String channelName,
    required Map<String, dynamic> data,
  });
}

/// Reçoit les messages quand l'application est fermée ou en arrière-plan.
///
/// Android affiche lui-même les messages qui ont un titre. Seuls les messages
/// de données restent à afficher ici, dans un isolate séparé de l'interface.
@pragma('vm:entry-point')
Future<void> onBackgroundPush(RemoteMessage message) async {
  if (message.notification != null) return;
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final service = DevicePushService(hasFirebase: true);
  await service._initializeLocal();
  await service._showRemote(message);
}

class DevicePushService implements PushService {
  DevicePushService({required this.hasFirebase});

  /// `false` si Firebase n'a pas démarré : il reste les notifications locales.
  final bool hasFirebase;

  static const _channelId = 'fitlife';
  static const _icon = 'ic_notification';

  final _local = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<Map<String, dynamic>>();
  String _channelName = 'FitLife';

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;
  static bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  @override
  Stream<Map<String, dynamic>> get taps => _taps.stream;

  @override
  Future<void> start() async {
    await _initializeLocal();
    final launch = await _local.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _onLocalTap(launch!.notificationResponse);
    }
    if (!hasFirebase) return;
    // Au premier plan, Android n'affiche pas les push : on les affiche
    // nous-mêmes. iOS sait le faire si on le demande.
    FirebaseMessaging.onMessage.listen((message) {
      if (_isAndroid) unawaited(_showRemote(message));
    });
    FirebaseMessaging.onMessageOpenedApp.listen(
      (message) => _taps.add(message.data),
    );
    if (!_isAndroid) {
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
    final initial = await _messaging.getInitialMessage();
    if (initial != null) _taps.add(initial.data);
  }

  Future<void> _initializeLocal() => _local.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings(_icon),
      // L'autorisation est demandée plus tard, par askPermission.
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
    onDidReceiveNotificationResponse: _onLocalTap,
  );

  void _onLocalTap(NotificationResponse? response) {
    final payload = response?.payload;
    if (payload == null) return;
    try {
      _taps.add(jsonDecode(payload) as Map<String, dynamic>);
    } catch (error) {
      debugPrint('Notification illisible : $error');
    }
  }

  Future<void> _showRemote(RemoteMessage message) async {
    final title = message.notification?.title ?? message.data['title'];
    final body = message.notification?.body ?? message.data['body'];
    if (title is! String) return;
    await show(
      id: message.messageId ?? '${message.hashCode}',
      title: title,
      body: body is String ? body : '',
      channelName: _channelName,
      data: message.data,
    );
  }

  @override
  Future<void> show({
    required String id,
    required String title,
    required String body,
    required String channelName,
    required Map<String, dynamic> data,
  }) {
    _channelName = channelName;
    return _local.show(
      // Android veut un entier sur 32 bits.
      id: id.hashCode & 0x7fffffff,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          channelName,
          importance: Importance.high,
          priority: Priority.high,
          styleInformation: BigTextStyleInformation(body),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: jsonEncode(data),
    );
  }

  @override
  Future<bool> isAllowed() async {
    if (_isAndroid) {
      return await _local
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.areNotificationsEnabled() ??
          false;
    }
    final options = await _local
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.checkPermissions();
    return options?.isEnabled ?? false;
  }

  @override
  Future<bool> askPermission() async {
    if (_isAndroid) {
      return await _local
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          false;
    }
    return await _local
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: true, sound: true) ??
        false;
  }

  @override
  Stream<String> get registrations =>
      hasFirebase ? _messaging.onRegistered : const Stream.empty();

  @override
  Future<void> register() async {
    if (hasFirebase) await _messaging.register();
  }

  @override
  Future<void> unregister() async {
    if (hasFirebase) await _messaging.unregister();
  }
}
