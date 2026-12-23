import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/localization/l10n_extensions.dart';
import '../../data/services/ad_service.dart';

/// Bannière signalée comme publicité. N'occupe aucune place tant qu'aucune
/// annonce n'est chargée.
class AdBanner extends StatefulWidget {
  const AdBanner({super.key});

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  LoadedBanner? _banner;
  int? _width;

  Future<void> _load(int width) async {
    final service = context.read<AdService?>();
    if (service == null) return;
    _width = width;
    final banner = await service.loadBanner(width);
    // L'écran a pu se fermer ou tourner pendant le chargement.
    if (!mounted || width != _width) {
      banner?.dispose();
      return;
    }
    setState(() {
      _banner?.dispose();
      _banner = banner;
    });
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Les onglets masqués sont construits aussi : on n'y charge rien.
    final isVisible = TickerMode.valuesOf(context).enabled;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.truncate();
        if (isVisible && width != _width) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && width != _width) _load(width);
          });
        }
        final banner = _banner;
        if (banner == null || banner.size.width > width) {
          return const SizedBox.shrink();
        }
        final theme = Theme.of(context);
        return Padding(
          // Éloignée des boutons, pour éviter les appuis involontaires.
          padding: const EdgeInsets.only(top: 24),
          child: Column(
            children: [
              Text(
                context.l10n.adLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox.fromSize(size: banner.size, child: banner.child),
            ],
          ),
        );
      },
    );
  }
}
