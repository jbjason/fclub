import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/config/theme/app_theme.dart';
import 'package:fclub/feature/pack_check/data/model/pack_item.dart';
import 'package:fclub/feature/pack_check/data/model/pack_session.dart';
import 'package:fclub/feature/pack_check/data/repository/pack_check_repository.dart';
import 'package:fclub/feature/pack_check/presentation/provider/pack_check_provider.dart';
import 'package:fclub/feature/pack_check/presentation/screens/pack_history_screen.dart';
import 'package:fclub/feature/pack_check/presentation/screens/pack_session_screen.dart';
import 'package:fclub/feature/pack_check/presentation/widgets/history/pack_history_hero.dart';
import 'package:fclub/feature/pack_check/presentation/widgets/history/pack_resume_session_card.dart';
import 'package:fclub/feature/pack_check/presentation/widgets/pack_item_card.dart';
import 'package:fclub/feature/pack_check/presentation/widgets/session/pack_session_hero.dart';
import 'package:fclub/feature/pack_check/presentation/widgets/shared/pack_pagination_footer.dart';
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

  testWidgets(
    'PackHistoryHero scrolls away on small screen and history paginates',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final repo = _FakePackCheckRepository(
        active: _sampleSession('active-1', 'Coxs Bazar Trip', packed: 5),
        history: List.generate(
          20,
          (i) => _sampleSession(
            'hist-$i',
            'Past Trip ${i + 1}',
            completed: true,
            packed: 3,
          ),
        ),
      );
      final provider = PackCheckProvider(repo);

      await _pumpPackWidget(
        tester,
        provider: provider,
        useDark: false,
        home: const PackHistoryScreen(),
        readyFinder: find.byType(PackHistoryHero),
      );

      expect(find.byType(PackHistoryHero), findsOneWidget);
      expect(find.byType(PackResumeSessionCard), findsOneWidget);
      expect(find.text('Past Trip 1'), findsOneWidget);
      expect(find.text('Past Trip 18'), findsNothing);

      await tester.dragUntilVisible(
        find.text('Past Trip 18'),
        find.byKey(const ValueKey('pack-history-scroll-view')),
        const Offset(0, -260),
      );
      await tester.pumpAndSettle();

      expect(find.byType(PackHistoryHero), findsNothing);
      expect(find.text('Past Trip 18'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'PackSessionScreen scrolls PackSessionHero in dark mode and paginates grid and verify',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final repo = _FakePackCheckRepository(
        active: _sampleSession(
          'active-2',
          'Sylhet Retreat',
          itemCount: 24,
          packed: 15,
        ),
      );
      final provider = PackCheckProvider(repo);

      await _pumpPackWidget(
        tester,
        provider: provider,
        useDark: true,
        home: const PackSessionScreen(),
        readyFinder: find.byType(PackSessionHero),
      );

      expect(find.byType(PackSessionHero), findsOneWidget);
      expect(find.byType(PackItemCard), findsWidgets);
      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Item 22'), findsNothing);

      await tester.dragUntilVisible(
        find.text('Item 22'),
        find.byKey(const ValueKey('pack-items-scroll-view')),
        const Offset(0, -240),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PackSessionHero), findsNothing);
      expect(find.text('Item 22'), findsOneWidget);

      provider.enterCheckMode();
      await tester.pumpAndSettle();

      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Item 14'), findsNothing);

      await tester.dragUntilVisible(
        find.text('Item 14'),
        find.byKey(const ValueKey('pack-verify-scroll-view')),
        const Offset(0, -240),
      );
      await tester.pumpAndSettle();
      expect(find.text('Item 14'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('PackPaginationFooter displays count and handles Show more', (
    tester,
  ) async {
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
              body: PackPaginationFooter(
                shownCount: 12,
                totalCount: 20,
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
        if (find.text('Showing 12 of 20').evaluate().isNotEmpty) break;
      }
    });
    await tester.pumpAndSettle();

    expect(find.text('Showing 12 of 20'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pack-load-more-button')));
    expect(tapped, 1);
  });
}

Future<void> _pumpPackWidget(
  WidgetTester tester, {
  required PackCheckProvider provider,
  required bool useDark,
  required Widget home,
  required Finder readyFinder,
}) async {
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      saveLocale: false,
      child: ChangeNotifierProvider<PackCheckProvider>.value(
        value: provider,
        child: ScreenUtilInit(
          designSize: const Size(360, 690),
          minTextAdapt: true,
          builder: (context, _) => MaterialApp(
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            theme: useDark ? AppTheme.dark(context) : AppTheme.light(context),
            home: home,
          ),
        ),
      ),
    ),
  );

  await tester.runAsync(() async {
    for (var i = 0; i < 40; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 25));
      await tester.pump();
      if (readyFinder.evaluate().isNotEmpty) break;
    }
  });
  await tester.pumpAndSettle();
}

PackSession _sampleSession(
  String id,
  String name, {
  int itemCount = 12,
  int packed = 0,
  bool completed = false,
}) {
  return PackSession(
    id: id,
    name: name,
    createdAt: DateTime(2026, 8, 12, 10, 30),
    isCompleted: completed,
    items: List.generate(
      itemCount,
      (index) => PackItem(
        id: '$id-item-$index',
        name: 'Item ${index + 1}',
        iconCodePoint: Icons.backpack_rounded.codePoint,
        isPacked: index < packed,
      ),
    ),
  );
}

class _FakePackCheckRepository implements PackCheckRepository {
  _FakePackCheckRepository({this.active, List<PackSession> history = const []})
    : _history = List<PackSession>.from(history);

  PackSession? active;
  final List<PackSession> _history;

  @override
  PackSession? loadActiveSession() => active;

  @override
  List<PackSession> loadCompletedSessions() => List.unmodifiable(_history);

  @override
  Future<void> saveSession(PackSession session) async {
    if (session.isCompleted) {
      if (active?.id == session.id) active = null;
      _history.removeWhere((s) => s.id == session.id);
      _history.insert(0, session);
    } else {
      active = session;
    }
  }

  @override
  Future<void> deleteSession(String id) async {
    _history.removeWhere((s) => s.id == id);
  }

  @override
  Future<void> clearHistory() async {
    _history.clear();
  }
}
