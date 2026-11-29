import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/feature/club/presentation/provider/club_provider.dart';
import 'package:fclub/feature/club/presentation/widgets/add_entry/club_payment_form.dart';
import 'package:fclub/feature/club/presentation/widgets/member_management/club_member_management_sheet.dart';
import 'package:fclub/feature/common/data/repository/attachment_repository.dart';
import 'package:fclub/feature/common/presentation/provider/attachment_selection_controller.dart';
import 'package:fclub/feature/common/presentation/provider/image_storage_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ClubAddEntryScreen extends StatefulWidget {
  const ClubAddEntryScreen({super.key, this.initialMonth});

  final DateTime? initialMonth;

  @override
  State<ClubAddEntryScreen> createState() => _ClubAddEntryScreenState();
}

class _ClubAddEntryScreenState extends State<ClubAddEntryScreen> {
  late final AttachmentSelectionController _attachments;

  @override
  void initState() {
    super.initState();
    _attachments = AttachmentSelectionController(
      context.read<AttachmentRepository>(),
      multiple: false,
      maxCount: 1,
    );
  }

  @override
  void dispose() {
    _attachments.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClubProvider>();
    final images = context.watch<ImageStorageProvider>();
    final busy = provider.isSubmitting || images.busy;

    return PopScope<Object?>(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(provider.isAdmin ? 'Record payment' : 'Submit payment'),
        ),
        body: ClubPaymentForm(
          members: provider.members,
          currentMember: provider.currentMember,
          isAdmin: provider.isAdmin,
          isSubmitting: busy,
          isUploadingImage: images.busy,
          attachments: _attachments,
          initialMonth: widget.initialMonth,
          suggestedAmount: provider.monthlyTargetPerMember,
          onManageMembers: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const ClubMemberManagementSheet(),
          ),
          onSubmit:
              ({
                required memberId,
                required amount,
                required month,
                required paymentMethod,
                note,
              }) async {
                final club = context.read<ClubProvider>();
                final imageStorage = context.read<ImageStorageProvider>();
                if (club.isSubmitting ||
                    imageStorage.busy ||
                    _attachments.busy) {
                  return;
                }
                club.clearActionError();
                imageStorage.clearError();

                final imageFiles = _attachments.items
                    .where((item) => item.isImage)
                    .toList(growable: false);

                final saved = await imageStorage.uploadThenPersist<bool>(
                  files: imageFiles,
                  folderName: 'club_transactions',
                  mapPersistErrorKey: (_) => 'club_error_payment_save',
                  persist: (uploaded) async {
                    await club.submitPayment(
                      memberId: memberId,
                      amount: amount,
                      month: month,
                      paymentMethod: paymentMethod,
                      note: note,
                      imageUrl: uploaded?.primaryUrl,
                    );
                    return true;
                  },
                );

                if (!context.mounted) return;
                if (saved == true) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        club.isAdmin
                            ? 'Paid entry saved.'
                            : 'Payment submitted for admin review.',
                      ),
                    ),
                  );
                  return;
                }

                final errorMessage =
                    club.actionError ??
                    imageStorage.serverMessage ??
                    imageStorage.errorKey?.tr() ??
                    'club_error_payment_save'.tr();
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(errorMessage)));
              },
        ),
      ),
    );
  }
}
