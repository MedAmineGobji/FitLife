import 'map_reader.dart';
import 'user_record.dart';

enum MealType { breakfast, lunch, dinner, snack }

/// Document `nutrition_entries/{id}`. `calories` est le total de l'entrée,
/// et non la valeur d'une portion.
class NutritionEntry implements UserRecord {
  const NutritionEntry({
    required this.id,
    required this.userId,
    required this.mealType,
    required this.foodName,
    required this.calories,
    required this.quantity,
    required this.consumedAt,
  });

  factory NutritionEntry.fromMap(String id, Map<String, dynamic> map) =>
      NutritionEntry(
        id: id,
        userId: map['userId'] as String,
        mealType: MealType.values.byName(map['mealType'] as String),
        foodName: map['foodName'] as String,
        calories: map.integer('calories'),
        quantity: map.decimal('quantity'),
        consumedAt: map.date('consumedAt'),
      );

  @override
  final String id;
  @override
  final String userId;
  final MealType mealType;
  final String foodName;
  final int calories;
  final double quantity;
  final DateTime consumedAt;

  @override
  Map<String, dynamic> toMap() => {
    'userId': userId,
    'mealType': mealType.name,
    'foodName': foodName,
    'calories': calories,
    'quantity': quantity,
    'consumedAt': consumedAt,
  };
}
