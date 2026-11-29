import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_animal_part.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_event.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_expense.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_participant.dart';
import 'package:fclub/feature/kurbani/data/services/kurbani_calculator.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/details/animal_parts/kurbani_animal_part_tile.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/details/animal_parts/kurbani_animal_weight_card.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/details/expenses/kurbani_expense_tile.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/details/kurbani_empty_state.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/details/kurbani_event_hero.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/details/kurbani_event_tab_bar.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/details/settlement/kurbani_balance_tile.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/details/settlement/kurbani_settlement_overview.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/overview/kurbani_event_card.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/overview/kurbani_overview_hero.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_paginated_tab_view.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_pagination_footer.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_section_header.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_state_panel.dart';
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
    'KurbaniEventHero scrolls away on small screens, segmented bar pins, and tabs paginate',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final participants = [
        KurbaniParticipant(
          id: 'u1',
          username: 'Ayesha',
          email: 'ayesha@example.com',
          profilePic: '',
          contribution: 15000,
          paidStatus: KurbaniPaidStatus.paid,
          joinedAt: DateTime(2026, 6),
        ),
        KurbaniParticipant(
          id: 'u2',
          username: 'Bilal',
          email: 'bilal@example.com',
          profilePic: '',
          contribution: 15000,
          paidStatus: KurbaniPaidStatus.pending,
          joinedAt: DateTime(2026, 6),
        ),
      ];

      final expenses = List.generate(
        18,
        (index) => KurbaniExpense(
          id: 'exp-$index',
          title: 'Expense Item ${index + 1}',
          amount: 500 + index * 10,
          paidByMemberId: 'u1',
          note: null,
          createdBy: 'u1',
          createdAt: DateTime(2026, 6, 1 + index),
        ),
      );

      final parts = List.generate(
        5,
        (index) => KurbaniAnimalPart(
          id: 'part-$index',
          name: 'meat',
          weightKg: 10.0 + index,
          assignedToUid: 'u1',
          note: null,
          createdBy: 'u1',
          createdAt: DateTime(2026, 6),
        ),
      );

      final event = KurbaniEvent(
        id: 'ev1',
        name: 'Kurbani 1447',
        status: KurbaniEventStatus.active,
        createdAt: DateTime(2026, 6),
        updatedAt: DateTime(2026, 6),
      );

      await _pumpShell(
        tester,
        _TestKurbaniDetailsShell(
          event: event,
          participants: participants,
          expenses: expenses,
          parts: parts,
        ),
        readyFinder: find.byType(KurbaniEventHero),
      );

      // Hero starts above the segmented bar, and only the first 12 expenses render initially.
      expect(find.byType(KurbaniEventHero), findsOneWidget);
      expect(find.text('Expense Item 1'), findsOneWidget);
      expect(find.text('Expense Item 18'), findsNothing);
      expect(find.byKey(const ValueKey('kurbani-load-more-button')), findsNothing);

      final heroTopBefore = tester.getTopLeft(find.byType(KurbaniEventHero)).dy;
      final tabTopBefore = tester
          .getTopLeft(find.byType(CupertinoSlidingSegmentedControl<int>))
          .dy;

      // Scroll down inside the NestedScrollView: hero scrolls upward while segmented bar pins.
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -350),
      );
      await tester.pumpAndSettle();

      if (find.byType(KurbaniEventHero).evaluate().isNotEmpty) {
        expect(
          tester.getTopLeft(find.byType(KurbaniEventHero)).dy,
          lessThan(heroTopBefore),
        );
      }
      expect(
        find.byType(CupertinoSlidingSegmentedControl<int>),
        findsOneWidget,
      );
      expect(
        tester
            .getTopLeft(find.byType(CupertinoSlidingSegmentedControl<int>))
            .dy,
        lessThan(tabTopBefore),
      );

      // Scroll further so auto-pagination loads Expense Item 18 and updates the footer count.
      await tester.scrollUntilVisible(
        find.text('Showing 18 of 18'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(find.text('Expense Item 18'), findsOneWidget);
      expect(find.text('Showing 18 of 18'), findsOneWidget);

      // Switch to Settlement tab via iOS segmented control.
      await tester.tap(find.text('Settlement'));
      await tester.pumpAndSettle();
      expect(find.byType(KurbaniSettlementOverview), findsOneWidget);
      expect(find.byType(KurbaniBalanceTile), findsNWidgets(2));

      // Switch to Animal parts tab via iOS segmented control.
      await tester.tap(find.text('Animal parts'));
      await tester.pumpAndSettle();
      expect(find.byType(KurbaniAnimalWeightCard), findsOneWidget);
      expect(find.byType(KurbaniAnimalPartTile), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'KurbaniOverview widgets render compactly in light and dark themes on small screen',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final event = KurbaniEvent(
        id: 'ev1',
        name: 'Kurbani 1447',
        status: KurbaniEventStatus.completed,
        createdAt: DateTime(2026, 6),
        updatedAt: DateTime(2026, 6),
      );

      for (final dark in [false, true]) {
        await _pumpShell(
          tester,
          Scaffold(
            body: CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      children: [
                        KurbaniOverviewHero(
                          projectName: 'Eid Group',
                          activeEvent: null,
                          completedCount: 15,
                        ),
                        const SizedBox(height: 12),
                        const KurbaniSectionHeader(
                          title: 'Current event',
                          subtitle: 'No event is currently active',
                          icon: Icons.auto_awesome_rounded,
                          accent: MyColor.success,
                        ),
                        const SizedBox(height: 8),
                        const KurbaniStatePanel(
                          compact: true,
                          icon: Icons.nightlight_outlined,
                          title: 'Ready',
                          message: 'Create a new event to start tracking.',
                        ),
                        const SizedBox(height: 12),
                        KurbaniEventCard(
                          event: event,
                          onOpen: () {},
                          canManage: true,
                        ),
                        KurbaniPaginationFooter(
                          shownCount: 10,
                          totalCount: 15,
                          onLoadMore: () {},
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          useDark: dark,
          readyFinder: find.byType(KurbaniOverviewHero),
        );

        expect(find.byType(KurbaniOverviewHero), findsOneWidget);
        expect(
          find.byKey(const ValueKey('kurbani-load-more-button')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }
    },
  );
}

class _TestKurbaniDetailsShell extends StatefulWidget {
  const _TestKurbaniDetailsShell({
    required this.event,
    required this.participants,
    required this.expenses,
    required this.parts,
  });

  final KurbaniEvent event;
  final List<KurbaniParticipant> participants;
  final List<KurbaniExpense> expenses;
  final List<KurbaniAnimalPart> parts;

  @override
  State<_TestKurbaniDetailsShell> createState() =>
      _TestKurbaniDetailsShellState();
}

class _TestKurbaniDetailsShellState extends State<_TestKurbaniDetailsShell>
    with SingleTickerProviderStateMixin {
  late final TabController _controller = TabController(length: 3, vsync: this);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summary = KurbaniCalculator.calculate(
      participants: widget.participants,
      expenses: widget.expenses,
    );
    final totalWeight = widget.parts.fold<double>(
      0,
      (sum, part) => sum + part.weightKg,
    );

    return Scaffold(
      appBar: AppBar(title: Text(widget.event.name)),
      body: NestedScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        headerSliverBuilder: (context, _) => [
          SliverToBoxAdapter(
            child: KurbaniEventHero(
              event: widget.event,
              summary: summary,
              participantCount: widget.participants.length,
            ),
          ),
          SliverOverlapAbsorber(
            handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
            sliver: SliverPersistentHeader(
              pinned: true,
              delegate: KurbaniSegmentedTabHeaderDelegate(
                controller: _controller,
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _controller,
          children: [
            KurbaniPaginatedTabView(
              storageKey: 'test-kurbani-expenses',
              onRefresh: () async {},
              header: const KurbaniSectionHeader(
                title: 'Expense Ledger',
                subtitle: 'Total costs',
                icon: Icons.receipt_long_rounded,
                accent: MyColor.secondary,
              ),
              itemCount: widget.expenses.length,
              itemBuilder: (context, index) => KurbaniExpenseTile(
                expense: widget.expenses[index],
                participants: widget.participants,
              ),
              emptyWidget: const KurbaniEmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'Empty',
                message: 'None',
              ),
            ),
            KurbaniPaginatedTabView(
              storageKey: 'test-kurbani-settlement',
              onRefresh: () async {},
              topContent: KurbaniSettlementOverview(summary: summary),
              header: const KurbaniSectionHeader(
                title: 'Member Settlement',
                subtitle: 'Balances',
                icon: Icons.balance_rounded,
                accent: MyColor.primary,
              ),
              itemCount: summary.memberBalances.length,
              itemBuilder: (context, index) => KurbaniBalanceTile(
                balance: summary.memberBalances[index],
                participant: widget.participants[index],
              ),
              emptyWidget: const KurbaniEmptyState(
                icon: Icons.people_outline_rounded,
                title: 'Empty',
                message: 'None',
              ),
            ),
            KurbaniPaginatedTabView(
              storageKey: 'test-kurbani-parts',
              onRefresh: () async {},
              topContent: KurbaniAnimalWeightCard(
                totalWeight: totalWeight,
                partCount: widget.parts.length,
                assignedCount: widget.parts.length,
              ),
              header: const KurbaniSectionHeader(
                title: 'Animal Parts',
                subtitle: 'Distributed shares',
                icon: Icons.set_meal_rounded,
                accent: MyColor.warning,
              ),
              itemCount: widget.parts.length,
              itemBuilder: (context, index) => KurbaniAnimalPartTile(
                part: widget.parts[index],
                participants: widget.participants,
                totalWeight: totalWeight,
              ),
              emptyWidget: const KurbaniEmptyState(
                icon: Icons.set_meal_outlined,
                title: 'Empty',
                message: 'None',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _pumpShell(
  WidgetTester tester,
  Widget child, {
  required Finder readyFinder,
  bool useDark = false,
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
