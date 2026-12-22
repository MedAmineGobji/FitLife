import 'map_reader.dart';
import 'user_record.dart';

enum NotificationType { workoutCompleted, workoutReminder, goalAchieved }

/// Document `notifications/{id}`.
///
/// `targetId` complète le schéma : c'est l'identifiant (séance, objectif) à
/// ouvrir avec `targetRoute`.
class AppNotification implements UserRecord {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    required this.targetRoute,
    required this.isRead,
    required this.createdAt,
    this.targetId,
  });

  factory AppNotification.fromMap(String id, Map<String, dynamic> map) =>
      AppNotification(
        id: id,
        userId: map['userId'] as String,
        title: map['title'] as String,
        body: map['body'] as String,
        type: NotificationType.values.byName(map['type'] as String),
        targetRoute: map['targetRoute'] as String,
        targetId: map['targetId'] as String?,
        isRead: map['isRead'] as bool,
        createdAt: map.date('createdAt'),
      );

  @override
  final String id;
  @override
  final String userId;
  final String title;
  final String body;
  final NotificationType type;
  final String targetRoute;
  final String? targetId;
  final bool isRead;
  final DateTime createdAt;

  AppNotification markAsRead() => AppNotification(
    id: id,
    userId: userId,
    title: title,
    body: body,
    type: type,
    targetRoute: targetRoute,
    targetId: targetId,
    isRead: true,
    createdAt: createdAt,
  );

  @override
  Map<String, dynamic> toMap() => {
    'userId': userId,
    'title': title,
    'body': body,
    'type': type.name,
    'targetRoute': targetRoute,
    'targetId': targetId,
    'isRead': isRead,
    'createdAt': createdAt,
  };
}
