import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/feature/tour/data/models/tour_expense.dart';
import 'package:fclub/feature/tour/data/models/tour_personal_expense.dart';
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
    'Tour expenses reveal later shared records alongside personal purchases',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final expenses = List.generate(
        14,
        (index) => TourExpense(
          id: 'shared-$index',
          title: 'Shared $index',
          amount: 100,
          category: TourExpenseCategory.food,
          paidByMemberId: null,
          paidByAllMembers: true,
          beneficiaryMemberIds: const [],
          note: null,
          createdBy: 'member-1',
          createdAt: DateTime(2026, 1, index + 1),
        ),
      );
      final personal = TourPersonalExpense(
        id: 'personal-1',
        title: 'Family shopping',
        amount: 250,
        category: TourExpenseCategory.misc,
        createdAt: DateTime(2026, 2, 1),
      );

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('bn')],
          path: 'assets/translations',
          fallbackLocale: const Locale('en'),
          startLocale: const Locale('en'),
          saveLocale: false,
          child: ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (context, _) => MaterialApp(
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              home: Scaffold(
                body: TourExpensesTab(
                  expenses: expenses,
                  personalExpenses: [personal],
                  members: const [],
                  personalLoading: false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Family shopping'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Shared 0'),
        280,
        scrollable: find.byType(Scrollable).last,
        maxScrolls: 30,
      );
      expect(find.text('Shared 0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
