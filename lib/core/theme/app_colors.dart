import 'package:material_ui/material_ui.dart';

/// Seul endroit du projet où des couleurs sont écrites en dur.
abstract final class AppColors {
  static const primary = Color(0xFFA4E8B9);
  static const primaryDark = Color(0xFF315C45);
  static const onPrimary = Color(0xFF10231A);

  static const backgroundDark = Color(0xFF111B19);
  static const surfaceDark = Color(0xFF1B2924);
  static const surfaceDarkAlt = Color(0xFF243B32);
  static const textDark = Color(0xFFF5F8F6);
  static const mutedDark = Color(0xFFAABBB4);

  static const backgroundLight = Color(0xFFF5F8F6);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const surfaceLightAlt = Color(0xFFE3EEE7);
  static const textLight = Color(0xFF17211C);
  static const mutedLight = Color(0xFF55665D);

  // Athlète : écran de connexion et démonstrations.
  static const athleteSkin = Color(0xFFD99A73);
  static const athleteSkinShade = Color(0xFFB87A57);
  static const athleteHair = Color(0xFF1E2B26);
  static const athleteTopShade = Color(0xFF7CC596);
  static const athleteMistakeShade = Color(0xFFC25757);
  static const athleteShorts = Color(0xFF3B4C55);
  static const athleteShortsShade = Color(0xFF2A373E);

  static const warning = Color(0xFFF4B860);
  static const error = Color(0xFFE57373);

  /// Rouge plus sombre : `error` manque de contraste sur fond clair.
  static const errorOnLight = Color(0xFFB3403F);
}
