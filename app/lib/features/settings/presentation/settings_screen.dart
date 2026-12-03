import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/sync/offline_sync_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../core/widgets/editorial_primitives.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../auth/auth_repository.dart';
import '../../auth/auth_screen.dart';
import '../../nutrition/application/nutrition_providers.dart';
import '../../nutrition/domain/tdee_calculator.dart';
import '../../profile/application/user_profile_provider.dart';
import '../../retention/application/forgiving_streak_provider.dart';
import '../../sharing/data/share_card_exporter.dart';
import '../../skills/application/skill_tree_providers.dart';
import '../../workouts/application/workout_providers.dart';
import '../../workouts/domain/workout_models.dart';
import '../data/data_export_service.dart';
import '../data/health_sync_service.dart';
import 'theme_settings_screen.dart';

/// Redesigned 4-Card Kinetic Editorial Account & Settings Hub:
/// 01 // Athlete Profile (Profile Header: avatar, name, discipline badge)
/// 02 // Body Metrics & TDEE (height, weight, age, sex, activity, Cut/Maintain/Bulk)
/// 03 // Training & Units (kg/lb toggle, rest timer, audio/haptics, equipment, health & sync)
/// 04 // Appearance & Account (Dark/Light, Accent Studio, Export Data, Auth, Delete)
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  static const List<int> _restOptions = [45, 60, 75, 90, 120];
  static const List<({String label, String url})> _presetAvatars = [
    (
      label: 'Court',
      url: 'https://upload.wikimedia.org/wikipedia/commons/0/0f/Kobe_Bryant_dunking_2013.jpg',
    ),
    (
      label: 'Sprint',
      url: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/15/Usain_BoltLondon2012.jpg/960px-Usain_BoltLondon2012.jpg',
    ),
    (
      label: 'Iron',
      url: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2d/Arnold_Schwarzenegger_being_filmed_for_Pumping_Iron.jpg/960px-Arnold_Schwarzenegger_being_filmed_for_Pumping_Iron.jpg',
    ),
    (
      label: 'Fight',
      url: 'https://upload.wikimedia.org/wikipedia/commons/8/80/Khabib_Nurmagomedov_2.png',
    ),
    (
      label: 'Street Bar',
      url: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a9/02025_0832_Street_workout_in_Bielsko-Bia%C5%82a.jpg/960px-02025_0832_Street_workout_in_Bielsko-Bia%C5%82a.jpg',
    ),
  ];

  late final TextEditingController _nameController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;
  late final TextEditingController _ageController;

  bool _isBusy = false;
  String? _statusBanner;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider);
    _nameController = TextEditingController(text: profile.displayName);
    _heightController = TextEditingController(
      text: profile.heightCm.toStringAsFixed(0),
    );
    _weightController = TextEditingController(
      text: UnitConverter.formatInputValue(
        profile.weightKg,
        profile.weightUnit,
      ),
    );
    _ageController = TextEditingController(text: profile.age.toString());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _saveBiometrics() async {
    final profile = ref.read(userProfileProvider);
    final name = _nameController.text.trim();
    final parsedHeight = double.tryParse(_heightController.text.trim());
    final parsedWeightDisplay = double.tryParse(_weightController.text.trim());
    final parsedAge = int.tryParse(_ageController.text.trim());
    final weightKg = parsedWeightDisplay != null && parsedWeightDisplay > 0
        ? UnitConverter.displayToKg(parsedWeightDisplay, profile.weightUnit)
        : null;

    await ref
        .read(userProfileProvider.notifier)
        .updateAthleteProfile(
          displayName: name.isEmpty ? 'Athlete' : name,
          heightCm: parsedHeight != null && parsedHeight > 0
              ? parsedHeight
              : null,
          weightKg: weightKg,
          age: parsedAge != null && parsedAge >= 13 && parsedAge <= 100
              ? parsedAge
              : null,
        );
    if (mounted) {
      setState(() => _statusBanner = 'Athlete profile & TDEE targets saved.');
    }
  }

  Future<void> _pickGalleryPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 480,
        imageQuality: 80,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final mime = picked.name.toLowerCase().endsWith('.png')
          ? 'image/png'
          : 'image/jpeg';
      final dataUri = 'data:$mime;base64,${base64Encode(bytes)}';
      await ref
          .read(userProfileProvider.notifier)
          .updateAthleteProfile(avatarUrl: dataUri);
      if (mounted) {
        setState(() => _statusBanner = 'Profile photo updated.');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _statusBanner = 'Unable to pick photo: $e');
      }
    }
  }

  Future<void> _openAvatarPicker() async {
    final profile = ref.read(userProfileProvider);
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ATHLETE PROFILE PHOTO',
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.accent,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Upload your own photo or pick an athletic badge.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('avatar_upload_device_button'),
                    onPressed: () async {
                      Navigator.of(sheetCtx).pop();
                      await _pickGalleryPhoto();
                    },
                    icon: const Icon(Icons.photo_library_rounded, size: 18),
                    label: const Text('Choose Photo from Device'),
                  ),
                ),
                const SizedBox(height: 16),
                Text('ATHLETIC PRESETS', style: textTheme.labelSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: _presetAvatars
                      .map((preset) {
                        final selected = profile.avatarUrl == preset.url;
                        return InkWell(
                          key: Key('avatar_preset_${preset.label}'),
                          borderRadius: BorderRadius.circular(14),
                          onTap: () async {
                            Navigator.of(sheetCtx).pop();
                            await ref
                                .read(userProfileProvider.notifier)
                                .updateAthleteProfile(avatarUrl: preset.url);
                            if (mounted) {
                              setState(
                                () => _statusBanner =
                                    'Profile photo set to ${preset.label}.',
                              );
                            }
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ProfileAvatar(
                                initials: profile.initials,
                                avatarUrl: preset.url,
                                size: 52,
                                borderWidth: selected ? 2.5 : 1.2,
                                showAccentBorder: selected,
                                grayscale: true,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                preset.label,
                                style: textTheme.labelSmall?.copyWith(
                                  color: selected
                                      ? colors.accent
                                      : colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      })
                      .toList(growable: false),
                ),
                if (profile.avatarUrl != null &&
                    profile.avatarUrl!.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      key: const Key('avatar_clear_button'),
                      onPressed: () async {
                        Navigator.of(sheetCtx).pop();
                        await ref
                            .read(userProfileProvider.notifier)
                            .updateAthleteProfile(clearAvatar: true);
                        if (mounted) {
                          setState(
                            () =>
                                _statusBanner = 'Reverted to initials avatar.',
                          );
                        }
                      },
                      icon: const Icon(Icons.person_outline_rounded, size: 18),
                      label: const Text('Use Initials Only'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _switchUnit(WeightUnit nextUnit) async {
    final profile = ref.read(userProfileProvider);
    if (profile.weightUnit == nextUnit) return;
    await ref.read(userProfileProvider.notifier).setWeightUnit(nextUnit);
    final updated = ref.read(userProfileProvider);
    _weightController.text = UnitConverter.formatInputValue(
      updated.weightKg,
      nextUnit,
    );
    if (mounted) {
      setState(
        () => _statusBanner = 'Units updated to ${nextUnit.upperLabel}.',
      );
    }
  }

  Future<void> _runSync() async {
    setState(() {
      _isBusy = true;
      _statusBanner = null;
    });
    try {
      final report = await ref
          .read(syncQueueProvider.notifier)
          .syncNow(scheduleRetryOnFailure: false);
      if (report.failedCount == 0) {
        await ref
            .read(userProfileProvider.notifier)
            .recordSyncTimestamp(DateTime.now().toUtc());
      }
      ref.invalidate(localCacheSummaryProvider);
      if (mounted) {
        setState(() => _statusBanner = report.message);
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _authorizeHealth() async {
    setState(() => _isBusy = true);
    try {
      final msg = await ref
          .read(healthSettingsProvider.notifier)
          .requestHealthAuthorization();
      if (mounted) setState(() => _statusBanner = msg);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _exportJson() async {
    setState(() => _isBusy = true);
    try {
      final json = await ref.read(dataControlServiceProvider).buildJsonExport();
      await ref
          .read(shareCardExporterProvider)
          .shareTextFile(
            content: json,
            fileName: 'athletic_performance_export.json',
            mimeType: 'application/json',
            subject: 'Athletic Performance Data Export (JSON)',
          );
      if (mounted) {
        setState(
          () => _statusBanner =
              'JSON export ready (${(json.length / 1024).toStringAsFixed(1)} KB).',
        );
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _exportCsv() async {
    setState(() => _isBusy = true);
    try {
      final csv = await ref.read(dataControlServiceProvider).buildCsvExport();
      await ref
          .read(shareCardExporterProvider)
          .shareTextFile(
            content: csv,
            fileName: 'athletic_performance_export.csv',
            mimeType: 'text/csv',
            subject: 'Athletic Performance Data Export (CSV)',
          );
      if (mounted) {
        setState(
          () => _statusBanner =
              'CSV export ready (${(csv.length / 1024).toStringAsFixed(1)} KB).',
        );
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _handleAuthAction(AuthSnapshot snapshot) async {
    if (snapshot.status == AuthStatus.authenticated) {
      setState(() => _isBusy = true);
      try {
        await ref.read(authRepositoryProvider).signOut();
        if (mounted) {
          setState(
            () => _statusBanner = 'Signed out. Your training history remains saved on this device.',
          );
        }
      } finally {
        if (mounted) setState(() => _isBusy = false);
      }
      return;
    }
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const AuthScreen()));
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = dialogContext.appColors;
        final textTheme = Theme.of(dialogContext).textTheme;
        return AlertDialog(
          title: Text('Delete Account & Data?', style: textTheme.headlineSmall),
          content: Text(
            'This permanently deletes your cloud account (when signed in) and '
            'erases all workouts, personal records, meal logs, saved meals, and '
            'preferences from this device. This cannot be undone.',
            style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const Key('confirm_delete_account_button'),
              style: FilledButton.styleFrom(
                backgroundColor: colors.danger,
                foregroundColor: const Color(0xFFFFFFFF),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete Permanently'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isBusy = true);
    try {
      final result = await ref
          .read(dataControlServiceProvider)
          .deleteAccountAndLocalData();
      ref.invalidate(localCacheSummaryProvider);
      ref.invalidate(recentWorkoutsProvider);
      ref.invalidate(completedWorkoutHistoryProvider);
      ref.invalidate(todayWorkoutsProvider);
      ref.invalidate(todayMealLogsProvider);
      ref.invalidate(savedMealsProvider);
      ref.invalidate(forgivingStreakProvider);
      ref.invalidate(healthSettingsProvider);
      ref.invalidate(allSkillBranchesProvider);

      if (mounted) {
        setState(() => _statusBanner = result.message);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _statusBanner = 'Deletion error: $e');
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  String _formatSyncTimestamp(DateTime? utcTime) {
    if (utcTime == null) return 'Not backed up yet';
    final local = utcTime.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final profile = ref.watch(userProfileProvider);
    final profileNotifier = ref.read(userProfileProvider.notifier);
    final themeMode = ref.watch(themeModeProvider);
    final accentPreset = ref.watch(accentPresetProvider);
    final cacheAsync = ref.watch(localCacheSummaryProvider);
    final healthAsync = ref.watch(healthSettingsProvider);
    final healthNotifier = ref.read(healthSettingsProvider.notifier);
    final authSnapshot =
        ref.watch(authSnapshotProvider).asData?.value ??
        ref.read(authRepositoryProvider).currentSnapshot;
    final isDark = themeMode == ThemeMode.dark;
    final isAuthenticated = authSnapshot.status == AuthStatus.authenticated;
    final tdee = profile.tdeeResult;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Settings'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: colors.hairline),
        ),
      ),
      body: ListView(
        key: const Key('settings_scroll_view'),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 48),
        children: [
          if (_statusBanner != null) ...[
            Container(
              key: const Key('settings_status_banner'),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.accent),
              ),
              child: Text(
                _statusBanner!,
                style: textTheme.bodySmall?.copyWith(color: colors.accent),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // ===================================================================
          // A // PROFILE HEADER
          // ===================================================================
          TechnicalCalloutLine(
            index: '01',
            label: 'Athlete Profile',
            trailing: profile.primaryDiscipline.label,
          ),
          const SizedBox(height: 12),
          EditorialCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    InkWell(
                      key: const Key('settings_avatar_picker_button'),
                      borderRadius: BorderRadius.circular(999),
                      onTap: _openAvatarPicker,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          ProfileAvatar(
                            initials: profile.initials,
                            avatarUrl: profile.avatarUrl,
                            size: 64,
                            borderWidth: 2,
                          ),
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: colors.accent,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: colors.surface,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                Icons.camera_alt_rounded,
                                size: 13,
                                color: colors.onAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              SignalTag(label: profile.primaryDiscipline.label),
                              const Spacer(),
                              TextButton.icon(
                                onPressed: _openAvatarPicker,
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                icon: Icon(
                                  Icons.add_a_photo_rounded,
                                  size: 14,
                                  color: colors.accent,
                                ),
                                label: Text(
                                  'Photo',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colors.accent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            key: const Key('settings_name_input'),
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Athlete Name',
                              isDense: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text('PRIMARY DISCIPLINE', style: textTheme.labelSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final goal in TrainingDiscipline.values)
                      ChoiceChip(
                        key: Key('settings_goal_${goal.label}'),
                        label: Text(goal.label),
                        selected: profile.primaryDiscipline == goal,
                        showCheckmark: false,
                        onSelected: (_) => profileNotifier.updateAthleteProfile(
                          primaryDiscipline: goal,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ===================================================================
          // B // BODY METRICS & TDEE CALCULATOR
          // ===================================================================
          TechnicalCalloutLine(
            index: '02',
            label: 'Body Metrics & TDEE',
            trailing: '${tdee.maintenanceCalories} kcal Maint',
          ),
          const SizedBox(height: 12),
          EditorialCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('settings_height_input'),
                        controller: _heightController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Height (cm)',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        key: const Key('settings_weight_input'),
                        controller: _weightController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText:
                              'Weight (${profile.weightUnit.shortLabel})',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 78,
                      child: TextField(
                        key: const Key('settings_age_input'),
                        controller: _ageController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Age',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('BIOLOGICAL SEX', style: textTheme.labelSmall),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var i = 0; i < BiologicalSex.values.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _SegmentPill(
                          key: Key(
                            'settings_sex_${BiologicalSex.values[i].dbValue}',
                          ),
                          label: BiologicalSex.values[i].label,
                          selected: profile.sex == BiologicalSex.values[i],
                          onTap: () => profileNotifier.updateAthleteProfile(
                            sex: BiologicalSex.values[i],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                Text('ACTIVITY LEVEL', style: textTheme.labelSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final level in ActivityLevel.values)
                      ChoiceChip(
                        key: Key('settings_activity_${level.dbValue}'),
                        label: Text('${level.label} (${level.multiplier}x)'),
                        selected: profile.activityLevel == level,
                        showCheckmark: false,
                        onSelected: (_) => profileNotifier.updateAthleteProfile(
                          activityLevel: level,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('CALORIE GOAL PRESET', style: textTheme.labelSmall),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (
                      var i = 0;
                      i < NutritionGoalMode.values.length;
                      i++
                    ) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _SegmentPill(
                          key: Key(
                            'settings_goal_mode_${NutritionGoalMode.values[i].dbValue}',
                          ),
                          label: switch (NutritionGoalMode.values[i]) {
                            NutritionGoalMode.cut => 'Cut (-400)',
                            NutritionGoalMode.maintain => 'Maintain',
                            NutritionGoalMode.bulk => 'Bulk (+300)',
                          },
                          selected:
                              profile.goalMode == NutritionGoalMode.values[i],
                          onTap: () => profileNotifier.setNutritionGoalMode(
                            NutritionGoalMode.values[i],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  key: const Key('settings_tdee_summary_box'),
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.canvas,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.hairline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          Text(
                            'DAILY TARGETS (AUTO-SYNCED TO FUEL)',
                            style: textTheme.labelSmall,
                          ),
                          Text(
                            'BMR ${tdee.bmrCalories} · MAINT ${tdee.maintenanceCalories} kcal',
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${tdee.targetCalories} kcal/day · '
                        '${tdee.proteinG}P / ${tdee.carbsG}C / ${tdee.fatG}F',
                        key: const Key('settings_tdee_target_text'),
                        style: textTheme.titleSmall?.copyWith(
                          color: colors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('settings_save_profile_button'),
                    onPressed: _saveBiometrics,
                    child: const Text('Save Profile & Metrics'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ===================================================================
          // C // TRAINING & UNITS (+ HEALTH & BACKUP)
          // ===================================================================
          TechnicalCalloutLine(
            index: '03',
            label: 'Training & Units',
            trailing:
                '${profile.weightUnit.upperLabel} · ${profile.defaultRestSeconds}s',
          ),
          const SizedBox(height: 12),
          EditorialCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('WEIGHT UNITS', style: textTheme.labelSmall),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _SegmentPill(
                        key: const Key('global_unit_toggle_kg'),
                        label: 'Metric (KG)',
                        selected: profile.weightUnit == WeightUnit.kg,
                        onTap: () => _switchUnit(WeightUnit.kg),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SegmentPill(
                        key: const Key('global_unit_toggle_lb'),
                        label: 'Imperial (LB)',
                        selected: profile.weightUnit == WeightUnit.lb,
                        onTap: () => _switchUnit(WeightUnit.lb),
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(),
                ),
                Text('DEFAULT REST TIMER', style: textTheme.labelSmall),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var i = 0; i < _restOptions.length; i++) ...[
                      if (i > 0) const SizedBox(width: 6),
                      Expanded(
                        child: _SegmentPill(
                          key: Key('default_rest_${_restOptions[i]}'),
                          label: '${_restOptions[i]}s',
                          selected:
                              profile.defaultRestSeconds == _restOptions[i],
                          onTap: () => profileNotifier.setTrainingCues(
                            defaultRestSeconds: _restOptions[i],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(),
                ),
                _OptInRow(
                  switchKey: const Key('pref_audio_cues_switch'),
                  title: 'Audio Timer Cues',
                  subtitle: 'Play countdown ticks, rest alerts & round bells.',
                  value: profile.audioCuesEnabled,
                  onChanged: (val) =>
                      profileNotifier.setTrainingCues(audioCuesEnabled: val),
                ),
                const Divider(),
                _OptInRow(
                  switchKey: const Key('pref_haptic_cues_switch'),
                  title: 'Haptic Feedback Cues',
                  subtitle: 'Tactile pulses for timer transitions and PR logs.',
                  value: profile.hapticCuesEnabled,
                  onChanged: (val) =>
                      profileNotifier.setTrainingCues(hapticCuesEnabled: val),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(),
                ),
                Text('DEFAULT EQUIPMENT', style: textTheme.labelSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final equip in EquipmentOption.values)
                      FilterChip(
                        selected: profile.defaultEquipment.contains(
                          equip.label,
                        ),
                        showCheckmark: false,
                        label: Text(equip.label),
                        onSelected: (_) =>
                            profileNotifier.toggleDefaultEquipment(equip.label),
                      ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(),
                ),
                Text('JOINT CARE / INJURY FLAGS', style: textTheme.labelSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final flag in InjuryFlag.values)
                      FilterChip(
                        selected: profile.defaultInjuryFlags.contains(flag),
                        showCheckmark: false,
                        label: Text(flag.label),
                        onSelected: (_) =>
                            profileNotifier.toggleDefaultInjury(flag),
                      ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(),
                ),
                healthAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Text('Health status unavailable: $err'),
                  data: (health) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const SignalTag(
                            label: 'Apple Health / Health Connect',
                          ),
                          if (health.isAuthorized)
                            Text(
                              'CONNECTED',
                              style: textTheme.labelSmall?.copyWith(
                                color: colors.accent,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _OptInRow(
                        switchKey: const Key('health_toggle_workouts'),
                        title: 'Sync Workouts & Active Energy',
                        subtitle: 'Write completed gym sessions to Health.',
                        value: health.syncWorkouts,
                        onChanged: healthNotifier.setSyncWorkouts,
                      ),
                      const Divider(),
                      _OptInRow(
                        switchKey: const Key('health_toggle_sleep'),
                        title: 'Read Sleep for Readiness Check',
                        subtitle:
                            'Import last-night sleep duration automatically.',
                        value: health.syncSleepReadiness,
                        onChanged: healthNotifier.setSyncSleepReadiness,
                      ),
                      const Divider(),
                      _OptInRow(
                        switchKey: const Key('health_toggle_nutrition'),
                        title: 'Sync Body Weight & Nutrition',
                        subtitle: 'Keep daily calories and weight aligned.',
                        value: health.syncNutritionWeight,
                        onChanged: healthNotifier.setSyncNutritionWeight,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          key: const Key('health_authorize_button'),
                          onPressed: _isBusy ? null : _authorizeHealth,
                          icon: const Icon(
                            Icons.favorite_outline_rounded,
                            size: 18,
                          ),
                          label: const Text('Authorize & Sync Health'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ===================================================================
          // D // APPEARANCE & ACCOUNT
          // ===================================================================
          TechnicalCalloutLine(
            index: '04',
            label: 'Appearance & Account',
            trailing: isAuthenticated ? 'Cloud Active' : 'Guest',
          ),
          const SizedBox(height: 12),
          EditorialCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _OptInRow(
                  switchKey: const Key('settings_dark_mode_switch'),
                  title: 'Dark Mode (Obsidian)',
                  subtitle: isDark
                      ? 'Obsidian dark canvas active'
                      : 'Concrete light canvas active',
                  value: isDark,
                  onChanged: (_) =>
                      ref.read(themeModeProvider.notifier).toggle(),
                ),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: colors.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Accent Studio', style: textTheme.titleSmall),
                          Text(
                            '${accentPreset.label} · Charts & Heatmap Ramp',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      key: const Key('open_theme_settings_button'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ThemeSettingsScreen(),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      child: const Text('Customize'),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(),
                ),
                Row(
                  children: [
                    Icon(
                      isAuthenticated
                          ? Icons.cloud_done_rounded
                          : Icons.person_outline_rounded,
                      size: 20,
                      color: colors.accent,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isAuthenticated
                                ? (authSnapshot.email ??
                                      authSnapshot.displayLabel)
                                : 'Guest Session',
                            style: textTheme.titleSmall,
                          ),
                          Text(
                            isAuthenticated
                                ? 'Cloud backup & multi-device sync active'
                                : 'Sign in anytime to back up across devices.',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      key: const Key('settings_auth_action_button'),
                      onPressed: _isBusy
                          ? null
                          : () => _handleAuthAction(authSnapshot),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      child: Text(isAuthenticated ? 'Sign Out' : 'Sign In'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Only surface backup queue counts when signed in (hidden in Guest mode)
                if (isAuthenticated)
                  cacheAsync.when(
                    loading: () => Text(
                      'Checking cloud backup status...',
                      style: textTheme.bodySmall,
                    ),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (summary) => Text(
                      summary.pendingSyncCount == 0
                          ? 'All workouts and meals backed up.'
                          : '${summary.pendingSyncCount} update${summary.pendingSyncCount == 1 ? '' : 's'} queued for cloud backup.',
                      style: textTheme.bodySmall,
                    ),
                  )
                else
                  Text(
                    'Training in Guest mode — workouts and meals are saved safely on this device.',
                    style: textTheme.bodySmall,
                  ),
                const SizedBox(height: 4),
                Text(
                  'Last backup: ${_formatSyncTimestamp(profile.lastSyncedAt)}',
                  key: const Key('settings_last_synced_label'),
                  style: textTheme.labelSmall?.copyWith(color: colors.accent),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: const Key('sync_now_button'),
                    onPressed: _isBusy ? null : _runSync,
                    icon: const Icon(Icons.sync_rounded, size: 18),
                    label: Text(
                      isAuthenticated ? 'Back Up Now' : 'Check Cloud Backup',
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(),
                ),
                Text(
                  'Your training and nutrition history belongs to you. Export '
                  'everything cleanly in JSON or CSV format.',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('export_json_button'),
                        onPressed: _isBusy ? null : _exportJson,
                        icon: const Icon(Icons.data_object_rounded, size: 18),
                        label: const Text('Export JSON'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('export_csv_button'),
                        onPressed: _isBusy ? null : _exportCsv,
                        icon: const Icon(Icons.table_chart_outlined, size: 18),
                        label: const Text('Export CSV'),
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(),
                ),
                Text(
                  'Delete Account & All Local Data',
                  style: textTheme.titleSmall?.copyWith(color: colors.danger),
                ),
                const SizedBox(height: 4),
                Text(
                  'Permanently deletes your cloud account, uploaded meal photos, '
                  'and all local training data on this device.',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('delete_account_button'),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.danger,
                      foregroundColor: const Color(0xFFFFFFFF),
                    ),
                    onPressed: _isBusy ? null : _confirmDeleteAccount,
                    icon: const Icon(Icons.delete_forever_rounded, size: 18),
                    label: const Text('Delete Account & Data'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentPill extends StatelessWidget {
  const _SegmentPill({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? colors.accent : colors.muted,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? colors.accent : colors.hairline),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: textTheme.labelSmall?.copyWith(
              color: selected ? colors.onAccent : colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _OptInRow extends StatelessWidget {
  const _OptInRow({
    required this.switchKey,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final Key switchKey;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(subtitle, style: textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch.adaptive(
            key: switchKey,
            value: value,
            activeTrackColor: colors.accent,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
