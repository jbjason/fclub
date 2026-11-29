import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme.dart';
import 'package:fclub/feature/locker/data/models/locker_participant.dart';
import 'package:fclub/feature/locker/data/models/locker_project.dart';
import 'package:fclub/feature/locker/data/models/locker_transaction.dart';
import 'package:fclub/feature/locker/presentation/provider/locker_provider.dart';
import 'package:fclub/feature/locker/presentation/screens/locker_screen.dart';
import 'package:fclub/feature/locker/presentation/widgets/overview/locker_activity_filter_bar.dart';
import 'package:fclub/feature/locker/presentation/widgets/overview/locker_balance_card.dart';
import 'package:fclub/feature/locker/presentation/widgets/overview/locker_transaction_list.dart';
import 'package:fclub/feature/locker/presentation/widgets/overview/locker_transaction_tile.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_pagination_footer.dart';
import 'package:fclub/feature/locker/presentation/widgets/shared/locker_state_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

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

  List<LockerParticipant> sampleParticipants() => const [
    LockerParticipant(
      id: 'u1',
      username: 'Ayesha',
      email: 'ayesha@example.com',
      profilePic: '',
    ),
    LockerParticipant(
      id: 'u2',
      username: 'Bilal',
      email: 'bilal@example.com',
      profilePic: '',
    ),
  ];

  List<LockerTransaction> sampleTransactions(int count) {
    return List.generate(
      count,
      (index) => LockerTransaction(
        id: 'tx-$index',
        type: index.isEven
            ? LockerTransactionType.contribution
            : LockerTransactionType.expense,
        amount: 500 + index * 25,
        userId: index.isEven ? 'u1' : 'u2',
        status: index == 0
            ? LockerTransactionStatus.pending
            : LockerTransactionStatus.approved,
        submittedBy: 'u1',
        submittedAt: DateTime(2026, 7, 1 + (index % 28)),
        note: 'Locker Entry ${index + 1}',
      ),
    );
  }

  testWidgets(
    'LockerBalanceCard scrolls away on small screens and transactions paginate cleanly',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final fakeProvider = _FakeLockerProvider(
        project: const LockerProject(
          id: 'locker',
          name: 'Emergency Locker',
          adminId: 'u1',
        ),
        participants: sampleParticipants(),
        transactions: sampleTransactions(30),
        isAdmin: true,
        canAccessProject: true,
        canManageParticipants: true,
      );

      await _pumpLockerTest(
        tester,
        provider: fakeProvider,
        useDark: false,
        readyFinder: find.byType(LockerBalanceCard),
      );

      final heroTopBefore = tester
          .getTopLeft(find.byType(LockerBalanceCard))
          .dy;
      expect(find.text('Locker Entry 1'), findsOneWidget);
      expect(find.text('Locker Entry 13'), findsNothing);

      // Scroll down partially first: hero scrolls upward/away.
      await tester.drag(
        find.byKey(const ValueKey('locker-scroll-view')),
        const Offset(0, -320),
      );
      await tester.pumpAndSettle();

      if (find.byType(LockerBalanceCard).evaluate().isNotEmpty) {
        expect(
          tester.getTopLeft(find.byType(LockerBalanceCard)).dy,
          lessThan(heroTopBefore),
        );
      }

      // Scrolling toward the bottom auto-loads additional pages up to item 30.
      await tester.scrollUntilVisible(
        find.text('Locker Entry 15'),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Locker Entry 15'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Locker Entry 30'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Locker Entry 30'), findsOneWidget);
      expect(find.byType(LockerTransactionTile), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('LockerPaginationFooter displays count and handles Show more', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var tapped = 0;
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('en'),
        saveLocale: false,
        child: ScreenUtilInit(
          designSize: const Size(360, 690),
          minTextAdapt: true,
          builder: (context, _) => MaterialApp(
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            theme: AppTheme.light(context),
            home: Scaffold(
              body: LockerPaginationFooter(
                shownCount: 12,
                totalCount: 30,
                onLoadMore: () => tapped++,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.runAsync(() async {
      for (var i = 0; i < 40; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump();
        if (find.text('Showing 12 of 30').evaluate().isNotEmpty) break;
      }
    });
    await tester.pumpAndSettle();

    expect(find.text('Showing 12 of 30'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('locker-load-more-button')));
    expect(tapped, 1);
  });

  testWidgets(
    'Locker empty state scrolls cleanly with LockerBalanceCard and dark theme',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final fakeProvider = _FakeLockerProvider(
        project: const LockerProject(
          id: 'locker',
          name: 'Empty Vault',
          adminId: 'u1',
        ),
        participants: sampleParticipants(),
        transactions: const [],
        isAdmin: false,
        canAccessProject: true,
        canManageParticipants: false,
      );

      await _pumpLockerTest(
        tester,
        provider: fakeProvider,
        useDark: true,
        readyFinder: find.byType(LockerBalanceCard),
      );

      expect(find.byType(LockerTransactionList), findsOneWidget);
      expect(find.byType(LockerStatePanel), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'LockerActivityFilterBar filters contributions, expenses, and pending cleanly',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final fakeProvider = _FakeLockerProvider(
        project: const LockerProject(
          id: 'locker',
          name: 'Treasury Club',
          adminId: 'u1',
        ),
        participants: sampleParticipants(),
        transactions: [
          LockerTransaction(
            id: 'tx-c1',
            type: LockerTransactionType.contribution,
            amount: 1500,
            userId: 'u1',
            note: 'Deposit Note',
            status: LockerTransactionStatus.approved,
            submittedAt: DateTime(2026, 8, 12),
            submittedBy: 'u1',
          ),
          LockerTransaction(
            id: 'tx-e1',
            type: LockerTransactionType.expense,
            amount: 450,
            userId: 'u2',
            note: 'Expense Note',
            status: LockerTransactionStatus.pending,
            submittedAt: DateTime(2026, 8, 13),
            submittedBy: 'u2',
          ),
        ],
        isAdmin: true,
        canAccessProject: true,
        canManageParticipants: true,
      );

      await _pumpLockerTest(
        tester,
        provider: fakeProvider,
        useDark: false,
        readyFinder: find.byType(LockerActivityFilterBar),
      );

      expect(find.byType(LockerTransactionTile), findsNWidgets(2));

      await tester.tap(
        find.descendant(
          of: find.byType(LockerActivityFilterBar),
          matching: find.text('Contribution'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Deposit Note'), findsOneWidget);
      expect(find.text('Expense Note'), findsNothing);

      await tester.tap(
        find.descendant(
          of: find.byType(LockerActivityFilterBar),
          matching: find.text('Pending'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Expense Note'), findsOneWidget);
      expect(find.text('Deposit Note'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _pumpLockerTest(
  WidgetTester tester, {
  required _FakeLockerProvider provider,
  required bool useDark,
  required Finder readyFinder,
}) async {
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      saveLocale: false,
      child: ChangeNotifierProvider<LockerProvider>.value(
        value: provider,
        child: ScreenUtilInit(
          designSize: const Size(360, 690),
          minTextAdapt: true,
          builder: (context, _) => MaterialApp(
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            theme: useDark ? AppTheme.dark(context) : AppTheme.light(context),
            home: const LockerScreen(),
          ),
        ),
      ),
    ),
  );

  await tester.runAsync(() async {
    for (var i = 0; i < 40; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await tester.pump();
      if (readyFinder.evaluate().isNotEmpty) break;
    }
  });
  await tester.pumpAndSettle();
}

class _FakeLockerProvider extends ChangeNotifier implements LockerProvider {
  _FakeLockerProvider({
    required this.project,
    required this.participants,
    required this.transactions,
    required this.isAdmin,
    required this.canAccessProject,
    required this.canManageParticipants,
  });

  @override
  final LockerProject? project;

  @override
  final List<LockerParticipant> participants;

  @override
  final List<LockerTransaction> transactions;

  @override
  final bool isAdmin;

  @override
  final bool canAccessProject;

  @override
  final bool canManageParticipants;

  @override
  String get projectName => project?.name ?? 'Locker';

  @override
  bool get isLoading => false;

  @override
  bool get isSubmitting => false;

  @override
  bool get isLoadingParticipants => false;

  @override
  String? get loadError => null;

  @override
  String? get actionError => null;

  @override
  double get totalContributions => transactions
      .where(
        (t) =>
            t.type == LockerTransactionType.contribution &&
            t.status == LockerTransactionStatus.approved,
      )
      .fold(0, (sum, t) => sum + t.amount);

  @override
  double get totalExpenses => transactions
      .where(
        (t) =>
            t.type == LockerTransactionType.expense &&
            t.status == LockerTransactionStatus.approved,
      )
      .fold(0, (sum, t) => sum + t.amount);

  @override
  double get currentCash => totalContributions - totalExpenses;

  @override
  Future<void> initialize({bool force = false}) async {}

  @override
  Future<void> reviewTransaction(
    String transactionId,
    LockerTransactionStatus status,
  ) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
