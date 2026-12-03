import 'package:flutter/material.dart';

import 'workout_database.dart';

class CustomFoodPage extends StatefulWidget {
  const CustomFoodPage({super.key});

  @override
  State<CustomFoodPage> createState() => _CustomFoodPageState();
}

class _CustomFoodPageState extends State<CustomFoodPage> {
  final nameController = TextEditingController();
  final caloriesController = TextEditingController();
  final proteinController = TextEditingController();
  final carbsController = TextEditingController();
  final fatController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    nameController.dispose();
    caloriesController.dispose();
    proteinController.dispose();
    carbsController.dispose();
    fatController.dispose();
    super.dispose();
  }

  Future<void> saveCustomFood() async {
    if (_isSaving) return;

    final name = nameController.text.trim();

    final calories = double.tryParse(caloriesController.text.trim());

    final protein = double.tryParse(proteinController.text.trim());

    final carbs = double.tryParse(carbsController.text.trim());

    final fat = double.tryParse(fatController.text.trim());

    if (name.isEmpty ||
        calories == null ||
        protein == null ||
        carbs == null ||
        fat == null ||
        !calories.isFinite ||
        !protein.isFinite ||
        !carbs.isFinite ||
        !fat.isFinite ||
        calories < 0 ||
        protein < 0 ||
        carbs < 0 ||
        fat < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('식품 이름과 올바른 영양성분을 입력해 주세요.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await WorkoutDatabase.insertFood(
        name: name,
        caloriesPer100g: calories,
        proteinPer100g: protein,
        carbsPer100g: carbs,
        fatPer100g: fat,
        source: 'custom',
        isCustom: true,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('식품 등록 실패: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Widget buildNutrientField({
    required TextEditingController controller,
    required String label,
    required String unit,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffixText: unit,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        textInputAction: TextInputAction.next,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('새 식품 등록')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: '식품 이름',
                hintText: '예: 단백질 쉐이크',
                prefixIcon: Icon(Icons.restaurant),
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 24),

            const Text(
              '100g당 영양성분',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            const Text('식품 100g을 기준으로 영양성분을 입력해 주세요.'),
            const SizedBox(height: 16),

            buildNutrientField(
              controller: caloriesController,
              label: '칼로리',
              unit: 'kcal',
              icon: Icons.local_fire_department,
            ),

            buildNutrientField(
              controller: proteinController,
              label: '단백질',
              unit: 'g',
              icon: Icons.fitness_center,
            ),

            buildNutrientField(
              controller: carbsController,
              label: '탄수화물',
              unit: 'g',
              icon: Icons.grain,
            ),

            buildNutrientField(
              controller: fatController,
              label: '지방',
              unit: 'g',
              icon: Icons.water_drop,
            ),

            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : saveCustomFood,
                icon: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(_isSaving ? '등록 중...' : '식품 등록'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
