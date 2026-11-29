import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/feature/club/data/model/club_month_summary.dart';
import 'package:fclub/feature/club/presentation/widgets/club_widgets/club_dashboard_hero.dart';
import 'package:fclub/feature/club/presentation/widgets/club_widgets/club_month_summary_card.dart';
import 'package:fclub/feature/club/presentation/widgets/club_widgets/club_overview_tab.dart';
import 'package:fclub/feature/club/presentation/widgets/club_widgets/club_segmented_tab_bar.dart';
import 'package:fclub/feature/club/presentation/widgets/shared/club_pagination_footer.dart';
import 'package:flutter/cupertino.dart';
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
    'ClubDashboardHero scrolls away on small screens and overview paginates',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final summaries = List.generate(
        30,
        (index) => ClubMonthSummary(
          month: DateTime(2026, 8 - index),
          memberCount: 4,
          target: 20000,
          collected: 15000,
          pending: 5000,
          rejected: 0,
        ),
      );

      await _pumpTest(
        tester,
        _TestClubShell(summaries: summaries),
        readyFinder: find.byType(ClubDashboardHero),
      );

      final heroTopBefore = tester.getTopLeft(find.byType(ClubDashboardHero)).dy;
      final tabTopBefore = tester
          .getTopLeft(find.byType(CupertinoSlidingSegmentedControl<int>))
          .dy;

      // Scroll down: hero scrolls out of view while segmented tab bar stays pinned.
      await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -350));
      await tester.pumpAndSettle();

      if (find.byType(ClubDashboardHero).evaluate().isNotEmpty) {
        expect(
          tester.getTopLeft(find.byType(ClubDashboardHero)).dy,
          lessThan(heroTopBefore),
        );
      }
      expect(
        tester
            .getTopLeft(find.byType(CupertinoSlidingSegmentedControl<int>))
            .dy,
        lessThanOrEqualTo(tabTopBefore),
      );

      // Scroll to bottom: auto-pagination loads remaining pages until all 30 are shown.
      await tester.scrollUntilVisible(
        find.text('Showing 30 of 30 payments'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();

      expect(find.text('Showing 30 of 30 payments'), findsOneWidget);
      expect(find.byKey(const ValueKey('club-load-more-button')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('ClubSegmentedTabHeaderDelegate switches tabs cleanly', (
    tester,
  ) async {
    await _pumpTest(
      tester,
      _TestClubShell(
        summaries: [
          ClubMonthSummary(
            month: DateTime(2026, 8),
            memberCount: 2,
            target: 10000,
            collected: 5000,
            pending: 0,
            rejected: 0,
          ),
        ],
      ),
      readyFinder: find.byType(ClubMonthSummaryCard),
    );

    expect(find.byType(ClubMonthSummaryCard), findsOneWidget);
    await tester.tap(find.text('Payments'));
    await tester.pumpAndSettle();
    expect(find.text('second-tab-body'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ClubPaginationFooter invokes onLoadMore when more items exist', (
    tester,
  ) async {
    var tapped = 0;
    await _pumpTest(
      tester,
      Scaffold(
        body: Center(
          child: ClubPaginationFooter(
            shownCount: 15,
            totalCount: 32,
            onLoadMore: () => tapped++,
          ),
        ),
      ),
      readyFinder: find.byType(ClubPaginationFooter),
    );

    expect(find.text('Showing 15 of 32 payments'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('club-load-more-button')));
    await tester.pump();
    expect(tapped, 1);
  });
}

class _TestClubShell extends StatefulWidget {
  const _TestClubShell({required this.summaries});

  final List<ClubMonthSummary> summaries;

  @override
  State<_TestClubShell> createState() => _TestClubShellState();
}

class _TestClubShellState extends State<_TestClubShell>
    with SingleTickerProviderStateMixin {
  late final TabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('F club')),
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverToBoxAdapter(
            child: ClubDashboardHero(
              summary: widget.summaries.first,
              isAdmin: true,
            ),
          ),
          SliverOverlapAbsorber(
            handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
            sliver: SliverPersistentHeader(
              pinned: true,
              delegate: ClubSegmentedTabHeaderDelegate(controller: _controller),
            ),
          ),
        ],
        body: TabBarView(
          controller: _controller,
          children: [
            ClubOverviewTab(summaries: widget.summaries),
            const Center(child: Text('second-tab-body')),
          ],
        ),
      ),
    );
  }
}

Future<void> _pumpTest(
  WidgetTester tester,
  Widget child, {
  required Finder readyFinder,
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
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: MyColor.primary),
          ),
          home: child,
        ),
      ),
    ),
  );
  for (var attempt = 0; attempt < 20; attempt++) {
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 25));
    });
    await tester.pump();
    if (readyFinder.evaluate().isNotEmpty) break;
  }
  await tester.pumpAndSettle();
}
