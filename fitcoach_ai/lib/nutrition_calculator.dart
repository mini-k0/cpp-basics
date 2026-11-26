class NutritionCalculator {
  static Map<String, double> calculate({
    required double amountGrams,
    required double caloriesPer100g,
    required double proteinPer100g,
    required double carbsPer100g,
    required double fatPer100g,
  }) {
    if (!amountGrams.isFinite || amountGrams <= 0) {
      throw ArgumentError('섭취량은 0보다 커야 합니다.');
    }

    final nutrients = [
      caloriesPer100g,
      proteinPer100g,
      carbsPer100g,
      fatPer100g,
    ];

    if (nutrients.any((value) => !value.isFinite || value < 0)) {
      throw ArgumentError('올바르지 않은 영양성분입니다.');
    }

    final ratio = amountGrams / 100;

    return {
      'calories': caloriesPer100g * ratio,
      'protein': proteinPer100g * ratio,
      'carbs': carbsPer100g * ratio,
      'fat': fatPer100g * ratio,
    };
  }
}
