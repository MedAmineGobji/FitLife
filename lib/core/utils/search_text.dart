const _accents = {
  'à': 'a', 'â': 'a', 'ä': 'a', 'á': 'a', 'ç': 'c', 'é': 'e', 'è': 'e', //
  'ê': 'e', 'ë': 'e', 'î': 'i', 'ï': 'i', 'í': 'i', 'ô': 'o', 'ö': 'o',
  'ó': 'o', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ú': 'u', 'œ': 'oe', '’': "'",
  // Arabe : formes de l'alif, ta marbuta et alif maqsura.
  'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ة': 'ه', 'ى': 'ي',
};

/// Accents combinés, voyelles brèves arabes et tatweel.
final _marks = RegExp('[\u0300-\u036F\u0640\u064B-\u0652]');

/// Forme simplifiée pour la recherche : « etirement » trouve « Étirement ».
String searchKey(String text) => text
    .trim()
    .toLowerCase()
    .replaceAll(_marks, '')
    .split('')
    .map((letter) => _accents[letter] ?? letter)
    .join();
