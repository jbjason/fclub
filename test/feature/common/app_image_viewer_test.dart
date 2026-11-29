import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/feature/club/presentation/widgets/shared/club_payment_image_preview.dart';
import 'package:fclub/feature/common/presentation/widget/image_widgets/app_image.dart';
import 'package:fclub/feature/common/presentation/widget/image_widgets/app_image_source.dart';
import 'package:fclub/feature/common/presentation/widget/image_widgets/app_image_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const preferencesChannel = MethodChannel(
    'plugins.flutter.io/shared_preferences',
  );

  final validPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAusB9Y9Zl1sAAAAASUVORK5CYII=',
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
    'AppImage opens fullscreen viewer, supports double-tap and button zoom, swipe, and close',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final gallery = [
        AppImageSource.memory(() async => validPng, title: 'receipt_1.png'),
        AppImageSource.memory(() async => validPng, title: 'receipt_2.png'),
      ];

      await _pumpTestApp(
        tester,
        home: Scaffold(
          body: Center(
            child: AppImage(
              source: gallery.first,
              gallery: gallery,
              initialIndex: 0,
              width: 96,
              height: 96,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(AppImage));
      await tester.pumpAndSettle();

      expect(find.byType(AppImageViewer), findsOneWidget);
      expect(tester.getSize(find.byType(AppImageViewer)), const Size(390, 844));
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('1.0×'), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsOneWidget);

      // Zoom in via + button
      await tester.tap(find.byKey(const ValueKey('app-image-zoom-in')));
      await tester.pumpAndSettle();
      expect(find.text('1.5×'), findsOneWidget);

      // Zoom out via - button
      await tester.tap(find.byKey(const ValueKey('app-image-zoom-out')));
      await tester.pumpAndSettle();
      expect(find.text('1.0×'), findsOneWidget);

      // Double-tap to zoom in to 2.5x, then double-tap again to reset to 1.0x
      final viewerCenter = tester.getCenter(find.byType(InteractiveViewer));
      await tester.tapAt(viewerCenter);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(viewerCenter);
      await tester.pumpAndSettle();
      expect(find.text('2.5×'), findsOneWidget);

      await tester.tapAt(viewerCenter);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(viewerCenter);
      await tester.pumpAndSettle();
      expect(find.text('1.0×'), findsOneWidget);

      // Swipe to second image
      await tester.drag(find.byType(PageView), const Offset(-350, 0));
      await tester.pumpAndSettle();
      expect(find.text('2 / 2'), findsOneWidget);

      // Close fullscreen viewer
      await tester.tap(find.byKey(const ValueKey('app-image-viewer-close')));
      await tester.pumpAndSettle();
      expect(find.byType(AppImageViewer), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ClubPaymentImagePreview opens common fullscreen viewer in Bangla dark mode',
    (tester) async {
      await _pumpTestApp(
        tester,
        locale: const Locale('bn'),
        brightness: Brightness.dark,
        home: const Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: ClubPaymentImagePreview(
                imageUrl: 'https://filemanager.deshiomart.com/storage/users/1/a.jpg',
                title: 'রসিদ',
              ),
            ),
          ),
        ),
      );

      expect(find.text('সংযুক্ত রসিদ'), findsOneWidget);

      await tester.tap(find.byType(AppImage));
      await tester.pumpAndSettle();

      expect(find.byType(AppImageViewer), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('app-image-viewer-close')));
      await tester.pumpAndSettle();
      expect(find.byType(AppImageViewer), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _pumpTestApp(
  WidgetTester tester, {
  required Widget home,
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.light,
}) async {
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
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: MyColor.primary,
              brightness: brightness,
            ),
          ),
          home: home,
        ),
      ),
    ),
  );
  for (var attempt = 0; attempt < 20; attempt++) {
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 25));
    });
    await tester.pump();
    if (find.byType(Scaffold).evaluate().isNotEmpty) break;
  }
  await tester.pumpAndSettle();
}
