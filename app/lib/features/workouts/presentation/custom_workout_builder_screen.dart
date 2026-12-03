import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/widgets/editorial_primitives.dart';
import '../../profile/application/user_profile_provider.dart';
import '../application/custom_workouts_provider.dart';
import '../application/workout_providers.dart';
import '../application/workout_timers_controller.dart';
import '../domain/workout_generator.dart';
import '../domain/workout_models.dart';

/// Kinetic Editorial screen for creating, editing, and reordering custom
/// workout routines backed by Drift & synced to Supabase.
class CustomWorkoutBuilderScreen extends ConsumerStatefulWidget {
  const CustomWorkoutBuilderScreen({this.existingRoutine, super.key});

  final CustomWorkoutRoutine? existingRoutine;

  @override
  ConsumerState<CustomWorkoutBuilderScreen> createState() =>
      _CustomWorkoutBuilderScreenState();
}

class _CustomWorkoutBuilderScreenState
    extends ConsumerState<CustomWorkoutBuilderScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late TrainingDiscipline _discipline;
  late List<CustomWorkoutSlot> _slots;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingRoutine;
    final profile = ref.read(userProfileProvider);
    _titleController = TextEditingController(text: existing?.title ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _discipline = existing?.discipline ?? profile.primaryDiscipline;
    _slots = existing != null
        ? List<CustomWorkoutSlot>.from(existing.slots)
        : <CustomWorkoutSlot>[];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _openExercisePicker() async {
    final picked = await showModalBottomSheet<ExerciseItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _ExercisePickerSheet(),
    );
    if (picked == null || !mounted) return;

    final defaultRest = ref.read(userProfileProvider).defaultRestSeconds;
    setState(() {
      _slots.add(
        CustomWorkoutSlot(
          id: IdGenerator.uuidV4(),
          exercise: picked,
          targetSets: 3,
          targetReps: _discipline.defaultReps,
          roundSeconds: picked.defaultRoundSeconds,
          restSeconds: picked.trackingType == ExerciseTrackingType.timedRounds
              ? 60
              : defaultRest,
        ),
      );
    });
  }

  void _updateSlot(int index, CustomWorkoutSlot updated) {
    setState(() {
      _slots[index] = updated;
    });
  }

  void _removeSlot(int index) {
    setState(() {
      _slots.removeAt(index);
    });
  }

  void _reorderSlots(int oldIndex, int targetIndex) {
    setState(() {
      final moved = _slots.removeAt(oldIndex);
      _slots.insert(targetIndex, moved);
    });
  }

  Future<void> _saveRoutine() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Give your routine a title first.')),
      );
      return;
    }
    if (_slots.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one exercise to save.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref
          .read(customWorkoutControllerProvider)
          .saveRoutine(
            existingId: widget.existingRoutine?.id,
            title: title,
            discipline: _discipline,
            slots: _slots,
            notes: _notesController.text,
          );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isEditing = widget.existingRoutine != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Custom Routine' : 'New Custom Routine'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: colors.hairline),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              children: [
                const TechnicalCalloutLine(
                  index: '01',
                  label: 'Routine Setup',
                  trailing: 'Custom',
                ),
                const SizedBox(height: 12),
                EditorialCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        key: const Key('custom_workout_title_input'),
                        controller: _titleController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Routine Name',
                          hintText:
                              'e.g. Heavy Push & Core, Fight Camp Circuit',
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text('DISCIPLINE TAG', style: textTheme.labelSmall),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final d in TrainingDiscipline.values)
                            ChoiceChip(
                              key: Key('custom_discipline_${d.label}'),
                              label: Text(d.label),
                              selected: _discipline == d,
                              showCheckmark: false,
                              onSelected: (_) =>
                                  setState(() => _discipline = d),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        key: const Key('custom_workout_notes_input'),
                        controller: _notesController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Session Notes (Optional)',
                          hintText: 'Tempo cues, warm-up targets, or conditioning pace...',
                          isDense: true,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                TechnicalCalloutLine(
                  index: '02',
                  label: 'Exercise Sequence',
                  trailing: '${_slots.length} Added',
                ),
                const SizedBox(height: 12),
                if (_slots.isEmpty)
                  EditorialCard(
                    child: Column(
                      children: [
                        Icon(
                          Icons.playlist_add_rounded,
                          size: 30,
                          color: colors.accent,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'NO EXERCISES ADDED YET',
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tap "+ Add Exercise" below to pick weighted lifts, '
                          'bodyweight movements, or timed MMA rounds.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ReorderableListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    buildDefaultDragHandles: false,
                    onReorderItem: _reorderSlots,
                    itemCount: _slots.length,
                    itemBuilder: (context, index) {
                      final slot = _slots[index];
                      return Padding(
                        key: ValueKey(slot.id),
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _CustomExerciseSlotCard(
                          index: index,
                          slot: slot,
                          canMoveUp: index > 0,
                          canMoveDown: index < _slots.length - 1,
                          onMoveUp: () => _reorderSlots(index, index - 1),
                          onMoveDown: () => _reorderSlots(index, index + 1),
                          onUpdate: (next) => _updateSlot(index, next),
                          onRemove: () => _removeSlot(index),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.hairline)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('custom_add_exercise_button'),
                      onPressed: _openExercisePicker,
                      icon: Icon(
                        Icons.add_rounded,
                        size: 18,
                        color: colors.accent,
                      ),
                      label: const Text('Add Exercise'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      key: const Key('save_custom_workout_button'),
                      onPressed: _isSaving ? null : _saveRoutine,
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: Text(_isSaving ? 'Saving...' : 'Save Routine'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomExerciseSlotCard extends StatelessWidget {
  const _CustomExerciseSlotCard({
    required this.index,
    required this.slot,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onUpdate,
    required this.onRemove,
  });

  final int index;
  final CustomWorkoutSlot slot;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final ValueChanged<CustomWorkoutSlot> onUpdate;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isTimed =
        slot.exercise.trackingType == ExerciseTrackingType.timedRounds;

    return EditorialCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Icon(
                    Icons.drag_indicator_rounded,
                    size: 20,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              Text(
                '${index + 1}'.padLeft(2, '0'),
                style: textTheme.labelSmall?.copyWith(color: colors.accent),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slot.exercise.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall,
                    ),
                    Text(
                      '${slot.exercise.primaryMuscleLabel} · ${slot.exercise.trackingType.label}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: Key('custom_slot_up_$index'),
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.keyboard_arrow_up_rounded,
                  size: 18,
                  color: canMoveUp ? colors.textPrimary : colors.hairline,
                ),
                onPressed: canMoveUp ? onMoveUp : null,
              ),
              IconButton(
                key: Key('custom_slot_down_$index'),
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: canMoveDown ? colors.textPrimary : colors.hairline,
                ),
                onPressed: canMoveDown ? onMoveDown : null,
              ),
              IconButton(
                key: Key('custom_slot_remove_$index'),
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.close_rounded, size: 18, color: colors.danger),
                onPressed: onRemove,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StepperChip(
                  label: isTimed ? 'ROUNDS' : 'SETS',
                  valueLabel: '${slot.targetSets}',
                  onDecrement: slot.targetSets > 1
                      ? () => onUpdate(
                          slot.copyWith(targetSets: slot.targetSets - 1),
                        )
                      : null,
                  onIncrement: slot.targetSets < 12
                      ? () => onUpdate(
                          slot.copyWith(targetSets: slot.targetSets + 1),
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: isTimed
                    ? _StepperChip(
                        label: 'ROUND TIME',
                        valueLabel: WorkoutTimersNotifier.formatShortClock(
                          slot.roundSeconds,
                        ),
                        onDecrement: slot.roundSeconds > 30
                            ? () => onUpdate(
                                slot.copyWith(
                                  roundSeconds: (slot.roundSeconds - 30).clamp(
                                    30,
                                    600,
                                  ),
                                ),
                              )
                            : null,
                        onIncrement: slot.roundSeconds < 600
                            ? () => onUpdate(
                                slot.copyWith(
                                  roundSeconds: (slot.roundSeconds + 30).clamp(
                                    30,
                                    600,
                                  ),
                                ),
                              )
                            : null,
                      )
                    : _StepperChip(
                        label: 'REPS',
                        valueLabel: '${slot.targetReps}',
                        onDecrement: slot.targetReps > 1
                            ? () => onUpdate(
                                slot.copyWith(targetReps: slot.targetReps - 1),
                              )
                            : null,
                        onIncrement: slot.targetReps < 50
                            ? () => onUpdate(
                                slot.copyWith(targetReps: slot.targetReps + 1),
                              )
                            : null,
                      ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StepperChip(
                  label: 'REST',
                  valueLabel: '${slot.restSeconds}s',
                  onDecrement: slot.restSeconds > 30
                      ? () => onUpdate(
                          slot.copyWith(
                            restSeconds: (slot.restSeconds - 15).clamp(30, 240),
                          ),
                        )
                      : null,
                  onIncrement: slot.restSeconds < 240
                      ? () => onUpdate(
                          slot.copyWith(
                            restSeconds: (slot.restSeconds + 15).clamp(30, 240),
                          ),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepperChip extends StatelessWidget {
  const _StepperChip({
    required this.label,
    required this.valueLabel,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String label;
  final String valueLabel;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: colors.canvas,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.hairline),
      ),
      child: Column(
        children: [
          Text(label, style: textTheme.labelSmall?.copyWith(fontSize: 9)),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: onDecrement,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(
                    Icons.remove_rounded,
                    size: 16,
                    color: onDecrement != null
                        ? colors.textPrimary
                        : colors.hairline,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  valueLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              InkWell(
                onTap: onIncrement,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(
                    Icons.add_rounded,
                    size: 16,
                    color: onIncrement != null
                        ? colors.accent
                        : colors.hairline,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExercisePickerSheet extends ConsumerStatefulWidget {
  const _ExercisePickerSheet();

  @override
  ConsumerState<_ExercisePickerSheet> createState() =>
      _ExercisePickerSheetState();
}

class _ExercisePickerSheetState extends ConsumerState<_ExercisePickerSheet> {
  String _query = '';
  MuscleGroupFilter _selectedGroup = MuscleGroupFilter.fullBody;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final catalogAsync = ref.watch(exerciseCatalogProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.hairline,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const SignalTag(label: 'Exercise Library'),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Text('Pick an Exercise', style: textTheme.headlineSmall),
            const SizedBox(height: 10),
            TextField(
              key: const Key('custom_picker_search'),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search bench, squat, pull-up, shadowbox...',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: colors.textSecondary,
                ),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final group in MuscleGroupFilter.values) ...[
                    ChoiceChip(
                      label: Text(
                        group == MuscleGroupFilter.fullBody
                            ? 'All'
                            : group.label,
                      ),
                      selected: _selectedGroup == group,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _selectedGroup = group),
                    ),
                    const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: catalogAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(child: Text('Error: $err')),
                data: (catalog) {
                  final filtered = catalog.where((ex) {
                    if (_selectedGroup != MuscleGroupFilter.fullBody &&
                        !WorkoutEngine.matchesSingleGroup(ex, _selectedGroup)) {
                      return false;
                    }
                    if (_query.isEmpty) return true;
                    return ex.name.toLowerCase().contains(_query) ||
                        ex.primaryMuscleLabel.toLowerCase().contains(_query) ||
                        ex.category.toLowerCase().contains(_query);
                  }).toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Text(
                        'No exercises match "$_query".',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    controller: scrollController,
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, idx) {
                      final ex = filtered[idx];
                      return ListTile(
                        key: Key('pick_exercise_${ex.id}'),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        title: Text(ex.name, style: textTheme.titleSmall),
                        subtitle: Text(
                          '${ex.primaryMuscleLabel} · ${ex.trackingType.label}',
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        trailing: Icon(
                          Icons.add_circle_outline_rounded,
                          color: colors.accent,
                        ),
                        onTap: () => Navigator.of(context).pop(ex),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
