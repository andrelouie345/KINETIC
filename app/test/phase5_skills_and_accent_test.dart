import 'package:athletic_performance/app.dart';
import 'package:athletic_performance/core/database/app_database.dart';
import 'package:athletic_performance/core/database/database_provider.dart';
import 'package:athletic_performance/core/theme/accent_presets.dart';
import 'package:athletic_performance/core/theme/app_theme.dart';
import 'package:athletic_performance/features/profile/application/user_profile_provider.dart';
import 'package:athletic_performance/features/sharing/domain/muscle_load_calculator.dart';
import 'package:athletic_performance/features/sharing/presentation/widgets/body_silhouette_svg.dart';
import 'package:athletic_performance/features/skills/domain/skill_progression_engine.dart';
import 'package:athletic_performance/features/skills/domain/skill_tree_models.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Discipline Skill Progression Engine', () {
    test('seeds Calisthenics & MMA trees and auto-unlocks child nodes on target reps', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final nodeRows = await db.getAllSkillNodes();
      expect(nodeRows.length, 15);

      // Sub-target attempt on Pull-up (8 < 10) keeps Explosive Pull-up locked
      final subEvents = await SkillProgressionEngine.evaluateCompletedSet(
        db: db,
        userId: 'local-athlete',
        exerciseId: 'ex-pull-up',
        exerciseName: 'Strict Pull-Up',
        achievedValue: 8,
      );
      expect(subEvents, isEmpty);

      // Hitting target 10 reps masters Pull-up and auto-unlocks Explosive Pull-up
      final pullEvents = await SkillProgressionEngine.evaluateCompletedSet(
        db: db,
        userId: 'local-athlete',
        exerciseId: 'ex-pull-up',
        exerciseName: 'Strict Pull-Up',
        achievedValue: 10,
      );
      expect(pullEvents.length, 1);
      expect(pullEvents.first.masteredNode.title, 'Pull-up');
      expect(pullEvents.first.newlyUnlockedNode?.title, 'Explosive Pull-up');

      // Hitting target 8 reps on next set masters Explosive Pull-up -> unlocks Muscle-up
      final explosiveEvents = await SkillProgressionEngine.evaluateCompletedSet(
        db: db,
        userId: 'local-athlete',
        exerciseId: 'ex-pull-up',
        exerciseName: 'Strict Pull-Up',
        achievedValue: 8,
      );
      expect(explosiveEvents.length, 1);
      expect(explosiveEvents.first.masteredNode.title, 'Explosive Pull-up');
      expect(explosiveEvents.first.newlyUnlockedNode?.title, 'Muscle-up');

      final branches = SkillProgressionEngine.buildBranches(
        nodes: nodeRows.map(SkillNodeItem.fromRow).toList(),
        progressRows: await db.getAllSkillProgress(),
        disciplineFilter: 'Calisthenics',
      );
      final pullBranch = branches.firstWhere(
        (b) => b.branchName == 'Vertical Pull',
      );
      expect(pullBranch.nodes[0].status, SkillNodeStatus.mastered);
      expect(pullBranch.nodes[1].status, SkillNodeStatus.mastered);
      expect(pullBranch.nodes[2].status, SkillNodeStatus.unlocked);
    });
  });

  group('Dynamic Accent Presets & Heatmap SVG Ramp', () {
    test('swaps accent colors while preserving 85% monochrome Obsidian/Concrete base', () {
      final orangeDark = AppTheme.dark(
        accentPreset: AccentPreset.kineticOrange,
      );
      final orangeColors = orangeDark.extension<AppColorsExtension>()!;
      expect(orangeColors.canvas, const Color(0xFF0A0A0A));
      expect(orangeColors.surface, const Color(0xFF161716));
      expect(orangeColors.accent, const Color(0xFFFF6D00));

      final blueLight = AppTheme.light(accentPreset: AccentPreset.electricBlue);
      final blueColors = blueLight.extension<AppColorsExtension>()!;
      expect(blueColors.canvas, const Color(0xFFF4F5F4));
      expect(blueColors.surface, const Color(0xFFFFFFFF));
      expect(blueColors.accent, const Color(0xFF1565C0));

      final heatmap = MuscleLoadCalculator.calculate(const [
        MuscleLoadInput(
          primaryMuscles: ['Pectoralis major'],
          secondaryMuscles: ['Triceps brachii'],
          completedSets: 4,
        ),
      ]);
      final crimsonSvg = BodySilhouetteSvg.buildSvgMarkup(
        heatmap: heatmap,
        transparentMode: false,
        accentPreset: AccentPreset.crimson,
      );
      expect(crimsonSvg, contains('#FF1744'));
      expect(crimsonSvg, isNot(contains('#00E676')));
    });
  });

  group('Phase 5 End-to-End UI Flows', () {
    testWidgets(
      'Skill Trees: renders visual progression nodes, switches disciplines & unlocks milestones',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              skipOnboardingGateProvider.overrideWithValue(true),
            ],
            child: const AthleticPerformanceApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Open Train tab -> Skill Trees
        final navBar = find.byType(NavigationBar);
        await tester.tap(
          find.descendant(of: navBar, matching: find.text('Train')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('open_skill_trees_button')));
        await tester.pumpAndSettle();

        // Verify Calisthenics Push-up -> Archer Push-up -> One-Arm Push-up chain
        expect(find.text('Push-up'), findsOneWidget);
        expect(find.text('Archer Push-up'), findsOneWidget);
        expect(find.text('One-Arm Push-up'), findsOneWidget);
        expect(
          tester
              .widget<Text>(find.byKey(const Key('skill_status_cal-push-up')))
              .data,
          'UNLOCKED',
        );
        expect(
          tester
              .widget<Text>(
                find.byKey(const Key('skill_status_cal-archer-push-up')),
              )
              .data,
          'LOCKED',
        );

        // Log 12 reps on Push-up -> auto-unlocks Archer Push-up & displays milestone
        await tester.tap(find.byKey(const Key('skill_node_cal-push-up')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('confirm_skill_attempt_button')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('unlocked_milestones_card')),
          findsOneWidget,
        );
        expect(
          tester
              .widget<Text>(find.byKey(const Key('skill_status_cal-push-up')))
              .data,
          'MASTERED',
        );
        expect(
          tester
              .widget<Text>(
                find.byKey(const Key('skill_status_cal-archer-push-up')),
              )
              .data,
          'UNLOCKED',
        );

        // Switch to MMA Skill Tree
        await tester.tap(find.byKey(const Key('skill_discipline_mma')));
        await tester.pumpAndSettle();
        expect(find.text('Sprawl-to-Flurry'), findsOneWidget);
        expect(find.text('Heavy Bag Power Combos'), findsOneWidget);
      },
    );

    testWidgets(
      'Theme & Accent Studio: swaps Signal Green -> Kinetic Orange -> Crimson and persists in Drift',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              skipOnboardingGateProvider.overrideWithValue(true),
            ],
            child: const AthleticPerformanceApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Open Settings -> Appearance -> Theme & Accent Studio
        await tester.tap(find.byKey(const Key('settings_button')));
        await tester.pumpAndSettle();
        final settingsScroll = find
            .descendant(
              of: find.byKey(const Key('settings_scroll_view')),
              matching: find.byType(Scrollable),
            )
            .first;
        final openThemeBtn = find.byKey(
          const Key('open_theme_settings_button'),
        );
        await tester.scrollUntilVisible(
          openThemeBtn,
          250,
          scrollable: settingsScroll,
        );
        await tester.ensureVisible(openThemeBtn);
        await tester.pumpAndSettle();
        await tester.tap(openThemeBtn);
        await tester.pumpAndSettle();

        // Tap Kinetic Orange preset
        await tester.tap(find.byKey(const Key('accent_preset_kinetic_orange')));
        await tester.pumpAndSettle();

        final orangeCtx = tester.element(
          find.byKey(const Key('theme_live_preview_card')),
        );
        expect(
          Theme.of(orangeCtx).extension<AppColorsExtension>()!.accent,
          const Color(0xFFFF6D00),
        );
        expect(
          Theme.of(orangeCtx).extension<AppColorsExtension>()!.canvas,
          const Color(0xFF0A0A0A),
        );
        expect(await db.getPreference('accent_preset_key'), 'kinetic_orange');

        // Tap Crimson preset
        await tester.tap(find.byKey(const Key('accent_preset_crimson')));
        await tester.pumpAndSettle();
        expect(
          Theme.of(orangeCtx).extension<AppColorsExtension>()!.accent,
          const Color(0xFFFF1744),
        );
        expect(await db.getPreference('accent_preset_key'), 'crimson');
      },
    );
  });
}
