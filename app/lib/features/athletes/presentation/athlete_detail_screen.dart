import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/editorial_primitives.dart';
import '../../../core/widgets/kinetic_gradient_hero.dart';
import '../../workouts/application/active_workout_controller.dart';
import '../../workouts/application/workout_providers.dart';
import '../../workouts/presentation/active_workout_screen.dart';
import '../application/athlete_providers.dart';
import '../domain/athlete_models.dart';
import 'widgets/reality_scaler_toggle.dart';

/// Detailed Famous Athlete Blueprint screen with interactive Reality Scaler,
/// optional Athlete Fueling Split breakdown, and 1-tap launch into the
/// Offline-First Active Workout Player.
class AthleteDetailScreen extends ConsumerStatefulWidget {
  const AthleteDetailScreen({required this.athlete, super.key});

  final AthleteProfile athlete;

  @override
  ConsumerState<AthleteDetailScreen> createState() =>
      _AthleteDetailScreenState();
}

class _AthleteDetailScreenState extends ConsumerState<AthleteDetailScreen> {
  late bool _showFueling;

  @override
  void initState() {
    super.initState();
    _showFueling = ref.read(athleteHubProvider).showFuelingSplits;
  }

  Future<void> _launchDay(AthleteProgramDay day, RealityTier tier) async {
    final catalog = await ref.read(exerciseCatalogProvider.future);
    final plan = widget.athlete.buildWorkoutPlanForDay(
      day: day,
      tier: tier,
      catalog: catalog,
    );
    await ref.read(activeWorkoutProvider.notifier).startSession(plan);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ActiveWorkoutScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final tier = ref.watch(athleteHubProvider.select((s) => s.realityTier));
    final volMult = widget.athlete.volumeMultiplierFor(tier);
    final restMult = widget.athlete.restMultiplierFor(tier);
    final scaledFuel = widget.athlete.fuelingSplit.scaledForTier(tier);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.athlete.athleteName),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: colors.hairline),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 860;
          final horizontalPad = isWide ? 32.0 : 20.0;

          final heroCard = KineticGradientHero(
            height: isWide ? 220 : 196,
            imageUrl: widget.athlete.imageUrl ?? widget.athlete.heroImageUrl,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.hairline),
            photoAlignment: const Alignment(0, -0.22),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    SignalTag(label: widget.athlete.discipline.label),
                    const SizedBox(width: 8),
                    SignalTag(
                      label:
                          '${widget.athlete.durationWeeks}W · ${widget.athlete.daysPerWeek}D/W',
                      muted: true,
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.athlete.athleteName.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.displaySmall?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.athlete.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );

          final leftOverview = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heroCard,
              const SizedBox(height: 14),
              Text(
                widget.athlete.summary,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              RealityScalerToggle(
                selectedTier: tier,
                onChanged: (next) =>
                    ref.read(athleteHubProvider.notifier).setRealityTier(next),
              ),
              if (widget.athlete.fuelingSplit.isAvailable) ...[
                const SizedBox(height: 20),
                const TechnicalCalloutLine(
                  index: '02',
                  label: 'Optional Fueling Split',
                  trailing: 'Opt-In',
                ),
                const SizedBox(height: 12),
                EditorialCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Athlete Fueling Split',
                                  style: textTheme.titleMedium,
                                ),
                                Text(
                                  'Optional macro & timing template scaled for ${tier.label}.',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            key: const Key('athlete_fueling_toggle'),
                            value: _showFueling,
                            activeTrackColor: colors.accent,
                            onChanged: (value) =>
                                setState(() => _showFueling = value),
                          ),
                        ],
                      ),
                      if (_showFueling) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Divider(),
                        ),
                        Row(
                          children: [
                            _MacroStat(
                              label: 'DAILY KCAL',
                              value: '${scaledFuel.dailyCalories}',
                              accent: true,
                            ),
                            _MacroStat(
                              label: 'PROTEIN',
                              value: '${scaledFuel.proteinG}g',
                            ),
                            _MacroStat(
                              label: 'CARBS',
                              value: '${scaledFuel.carbsG}g',
                            ),
                            _MacroStat(
                              label: 'FAT',
                              value: '${scaledFuel.fatG}g',
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _FuelNoteRow(
                          label: 'PRE-SESSION',
                          text: scaledFuel.preWorkout,
                        ),
                        const SizedBox(height: 8),
                        _FuelNoteRow(
                          label: 'POST-SESSION',
                          text: scaledFuel.postWorkout,
                        ),
                        const SizedBox(height: 8),
                        _FuelNoteRow(
                          label: 'HYDRATION',
                          text: '${scaledFuel.hydrationLiters} L / day target',
                        ),
                        if (scaledFuel.notes.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(scaledFuel.notes, style: textTheme.bodySmall),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );

          final rightSplit = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TechnicalCalloutLine(
                index: '01',
                label: 'Scaled Training Split',
                trailing: '${tier.label} ${(volMult * 100).round()}%',
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < widget.athlete.days.length; i++) ...[
                _ScaledDayCard(
                  dayIndex: i,
                  day: widget.athlete.days[i],
                  volMult: volMult,
                  restMult: restMult,
                  tier: tier,
                  onLaunch: () => _launchDay(widget.athlete.days[i], tier),
                ),
                const SizedBox(height: 14),
              ],
            ],
          );

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPad,
                  16,
                  horizontalPad,
                  40,
                ),
                children: isWide
                    ? [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 5, child: leftOverview),
                            const SizedBox(width: 24),
                            Expanded(flex: 6, child: rightSplit),
                          ],
                        ),
                      ]
                    : [
                        heroCard,
                        const SizedBox(height: 14),
                        Text(
                          widget.athlete.summary,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 18),
                        RealityScalerToggle(
                          selectedTier: tier,
                          onChanged: (next) => ref
                              .read(athleteHubProvider.notifier)
                              .setRealityTier(next),
                        ),
                        const SizedBox(height: 22),
                        rightSplit,
                        if (widget.athlete.fuelingSplit.isAvailable) ...[
                          const SizedBox(height: 8),
                          const TechnicalCalloutLine(
                            index: '02',
                            label: 'Optional Fueling Split',
                            trailing: 'Opt-In',
                          ),
                          const SizedBox(height: 12),
                          EditorialCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Athlete Fueling Split',
                                            style: textTheme.titleMedium,
                                          ),
                                          Text(
                                            'Optional macro & timing template scaled for ${tier.label}.',
                                            style: textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Switch.adaptive(
                                      key: const Key('athlete_fueling_toggle'),
                                      value: _showFueling,
                                      activeTrackColor: colors.accent,
                                      onChanged: (value) =>
                                          setState(() => _showFueling = value),
                                    ),
                                  ],
                                ),
                                if (_showFueling) ...[
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 14),
                                    child: Divider(),
                                  ),
                                  Row(
                                    children: [
                                      _MacroStat(
                                        label: 'DAILY KCAL',
                                        value: '${scaledFuel.dailyCalories}',
                                        accent: true,
                                      ),
                                      _MacroStat(
                                        label: 'PROTEIN',
                                        value: '${scaledFuel.proteinG}g',
                                      ),
                                      _MacroStat(
                                        label: 'CARBS',
                                        value: '${scaledFuel.carbsG}g',
                                      ),
                                      _MacroStat(
                                        label: 'FAT',
                                        value: '${scaledFuel.fatG}g',
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  _FuelNoteRow(
                                    label: 'PRE-SESSION',
                                    text: scaledFuel.preWorkout,
                                  ),
                                  const SizedBox(height: 8),
                                  _FuelNoteRow(
                                    label: 'POST-SESSION',
                                    text: scaledFuel.postWorkout,
                                  ),
                                  const SizedBox(height: 8),
                                  _FuelNoteRow(
                                    label: 'HYDRATION',
                                    text:
                                        '${scaledFuel.hydrationLiters} L / day target',
                                  ),
                                  if (scaledFuel.notes.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    Text(
                                      scaledFuel.notes,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ScaledDayCard extends StatelessWidget {
  const _ScaledDayCard({
    required this.dayIndex,
    required this.day,
    required this.volMult,
    required this.restMult,
    required this.tier,
    required this.onLaunch,
  });

  final int dayIndex;
  final AthleteProgramDay day;
  final double volMult;
  final double restMult;
  final RealityTier tier;
  final VoidCallback onLaunch;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return EditorialCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SignalTag(label: 'Day 0${day.dayNumber}', muted: true),
              const SizedBox(width: 10),
              Expanded(child: Text(day.label, style: textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < day.exercises.length; i++) ...[
            if (i > 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Divider(),
              ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    day.exercises[i].name,
                    style: textTheme.bodyMedium,
                  ),
                ),
                Text(
                  '${day.exercises[i].scaledSets(volMult)}×${day.exercises[i].scaledReps(volMult)} · '
                  '${day.exercises[i].scaledRestSeconds(restMult)}s',
                  style: textTheme.labelMedium?.copyWith(color: colors.accent),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: Key('launch_athlete_day_$dayIndex'),
              onPressed: onLaunch,
              icon: const Icon(Icons.play_arrow_rounded, size: 18),
              label: Text('Launch ${tier.label} Session'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroStat extends StatelessWidget {
  const _MacroStat({
    required this.label,
    required this.value,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: textTheme.labelSmall),
          const SizedBox(height: 3),
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(
              color: accent ? colors.accent : colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FuelNoteRow extends StatelessWidget {
  const _FuelNoteRow({required this.label, required this.text});

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 96, child: Text(label, style: textTheme.labelSmall)),
        Expanded(child: Text(text, style: textTheme.bodySmall)),
      ],
    );
  }
}
