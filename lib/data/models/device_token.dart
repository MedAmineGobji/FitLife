import 'map_reader.dart';
import 'user_record.dart';

/// Document `device_tokens/{id}` : appareil qui reçoit les notifications push.
class DeviceToken implements UserRecord {
  const DeviceToken({
    required this.id,
    required this.userId,
    required this.token,
    required this.platform,
    required this.updatedAt,
  });

  factory DeviceToken.fromMap(String id, Map<String, dynamic> map) =>
      DeviceToken(
        id: id,
        userId: map['userId'] as String,
        token: map['token'] as String,
        platform: map['platform'] as String,
        updatedAt: map.date('updatedAt'),
      );

  @override
  final String id;
  @override
  final String userId;
  final String token;

  /// `android` ou `ios`.
  final String platform;
  final DateTime updatedAt;

  @override
  Map<String, dynamic> toMap() => {
    'userId': userId,
    'token': token,
    'platform': platform,
    'updatedAt': updatedAt,
  };
}
