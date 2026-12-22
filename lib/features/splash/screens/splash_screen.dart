import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/widgets/fitlife_logo.dart';
import '../../auth/providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _visible = false;
  Timer? _timer;
  bool _elapsed = false;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
    _timer = Timer(const Duration(milliseconds: 1800), () {
      _elapsed = true;
      _leaveWhenReady();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.watch<AuthProvider>();
    _leaveWhenReady();
  }

  /// Attend la fin de l'animation et la réponse de Firebase sur la session.
  void _leaveWhenReady() {
    final session = context.read<AuthProvider>().session;
    if (_left || !_elapsed || session is SessionUnknown) return;
    _left = true;
    final route = session is SessionSignedOut
        ? AppRoutes.login
        : AppRoutes.home;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pushReplacementNamed(route);
      })
      ..ensureVisualUpdate();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 900);
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, 0.9),
            radius: 1.1,
            colors: [
              theme.colorScheme.primaryContainer,
              theme.colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: AnimatedOpacity(
              opacity: _visible ? 1 : 0,
              duration: duration,
              child: AnimatedScale(
                scale: _visible ? 1 : 0.85,
                duration: duration,
                curve: Curves.easeOutBack,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FitLifeLogo(size: 128),
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.appTagline,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
