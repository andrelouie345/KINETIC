import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../core/widgets/editorial_primitives.dart';
import '../../profile/application/user_profile_provider.dart';
import '../../workouts/domain/workout_models.dart';

/// 3-step onboarding flow capturing:
/// 1) Primary Goal (`Athletic` / `Lean` / `Calisthenics` / `MMA`)
/// 2) Available Equipment
/// 3) Preferred Units (`kg` / `lb`) & Athlete Display Name
///
/// Persists immediately to Drift and Supabase `public.profiles` so the athlete's
/// very first generated workout is tailored out of the box.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  TrainingDiscipline _selectedGoal = TrainingDiscipline.athletic;
  final Set<String> _selectedEquipment = {
    'Bodyweight',
    'Dumbbells',
    'Kettlebell',
    'Pull-Up Bar',
    'Bench',
    'Cable / Band',
  };
  WeightUnit _selectedUnit = WeightUnit.kg;
  final _nameController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _toggleEquipment(String label) {
    setState(() {
      if (_selectedEquipment.contains(label)) {
        if (label == 'Bodyweight' && _selectedEquipment.length == 1) return;
        _selectedEquipment.remove(label);
      } else {
        _selectedEquipment.add(label);
      }
      if (_selectedEquipment.isEmpty) {
        _selectedEquipment.add('Bodyweight');
      }
    });
  }

  void _applyEquipmentPreset(Set<String> preset) {
    setState(() {
      _selectedEquipment
        ..clear()
        ..addAll(preset);
    });
  }

  Future<void> _complete() async {
    setState(() => _isSaving = true);
    try {
      await ref
          .read(userProfileProvider.notifier)
          .completeOnboarding(
            primaryGoal: _selectedGoal,
            availableEquipment: Set<String>.from(_selectedEquipment),
            preferredUnit: _selectedUnit,
            displayName: _nameController.text.trim().isEmpty
                ? 'Athlete'
                : _nameController.text.trim(),
          );
      if (!mounted) return;
      // Pop back to root so AthleticPerformanceApp swaps Landing -> HomeShell.
      Navigator.of(context).popUntil((route) => route.isFirst);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      key: const Key('onboarding_screen'),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (_step > 0) {
              setState(() => _step -= 1);
            } else {
              Navigator.of(context).pop();
            }
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text('Step 0${_step + 1} of 03'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: LinearProgressIndicator(
            value: (_step + 1) / 3,
            minHeight: 3,
            backgroundColor: colors.hairline,
            valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                key: const Key('onboarding_scroll_view'),
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                children: [
                  if (_step == 0) _buildGoalStep(context),
                  if (_step == 1) _buildEquipmentStep(context),
                  if (_step == 2) _buildUnitsStep(context),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              decoration: BoxDecoration(
                color: colors.canvas,
                border: Border(top: BorderSide(color: colors.hairline)),
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: _step < 2
                      ? const Key('onboard_next_button')
                      : const Key('onboard_finish_button'),
                  onPressed: _isSaving
                      ? null
                      : () {
                          if (_step < 2) {
                            setState(() => _step += 1);
                          } else {
                            _complete();
                          }
                        },
                  child: Text(
                    _isSaving
                        ? 'Tailoring Your Plan...'
                        : (_step < 2 ? 'Continue' : 'Build My First Workout'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalStep(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SignalTag(label: '01 // Primary Goal'),
        const SizedBox(height: 14),
        Text('CHOOSE YOUR\nDISCIPLINE', style: textTheme.displaySmall),
        const SizedBox(height: 8),
        Text(
          'Your generator defaults to proven Foundation staples tailored to '
          'this discipline.',
          style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 22),
        for (final discipline in TrainingDiscipline.values) ...[
          InkWell(
            key: Key('onboard_goal_${discipline.label}'),
            borderRadius: BorderRadius.circular(18),
            onTap: () => setState(() => _selectedGoal = discipline),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _selectedGoal == discipline
                    ? colors.accent
                    : colors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: _selectedGoal == discipline
                      ? colors.accent
                      : colors.hairline,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          discipline.label.toUpperCase(),
                          style: textTheme.titleMedium?.copyWith(
                            color: _selectedGoal == discipline
                                ? colors.onAccent
                                : colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          discipline.tagline,
                          style: textTheme.bodySmall?.copyWith(
                            color: _selectedGoal == discipline
                                ? colors.onAccent.withValues(alpha: 0.85)
                                : colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    _selectedGoal == discipline
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: _selectedGoal == discipline
                        ? colors.onAccent
                        : colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildEquipmentStep(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SignalTag(label: '02 // Available Gear'),
        const SizedBox(height: 14),
        Text('WHAT DO YOU\nTRAIN WITH?', style: textTheme.displaySmall),
        const SizedBox(height: 8),
        Text(
          'Select your gym or home gear. You can change this anytime in '
          'Settings or per session.',
          style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => _applyEquipmentPreset(const {'Bodyweight'}),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              child: const Text('Bodyweight Only'),
            ),
            OutlinedButton(
              onPressed: () => _applyEquipmentPreset(const {
                'Bodyweight',
                'Dumbbells',
                'Kettlebell',
                'Bench',
                'Pull-Up Bar',
              }),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              child: const Text('Home Gym'),
            ),
            OutlinedButton(
              onPressed: () => _applyEquipmentPreset({
                for (final e in EquipmentOption.values) e.label,
              }),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              child: const Text('Full Gym'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        EditorialCard(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final equip in EquipmentOption.values)
                FilterChip(
                  key: Key('onboard_equip_${equip.label}'),
                  selected: _selectedEquipment.contains(equip.label),
                  showCheckmark: false,
                  label: Text(equip.label),
                  onSelected: (_) => _toggleEquipment(equip.label),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUnitsStep(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SignalTag(label: '03 // Units & Profile'),
        const SizedBox(height: 14),
        Text('PREFERRED\nWEIGHT UNITS', style: textTheme.displaySmall),
        const SizedBox(height: 8),
        Text(
          'Weights are stored canonically in kg and converted cleanly across '
          'set logs, e1RM, PRs, and Muscle Heatmap volume totals.',
          style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: _UnitOptionCard(
                key: const Key('onboard_unit_kg'),
                title: 'KILOGRAMS',
                subtitle: 'Metric (kg)',
                selected: _selectedUnit == WeightUnit.kg,
                onTap: () => setState(() => _selectedUnit = WeightUnit.kg),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _UnitOptionCard(
                key: const Key('onboard_unit_lb'),
                title: 'POUNDS',
                subtitle: 'Imperial (lb)',
                selected: _selectedUnit == WeightUnit.lb,
                onTap: () => setState(() => _selectedUnit = WeightUnit.lb),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        EditorialCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ATHLETE DISPLAY NAME (OPTIONAL)',
                style: textTheme.labelSmall,
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('onboard_name_input'),
                controller: _nameController,
                decoration: const InputDecoration(
                  hintText: 'e.g. Jordan, Alex, Kai...',
                  isDense: true,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UnitOptionCard extends StatelessWidget {
  const _UnitOptionCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected ? colors.accent : colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? colors.accent : colors.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                color: selected ? colors.onAccent : colors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: textTheme.bodySmall?.copyWith(
                color: selected
                    ? colors.onAccent.withValues(alpha: 0.85)
                    : colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
