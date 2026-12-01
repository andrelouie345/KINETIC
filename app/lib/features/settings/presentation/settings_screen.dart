import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/sync/offline_sync_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../core/widgets/editorial_primitives.dart';
import '../../auth/auth_repository.dart';
import '../../auth/auth_screen.dart';
import '../../nutrition/application/nutrition_providers.dart';
import '../../profile/application/user_profile_provider.dart';
import '../../retention/application/forgiving_streak_provider.dart';
import '../../sharing/data/share_card_exporter.dart';
import '../../skills/application/skill_tree_providers.dart';
import '../../workouts/application/workout_providers.dart';
import '../../workouts/domain/workout_models.dart';
import '../data/data_export_service.dart';
import '../data/health_sync_service.dart';
import 'theme_settings_screen.dart';

/// Unified 5-Section Settings & User Profile Hub:
/// 01 // Athlete Profile (name, avatar, goal, height/weight, global kg/lb toggle)
/// 02 // Training Preferences (default equipment, injury flags, rest timer, audio/haptics)
/// 03 // Appearance (Dark/Light toggle + Accent Studio)
/// 04 // Health & Sync (HealthKit/Health Connect toggles + Drift-to-Supabase sync & timestamp)
/// 05 // Account & Privacy (CSV/JSON export, Sign In/Sign Out, 1-tap Delete Account)
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  static const List<int> _restOptions = [45, 60, 75, 90, 120];

  late final TextEditingController _nameController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;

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
  }

  @override
  void dispose() {
    _nameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _saveBiometrics() async {
    final profile = ref.read(userProfileProvider);
    final name = _nameController.text.trim();
    final parsedHeight = double.tryParse(_heightController.text.trim());
    final parsedWeightDisplay = double.tryParse(_weightController.text.trim());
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
        );
    if (mounted) {
      setState(() => _statusBanner = 'Athlete profile saved offline to Drift.');
    }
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
        () => _statusBanner =
            'Global units switched to ${nextUnit.upperLabel} (canonical kg preserved).',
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
      await ref
          .read(userProfileProvider.notifier)
          .recordSyncTimestamp(DateTime.now().toUtc());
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
            () => _statusBanner = 'Signed out. Local Drift data stays safe.',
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
            'wipes all local workouts, PR sets, meal logs, saved meals, and '
            'preferences from Drift SQLite. This cannot be undone.',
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
    if (utcTime == null) return 'Never synced';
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
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 44),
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
            const SizedBox(height: 18),
          ],

          // ===================================================================
          // 01 // ATHLETE PROFILE
          // ===================================================================
          TechnicalCalloutLine(
            index: '01',
            label: 'Athlete Profile',
            trailing: profile.weightUnit.upperLabel,
          ),
          const SizedBox(height: 12),
          EditorialCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.canvas,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.accent, width: 2),
                      ),
                      child: Text(
                        profile.initials,
                        style: textTheme.titleMedium?.copyWith(
                          color: colors.accent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: TextField(
                        key: const Key('settings_name_input'),
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Display Name',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('PRIMARY GOAL', style: textTheme.labelSmall),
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
                const SizedBox(height: 16),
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
                  ],
                ),
                const SizedBox(height: 16),
                Text('GLOBAL WEIGHT UNIT', style: textTheme.labelSmall),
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
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('settings_save_profile_button'),
                    onPressed: _saveBiometrics,
                    child: const Text('Save Profile'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ===================================================================
          // 02 // TRAINING PREFERENCES
          // ===================================================================
          TechnicalCalloutLine(
            index: '02',
            label: 'Training Preferences',
            trailing: '${profile.defaultRestSeconds}s Rest',
          ),
          const SizedBox(height: 12),
          EditorialCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(),
                ),
                Text('DEFAULT INJURY FLAGS', style: textTheme.labelSmall),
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
                  padding: EdgeInsets.symmetric(vertical: 12),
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
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(),
                ),
                _OptInRow(
                  switchKey: const Key('pref_audio_cues_switch'),
                  title: 'Audio Timer Cues',
                  subtitle: 'Play 3-2-1 ticks, rest alerts & MMA round bells.',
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
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ===================================================================
          // 03 // APPEARANCE (DARK/LIGHT + ACCENT STUDIO)
          // ===================================================================
          TechnicalCalloutLine(
            index: '03',
            label: 'Appearance',
            trailing: accentPreset.label,
          ),
          const SizedBox(height: 12),
          EditorialCard(
            child: Column(
              children: [
                _OptInRow(
                  switchKey: const Key('settings_dark_mode_switch'),
                  title: 'Dark Mode (Obsidian)',
                  subtitle: isDark
                      ? 'Active · 85% Obsidian #0A0A0A base'
                      : 'Light Mode · Concrete #F4F5F4 base',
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
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ===================================================================
          // 04 // HEALTH & SYNC
          // ===================================================================
          const TechnicalCalloutLine(
            index: '04',
            label: 'Health & Sync',
            trailing: 'Drift → Cloud',
          ),
          const SizedBox(height: 12),
          EditorialCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                cacheAsync.when(
                  loading: () => const Text('Checking local queue...'),
                  error: (_, _) => const Text('Sync queue unavailable'),
                  data: (summary) => Text(
                    '${summary.pendingSyncCount} pending offline record'
                    '${summary.pendingSyncCount == 1 ? '' : 's'} queued in SQLite.',
                    style: textTheme.titleSmall,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Last synced: ${_formatSyncTimestamp(profile.lastSyncedAt)}',
                  key: const Key('settings_last_synced_label'),
                  style: textTheme.labelSmall?.copyWith(color: colors.accent),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: const Key('sync_now_button'),
                    onPressed: _isBusy ? null : _runSync,
                    icon: const Icon(Icons.sync_rounded, size: 18),
                    label: const Text('Sync Pending Data'),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(),
                ),
                healthAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Text('Health error: $err'),
                  data: (health) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const SignalTag(label: 'HealthKit / Health Connect'),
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
          // 05 // ACCOUNT & PRIVACY
          // ===================================================================
          TechnicalCalloutLine(
            index: '05',
            label: 'Account & Privacy',
            trailing: authSnapshot.displayLabel,
          ),
          const SizedBox(height: 12),
          EditorialCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      authSnapshot.status == AuthStatus.authenticated
                          ? Icons.cloud_done_rounded
                          : Icons.offline_bolt_outlined,
                      size: 20,
                      color: colors.accent,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            authSnapshot.status == AuthStatus.authenticated
                                ? (authSnapshot.email ??
                                      authSnapshot.displayLabel)
                                : 'Offline Guest Session',
                            style: textTheme.titleSmall,
                          ),
                          Text(
                            authSnapshot.status == AuthStatus.authenticated
                                ? 'Cloud sync active via Supabase Auth'
                                : 'Sign in anytime to sync across devices.',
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
                      child: Text(
                        authSnapshot.status == AuthStatus.authenticated
                            ? 'Sign Out'
                            : 'Sign In',
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(),
                ),
                Text(
                  'Your training and nutrition data belongs to you. Export '
                  'everything cleanly in open JSON or spreadsheet-ready CSV.',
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
                  'Invokes `delete-account` Edge Function to remove cloud data '
                  '& meal photos, and erases your local Drift database.',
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
