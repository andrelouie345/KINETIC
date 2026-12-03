import 'package:athletic_performance/app.dart';
import 'package:athletic_performance/core/database/app_database.dart';
import 'package:athletic_performance/core/database/database_provider.dart';
import 'package:athletic_performance/core/theme/app_theme.dart';
import 'package:athletic_performance/features/profile/application/user_profile_provider.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'renders home shell, navigates across 4 tabs, and toggles Dark/Light theme',
    (WidgetTester tester) async {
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

      // Default theme is Dark (Obsidian #0A0A0A + Signal Green #00E676)
      final initialScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      final initialContext = tester.element(find.byType(Scaffold));
      expect(Theme.of(initialContext).brightness, Brightness.dark);
      expect(
        Theme.of(initialContext).extension<AppColorsExtension>()!.canvas,
        const Color(0xFF0A0A0A),
      );
      expect(initialScaffold.bottomNavigationBar, isNotNull);

      // Verify all 4 required bottom navigation destinations
      final navBar = find.byType(NavigationBar);
      expect(
        find.descendant(of: navBar, matching: find.text('Dashboard')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: navBar, matching: find.text('Train')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: navBar, matching: find.text('Fuel')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: navBar, matching: find.text('Athletes')),
        findsOneWidget,
      );

      // Navigate across tabs
      await tester.tap(
        find.descendant(of: navBar, matching: find.text('Train')),
      );
      await tester.pumpAndSettle();
      expect(find.text('BUILD YOUR\nSESSION'), findsOneWidget);

      await tester.tap(
        find.descendant(of: navBar, matching: find.text('Fuel')),
      );
      await tester.pumpAndSettle();
      expect(find.text('PRECISION\nFUELING'), findsOneWidget);

      await tester.tap(
        find.descendant(of: navBar, matching: find.text('Athletes')),
      );
      await tester.pumpAndSettle();
      expect(find.text('FAMOUS\nATHLETES'), findsOneWidget);

      await tester.tap(
        find.descendant(of: navBar, matching: find.text('Dashboard')),
      );
      await tester.pumpAndSettle();

      final dashScroll = find
          .descendant(
            of: find.byKey(const Key('dashboard_scroll_view')),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.byKey(const Key('dashboard_athletes_shortcut_button')),
        200,
        scrollable: dashScroll,
      );
      expect(
        find.byKey(const Key('dashboard_athletes_shortcut_button')),
        findsOneWidget,
      );

      // Toggle Dark -> Light theme and verify Drift persistence
      await tester.tap(find.byKey(const Key('theme_toggle_button')));
      await tester.pumpAndSettle();

      final updatedContext = tester.element(find.byType(Scaffold));
      expect(Theme.of(updatedContext).brightness, Brightness.light);
      expect(
        Theme.of(updatedContext).extension<AppColorsExtension>()!.canvas,
        const Color(0xFFF4F5F4),
      );
      expect(await db.getPreference('theme_preference'), 'light');

      // Open Unified Profile & Settings Hub from top-right Profile Avatar button
      await tester.tap(find.byKey(const Key('settings_button')));
      await tester.pumpAndSettle();
      expect(find.text('Profile & Settings'), findsOneWidget);
      expect(find.text('ATHLETE PROFILE'), findsOneWidget);
    },
  );
}
