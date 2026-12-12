import 'package:rizqmart/features/data/model/main/ingredient_model.dart';
import 'package:rizqmart/features/domain/entities/main/cook_tonight_result_entity.dart';

class CookTonightResponseModel extends CookTonightResultEntity {
  /// Matches the limit asked for in the prompt.
  static const int maxIngredients = 10;

  const CookTonightResponseModel({
    required super.dishName,
    required super.servings,
    required super.ingredients,
  });

  factory CookTonightResponseModel.fromIngredientList({
    required String dishName,
    required int servings,
    required List<dynamic> json,
  }) {
    return CookTonightResponseModel(
      dishName: dishName,
      servings: servings,
      // Skip malformed AI entries instead of failing the whole list.
      ingredients: json
          .whereType<Map<String, dynamic>>()
          .where((e) =>
              e['name'] is String && (e['name'] as String).trim().isNotEmpty)
          .take(maxIngredients)
          .map(IngredientModel.fromJson)
          .toList(),
    );
  }
}
