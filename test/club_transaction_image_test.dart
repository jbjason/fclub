import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/feature/club/data/model/club_member.dart';
import 'package:fclub/feature/club/data/model/club_payment.dart';
import 'package:fclub/feature/club/presentation/widgets/club_widgets/club_payment_card.dart';
import 'package:fclub/feature/club/presentation/widgets/payment_details/club_payment_detail_tile.dart';
import 'package:fclub/feature/club/presentation/widgets/shared/club_payment_image_preview.dart';
import 'package:fclub/feature/common/data/model/picked_attachment.dart';
import 'package:fclub/feature/common/data/repository/attachment_repository.dart';
import 'package:fclub/feature/common/presentation/provider/attachment_selection_controller.dart';
import 'package:fclub/feature/common/presentation/provider/image_storage_provider.dart';
import 'package:fclub/feature/common/presentation/widget/image_widgets/app_image.dart';
import 'package:fclub/feature/common/presentation/widget/image_widgets/app_image_viewer.dart';
import 'package:fclub/feature/common/presentation/widget/picker_widgets/attachment_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'support/fake_image_storage_repository.dart';

class _FakeAttachmentRepository implements AttachmentRepository {
  _FakeAttachmentRepository(this.picked);
  final List<PickedAttachment> picked;

  @override
  Future<List<PickedAttachment>> pick(
    AttachmentSource source, {
    required bool multiple,
    required int limit,
  }) async => picked;

  @override
  Future<List<PickedAttachment>> recoverLost() async => const [];
}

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

  test('ClubPayment stores and updates imageUrl', () {
    final payment = ClubPayment(
      id: 'p1',
      userId: 'u1',
      amount: 5000,
      month: '2026-08',
      status: PaymentStatus.pending,
      paymentMethod: PaymentMethod.cash,
      submittedBy: 'u1',
      submittedAt: DateTime(2026, 8, 12),
      imageUrl: 'https://filemanager.deshiomart.com/storage/users/1/a.png',
    );

    expect(payment.hasImage, isTrue);
    expect(
      payment.imageUrl,
      'https://filemanager.deshiomart.com/storage/users/1/a.png',
    );

    final updated = payment.copyWith(
      status: PaymentStatus.paid,
      imageUrl: 'https://filemanager.deshiomart.com/storage/users/1/b.png',
    );
    expect(updated.status, PaymentStatus.paid);
    expect(
      updated.imageUrl,
      'https://filemanager.deshiomart.com/storage/users/1/b.png',
    );

    final withoutImage = ClubPayment(
      id: 'p2',
      userId: 'u1',
      amount: 5000,
      month: '2026-08',
      status: PaymentStatus.pending,
      paymentMethod: PaymentMethod.cash,
      submittedBy: 'u1',
      submittedAt: DateTime(2026, 8, 12),
    );
    expect(withoutImage.hasImage, isFalse);
  });

  test('uploadThenPersist uploads to club_transactions and passes primaryUrl', () async {
    final repo = FakeImageStorageRepository();
    final provider = ImageStorageProvider(repo);
    addTearDown(provider.dispose);

    final attachment = PickedAttachment(
      file: XFile.fromData(
        validPng,
        name: 'receipt.png',
        path: 'receipt.png',
        mimeType: 'image/png',
      ),
      size: validPng.length,
      isImage: true,
    );

    String? savedImageUrl;
    final ok = await provider.uploadThenPersist<bool>(
      files: [attachment],
      folderName: 'club_transactions',
      persist: (uploaded) async {
        savedImageUrl = uploaded?.primaryUrl;
        return true;
      },
    );

    expect(ok, isTrue);
    expect(repo.folders.single.name, 'club_transactions');
    expect(savedImageUrl, contains('receipt.png'));
  });

  testWidgets('AttachmentPicker picks a single image with AttachmentSelectionController', (
    tester,
  ) async {
    final attachment = PickedAttachment(
      file: XFile.fromData(
        validPng,
        name: 'slip.png',
        path: 'slip.png',
        mimeType: 'image/png',
      ),
      size: validPng.length,
      isImage: true,
    );
    final controller = AttachmentSelectionController(
      _FakeAttachmentRepository([attachment]),
      multiple: false,
      maxCount: 1,
    );
    addTearDown(controller.dispose);

    await _pumpWidget(
      tester,
      AttachmentPicker(
        controller: controller,
        allowFiles: false,
        localOnly: false,
      ),
      readyFinder: find.byType(AttachmentPicker),
    );

    await controller.pick(AttachmentSource.gallery);
    await tester.pumpAndSettle();

    expect(controller.items.length, 1);
    expect(find.text('slip.png'), findsOneWidget);
    expect(find.byType(AppImage), findsOneWidget);
  });

  testWidgets(
    'ClubPaymentCard and ClubPaymentDetailTile show image preview and open AppImageViewer',
    (tester) async {
      final payment = ClubPayment(
        id: 'p1',
        userId: 'member-1',
        amount: 5000,
        month: '2026-08',
        status: PaymentStatus.pending,
        paymentMethod: PaymentMethod.mobileWallet,
        submittedBy: 'member-1',
        submittedAt: DateTime(2026, 8, 12, 21, 57),
        imageUrl: 'https://filemanager.deshiomart.com/storage/users/1/slip.png',
      );
      const member = ClubMember(
        id: 'member-1',
        name: 'Member One',
        email: 'member@fundora.app',
        profilePic: '',
      );

      await _pumpWidget(
        tester,
        ListView(
          children: [
            ClubPaymentCard(
              payment: payment,
              member: member,
              isAdmin: true,
              onStatusChanged: (_) {},
            ),
            ClubPaymentDetailTile(payment: payment),
          ],
        ),
        readyFinder: find.byType(ClubPaymentImagePreview),
      );

      expect(find.byType(ClubPaymentImagePreview), findsNWidgets(2));
      expect(find.byType(AppImage), findsNWidgets(2));

      await tester.tap(find.byType(AppImage).first);
      await tester.pumpAndSettle();

      expect(find.byType(AppImageViewer), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('app-image-viewer-close')));
      await tester.pumpAndSettle();
      expect(find.byType(AppImageViewer), findsNothing);
    },
  );
}

Future<void> _pumpWidget(
  WidgetTester tester,
  Widget child, {
  Finder? readyFinder,
}) async {
  tester.view.physicalSize = const Size(390, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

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
    if (readyFinder != null && readyFinder.evaluate().isNotEmpty) break;
  }
  await tester.pumpAndSettle();
}
