import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/feature/tour/data/models/tour_expense.dart';
import 'package:fclub/feature/tour/data/models/tour_participant.dart';
import 'package:fclub/feature/tour/data/models/tour_personal_expense.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_cost_action_sheet.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_expense_filter.dart';
import 'package:fclub/feature/tour/presentation/widgets/tour_details/tour_expenses_tab.dart';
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

  testWidgets(
    'All combines shared and private purchases; filters keep them separate',
    (tester) async {
      await _pump(
        tester,
        const Locale('en'),
        TourExpensesTab(
          expenses: [_shared],
          personalExpenses: [_personal],
          members: [_member],
          personalLoading: false,
        ),
      );

      expect(find.text('Shared lunch'), findsOneWidget);
      expect(find.text('Family gifts'), findsOneWidget);
      expect(find.text('৳1,400'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(TourExpenseFilter),
          matching: find.text('Personal'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Shared lunch'), findsNothing);
      expect(find.text('Family gifts'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(TourExpenseFilter),
          matching: find.text('Shared'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Shared lunch'), findsOneWidget);
      expect(find.text('Family gifts'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('member sees only the personal action in Bangla', (tester) async {
    await _pump(
      tester,
      const Locale('bn'),
      TourCostActionSheet(
        canManageShared: false,
        onAddExpense: () {},
        onAddPersonalExpense: () {},
        onAddExtraPayment: () {},
      ),
    );

    expect(find.text('ব্যক্তিগত কেনাকাটা'), findsOneWidget);
    expect(find.text('ট্যুরের যৌথ খরচ'), findsNothing);
    expect(find.text('অতিরিক্ত পেমেন্ট যোগ করুন'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

final _member = TourParticipant(
  id: 'member-1',
  username: 'Member',
  email: 'member@example.com',
  profilePic: '',
  avatarColorIndex: 0,
  paidToManager: 0,
  joinedAt: DateTime(2026, 11, 17),
);

final _shared = TourExpense(
  id: 'shared-1',
  title: 'Shared lunch',
  amount: 1000,
  category: TourExpenseCategory.food,
  paidByMemberId: 'member-1',
  paidByAllMembers: false,
  beneficiaryMemberIds: const ['member-1'],
  note: null,
  createdBy: 'member-1',
  createdAt: DateTime(2026, 11, 17, 12),
);

final _personal = TourPersonalExpense(
  id: 'personal-1',
  title: 'Family gifts',
  amount: 400,
  category: TourExpenseCategory.misc,
  createdAt: DateTime(2026, 11, 17, 13),
);

Future<void> _pump(WidgetTester tester, Locale locale, Widget child) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: locale,
      saveLocale: false,
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        builder: (context, _) => MaterialApp(
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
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
    if (find.byType(Scrollable).evaluate().isNotEmpty) break;
  }
  await tester.pumpAndSettle();
  expect(find.byType(Scrollable), findsWidgets);
}
