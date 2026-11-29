import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme.dart';
import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/feature/club/data/model/club_month_summary.dart';
import 'package:fclub/feature/club/presentation/widgets/club_widgets/club_dashboard_hero.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/overview/kurbani_overview_hero.dart';
import 'package:fclub/feature/locker/presentation/widgets/overview/locker_balance_card.dart';
import 'package:fclub/feature/pack_check/presentation/widgets/history/pack_history_hero.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_history/tour_overview_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const preferencesChannel = MethodChannel(
    'plugins.flutter.io/shared_preferences',
  );

  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(preferencesChannel, (call) async {
          if (call.method == 'getAll') return <String, Object>{};
          return true;
        });
    await EasyLocalization.ensureInitialized();
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(preferencesChannel, null);
  });

  setUp(() {
    rootBundle.clear();
  });

  testWidgets(
    'AppTheme light and dark attach matching AppThemeColors and render all heroes',
    (tester) async {
      for (final useDark in [false, true]) {
        late AppThemeColors resolvedColors;

        await _pumpWithTheme(
          tester,
          useDark: useDark,
          child: Builder(
            builder: (context) {
              resolvedColors = context.appColors;
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ClubDashboardHero(
                      summary: ClubMonthSummary(
                        month: DateTime(2026, 8),
                        memberCount: 4,
                        target: 20000,
                        collected: 15000,
                        pending: 5000,
                        rejected: 0,
                      ),
                      isAdmin: true,
                    ),
                    const SizedBox(height: 12),
                    const LockerBalanceCard(
                      currentCash: 12500,
                      collected: 20000,
                      spent: 7500,
                      participantCount: 5,
                      pendingCount: 1,
                      isAdmin: true,
                    ),
                    const SizedBox(height: 12),
                    const TourOverviewHeader(
                      projectName: 'Sundarbans',
                      eventCount: 2,
                      hasActiveEvent: false,
                    ),
                    const SizedBox(height: 12),
                    const KurbaniOverviewHero(
                      projectName: 'Eid Pool',
                      activeEvent: null,
                      completedCount: 1,
                    ),
                    const SizedBox(height: 12),
                    const PackHistoryHero(
                      activeSession: null,
                      completedCount: 3,
                    ),
                  ],
                ),
              );
            },
          ),
        );

        expect(resolvedColors.isDark, useDark);
        expect(find.byType(ClubDashboardHero), findsOneWidget);
        expect(find.byType(LockerBalanceCard), findsOneWidget);
        expect(find.byType(TourOverviewHeader), findsOneWidget);
        expect(find.byType(KurbaniOverviewHero), findsOneWidget);
        expect(find.byType(PackHistoryHero), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );
}

Future<void> _pumpWithTheme(
  WidgetTester tester, {
  required bool useDark,
  required Widget child,
}) async {
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      saveLocale: false,
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        builder: (context, _) => MaterialApp(
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          theme: AppTheme.light(context),
          darkTheme: AppTheme.dark(context),
          themeMode: useDark ? ThemeMode.dark : ThemeMode.light,
          home: Scaffold(body: child),
        ),
      ),
    ),
  );
  for (var attempt = 0; attempt < 20; attempt++) {
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 25));
    });
    await tester.pump();
    if (find.text('Sundarbans').evaluate().isNotEmpty) break;
  }
  await tester.pumpAndSettle();
}
