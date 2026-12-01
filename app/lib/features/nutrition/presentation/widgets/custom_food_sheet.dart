import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/editorial_primitives.dart';
import '../../domain/nutrition_models.dart';

class CustomFoodSheet extends StatefulWidget {
  const CustomFoodSheet({required this.initialName, super.key});

  final String initialName;

  @override
  State<CustomFoodSheet> createState() => _CustomFoodSheetState();
}

class _CustomFoodSheetState extends State<CustomFoodSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final _servingController = TextEditingController(text: '100');
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController(text: '0');
  final _carbsController = TextEditingController(text: '0');
  final _fatController = TextEditingController(text: '0');

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _servingController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  String? _validateNumber(String? value, {required bool requiredValue}) {
    if (value == null || value.trim().isEmpty) {
      return requiredValue ? 'Required' : null;
    }
    final number = double.tryParse(value.trim());
    if (number == null || !number.isFinite || number < 0) {
      return 'Enter a valid non-negative number';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final servingSizeG = double.parse(_servingController.text.trim());
    final perServing = MacroValues(
      calories: double.parse(_caloriesController.text.trim()),
      proteinG: double.tryParse(_proteinController.text.trim()) ?? 0,
      carbsG: double.tryParse(_carbsController.text.trim()) ?? 0,
      fatG: double.tryParse(_fatController.text.trim()) ?? 0,
    );
    final per100g = perServing.scale(100 / servingSizeG);
    final item = FoodLookupItem(
      externalId: 'custom:${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      source: FoodSource.custom,
      servingSizeG: servingSizeG,
      servingLabel: '1 serving (${servingSizeG.round()}g)',
      defaultBasis: 'per_serving',
      per100g: per100g,
      perServing: perServing,
    );
    Navigator.of(context).pop(item);
  }

  Widget _numberField({
    required String label,
    required String keyName,
    required TextEditingController controller,
    required bool requiredValue,
  }) {
    return TextFormField(
      key: Key(keyName),
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) =>
          _validateNumber(value, requiredValue: requiredValue),
      decoration: InputDecoration(labelText: label, isDense: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SignalTag(label: 'Custom Food · Offline Ready'),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('Add Custom Food', style: textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                'Enter macros for one serving. You can adjust the portion next.',
                style: textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('custom_food_name'),
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a name'
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Food name',
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _numberField(
                      label: 'Serving grams',
                      keyName: 'custom_food_grams',
                      controller: _servingController,
                      requiredValue: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _numberField(
                      label: 'Calories',
                      keyName: 'custom_food_calories',
                      controller: _caloriesController,
                      requiredValue: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _numberField(
                      label: 'Protein (g)',
                      keyName: 'custom_food_protein',
                      controller: _proteinController,
                      requiredValue: false,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _numberField(
                      label: 'Carbs (g)',
                      keyName: 'custom_food_carbs',
                      controller: _carbsController,
                      requiredValue: false,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _numberField(
                      label: 'Fat (g)',
                      keyName: 'custom_food_fat',
                      controller: _fatController,
                      requiredValue: false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('custom_food_continue'),
                  onPressed: _submit,
                  icon: const Icon(Icons.tune_rounded),
                  label: const Text('Adjust Portion'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
