import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_routes.dart';
import '../providers/auth_provider.dart';

/// Seul endroit qui passe de la connexion à l'accueil et inversement, y
/// compris si la session se termine sans action de l'utilisateur.
class SessionNavigator extends StatefulWidget {
  const SessionNavigator({
    super.key,
    required this.navigatorKey,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  State<SessionNavigator> createState() => _SessionNavigatorState();
}

class _SessionNavigatorState extends State<SessionNavigator> {
  Session? _previous;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final session = context.watch<AuthProvider>().session;
    final previous = _previous;
    _previous = session;
    // Au démarrage, c'est l'écran de lancement qui choisit la destination.
    if (previous == null || previous is SessionUnknown) return;
    final wasOpen = previous is! SessionSignedOut;
    final isOpen = session is! SessionSignedOut;
    if (wasOpen == isOpen) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Un ancien message d'erreur n'a plus de sens dans la nouvelle session.
      ScaffoldMessenger.of(context).clearSnackBars();
      widget.navigatorKey.currentState?.pushNamedAndRemoveUntil(
        isOpen ? AppRoutes.home : AppRoutes.login,
        (_) => false,
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
