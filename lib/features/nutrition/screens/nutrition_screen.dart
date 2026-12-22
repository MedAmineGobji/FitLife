import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/widgets/upcoming_view.dart';

class NutritionScreen extends StatelessWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.navNutrition)),
    body: const UpcomingView(icon: Icons.restaurant_rounded, step: 8),
  );
}
