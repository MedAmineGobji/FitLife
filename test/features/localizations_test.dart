import 'package:fitlife/app.dart';
import 'package:fitlife/core/routing/app_routes.dart';
import 'package:fitlife/data/data_source.dart';
import 'package:fitlife/features/home/screens/home_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Le fichier généré change selon la version de Flutter : l'application ne
  // doit pas en dépendre pour les textes de Material.
  for (final language in ['fr', 'en', 'ar']) {
    testWidgets('textes de Material disponibles en $language', (tester) async {
      rootBundle.clear();
      SharedPreferences.setMockInitialValues({'preferredLanguage': language});
      final preferences = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        FitLifeApp(
          preferences: preferences,
          data: AppData(local: DataSource.local(preferences)),
          initialRoute: AppRoutes.home,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final context = tester.element(find.byType(HomeScreen));
      expect(
        Localizations.of<MaterialLocalizations>(context, MaterialLocalizations),
        isNotNull,
      );
      expect(
        Directionality.of(context),
        language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
    });
  }
}
