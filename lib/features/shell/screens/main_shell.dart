import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/widgets/messages.dart';
import '../../notifications/notification_target.dart';
import '../../notifications/providers/notification_provider.dart';
import '../widgets/app_drawer.dart';

enum ShellTab { home, workouts, progress, profile }

/// Accès aux onglets et au menu depuis n'importe quel écran d'onglet.
class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required this.shell, required super.child});

  final MainShellState shell;

  static MainShellState of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShellScope>()!.shell;

  @override
  bool updateShouldNotify(ShellScope oldWidget) => false;
}

/// Quatre onglets, chacun avec son navigateur : l'état est conservé quand on
/// passe de l'un à l'autre.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialTab = ShellTab.home});

  final ShellTab initialTab;

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _navigators = {
    for (final tab in ShellTab.values) tab: GlobalKey<NavigatorState>(),
  };
  final _heroControllers = {
    for (final tab in ShellTab.values)
      tab: MaterialApp.createMaterialHeroController(),
  };
  late ShellTab _current = widget.initialTab;

  late final _notifications = context.read<NotificationProvider>();

  @override
  void initState() {
    super.initState();
    _notifications.addListener(_openPending);
    // Une notification a pu lancer l'application avant cet écran.
    WidgetsBinding.instance.addPostFrameCallback((_) => _openPending());
  }

  void _openPending() {
    if (!mounted) return;
    final target = _notifications.takePending();
    if (target != null) _openTarget(target);
  }

  void _openTarget(NotificationTarget target) {
    final navigator = Navigator.of(context);
    RouteSettings? top;
    navigator.popUntil((route) {
      if (route is PopupRoute) return false;
      top = route.settings;
      return true;
    });
    if (top?.name == AppRoutes.activeWorkout) {
      showMessage(context, context.l10n.notificationDuringWorkout);
      return;
    }
    final tab = switch (target.route) {
      AppRoutes.home => ShellTab.home,
      AppRoutes.workouts => ShellTab.workouts,
      AppRoutes.progress => ShellTab.progress,
      _ => null,
    };
    if (tab != null) {
      navigator.popUntil((route) => route.isFirst);
      open(tab);
      return;
    }
    // Déjà à l'écran, ex. la séance que l'on vient de terminer.
    final arguments = top?.arguments;
    final isShown =
        top?.name == target.route &&
        (arguments is! WorkoutSummaryArgs || arguments.workoutId == target.id);
    if (!isShown) {
      navigator.pushNamed(target.route, arguments: target.arguments);
    }
  }

  @override
  void dispose() {
    _notifications.removeListener(_openPending);
    for (final controller in _heroControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void openDrawer() => _scaffoldKey.currentState?.openDrawer();

  /// Affiche un onglet et, si demandé, y ouvre une route.
  void open(ShellTab tab, {String? route, Object? arguments}) {
    final navigator = _navigators[tab]!.currentState;
    if (tab == _current || route != null) {
      navigator?.popUntil((route) => route.isFirst);
    }
    setState(() => _current = tab);
    if (route != null) navigator?.pushNamed(route, arguments: arguments);
  }

  /// Retour Android : écran précédent, puis Accueil, puis fermeture.
  Future<void> _handleBack() async {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState!.closeDrawer();
    } else if (await _navigators[_current]!.currentState!.maybePop()) {
      return;
    } else if (_current != ShellTab.home) {
      open(ShellTab.home);
    } else {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: ShellScope(
        shell: this,
        child: Scaffold(
          key: _scaffoldKey,
          drawer: AppDrawer(current: _current),
          body: IndexedStack(
            index: _current.index,
            children: [
              for (final tab in ShellTab.values)
                // Coupe animations et Hero des onglets masqués.
                TickerMode(
                  enabled: tab == _current,
                  child: HeroControllerScope(
                    controller: _heroControllers[tab]!,
                    child: Navigator(
                      key: _navigators[tab],
                      onGenerateRoute: (settings) =>
                          AppRouter.tab(tab, settings),
                    ),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _current.index,
            onTap: (index) => open(ShellTab.values[index]),
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.home_outlined),
                activeIcon: const Icon(Icons.home_rounded),
                label: l10n.navHome,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.fitness_center_outlined),
                activeIcon: const Icon(Icons.fitness_center_rounded),
                label: l10n.navWorkouts,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.insights_outlined),
                activeIcon: const Icon(Icons.insights_rounded),
                label: l10n.navProgress,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person_outline_rounded),
                activeIcon: const Icon(Icons.person_rounded),
                label: l10n.navProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
