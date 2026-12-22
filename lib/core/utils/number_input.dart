/// Lit un nombre saisi avec une virgule ou un point, en chiffres latins ou
/// arabes. Renvoie `null` si le texte est vide ou n'est pas un nombre.
double? parseDecimal(String text) {
  final latin = String.fromCharCodes(
    text.trim().runes.map(
      (rune) => switch (rune) {
        >= 0x0660 && <= 0x0669 => rune - 0x0660 + 0x30,
        0x066B || 0x2C => 0x2E,
        _ => rune,
      },
    ),
  );
  if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(latin)) return null;
  return double.parse(latin);
}

/// Valeur d'un champ de saisie : « 70 » plutôt que « 70.0 ».
String formatDecimal(double? value) {
  if (value == null) return '';
  return value == value.roundToDouble() ? '${value.round()}' : '$value';
}
