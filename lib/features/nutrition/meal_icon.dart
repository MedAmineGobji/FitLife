import 'package:material_ui/material_ui.dart';

import '../../data/models/nutrition_entry.dart';

IconData mealIcon(MealType meal) => switch (meal) {
  MealType.breakfast => Icons.free_breakfast_rounded,
  MealType.lunch => Icons.lunch_dining_rounded,
  MealType.dinner => Icons.dinner_dining_rounded,
  MealType.snack => Icons.cookie_rounded,
};
