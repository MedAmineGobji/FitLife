import '../../core/routing/app_routes.dart';

/// Écran à ouvrir depuis une notification.
///
/// Les données d'un push viennent de l'extérieur : seules les routes connues
/// et les identifiants bien formés sont acceptés.
class NotificationTarget {
  const NotificationTarget._(this.route, [this.id]);

  factory NotificationTarget.parse(Map<String, dynamic> data) {
    final route = data['targetRoute'];
    final id = data['targetId'] ?? data['workoutId'];
    if (route == AppRoutes.workoutSummary) {
      return id is String && _validId.hasMatch(id)
          ? NotificationTarget._(AppRoutes.workoutSummary, id)
          : fallback;
    }
    return _routes.contains(route)
        ? NotificationTarget._(route as String)
        : fallback;
  }

  static const fallback = NotificationTarget._(AppRoutes.notifications);

  static const _routes = {
    AppRoutes.home,
    AppRoutes.workouts,
    AppRoutes.progress,
    AppRoutes.goals,
    AppRoutes.nutrition,
    AppRoutes.notifications,
  };
  static final _validId = RegExp(r'^[A-Za-z0-9_-]{1,128}$');

  final String route;
  final String? id;

  Object? get arguments => route == AppRoutes.workoutSummary
      ? WorkoutSummaryArgs(workoutId: id!)
      : null;
}
