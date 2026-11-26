import 'package:flutter_test/flutter_test.dart';

import 'package:fitcoach_ai/nutrition_calculator.dart';

void main() {
  Map<String, double> calculate(double grams) {
    return NutritionCalculator.calculate(
      amountGrams: grams,
      caloriesPer100g: 165.0,
      proteinPer100g: 31.0,
      carbsPer100g: 0.0,
      fatPer100g: 3.6,
    );
  }

  group('NutritionCalculator', () {
    test('100g 기준 영양성분 계산', () {
      final result = calculate(100);

      expect(result['calories'], 165.0);
      expect(result['protein'], 31.0);
      expect(result['carbs'], 0.0);
      expect(result['fat'], 3.6);
    });

    test('200g 영양성분 계산', () {
      final result = calculate(200);

      expect(result['calories'], 330.0);
      expect(result['protein'], 62.0);
      expect(result['carbs'], 0.0);
      expect(result['fat'], 7.2);
    });

    test('50g 영양성분 계산', () {
      final result = calculate(50);

      expect(result['calories'], 82.5);
      expect(result['protein'], 15.5);
      expect(result['carbs'], 0.0);
      expect(result['fat'], 1.8);
    });

    test('소수점 섭취량 계산', () {
      final result = calculate(12.5);

      expect(result['calories'], closeTo(20.625, 0.000001));
      expect(result['protein'], closeTo(3.875, 0.000001));
      expect(result['fat'], closeTo(0.45, 0.000001));
    });

    test('탄수화물 계산', () {
      final result = NutritionCalculator.calculate(
        amountGrams: 150,
        caloriesPer100g: 130,
        proteinPer100g: 2.7,
        carbsPer100g: 28.2,
        fatPer100g: 0.3,
      );

      expect(result['carbs'], closeTo(42.3, 0.000001));
    });

    test('섭취량 0g 입력 차단', () {
      expect(() => calculate(0), throwsArgumentError);
    });

    test('음수 섭취량 입력 차단', () {
      expect(() => calculate(-100), throwsArgumentError);
    });

    test('유효하지 않은 섭취량 입력 차단', () {
      expect(() => calculate(double.nan), throwsArgumentError);
      expect(() => calculate(double.infinity), throwsArgumentError);
    });

    test('음수 영양성분 입력 차단', () {
      expect(
        () => NutritionCalculator.calculate(
          amountGrams: 100,
          caloriesPer100g: -165,
          proteinPer100g: 31,
          carbsPer100g: 0,
          fatPer100g: 3.6,
        ),
        throwsArgumentError,
      );
    });
  });
}
