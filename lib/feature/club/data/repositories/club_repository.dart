import 'package:fclub/feature/club/data/model/club_member.dart';
import 'package:fclub/feature/club/data/model/club_payment.dart';
import 'package:fclub/feature/club/data/model/club_payment_filter.dart';
import 'package:fclub/feature/club/data/model/club_project.dart';

abstract interface class ClubRepository {
  Future<ClubProject?> findProject({required String groupId});

  Future<String?> getGroupAdminId({required String groupId});

  Future<ClubProject> createProject({
    required String groupId,
    required String name,
    required String adminId,
    required double monthlyTargetPerMember,
  });

  Stream<List<ClubPayment>> watchPayments({
    required String groupId,
    required String projectId,
    ClubPaymentFilter filter = const ClubPaymentFilter(),
  });

  Stream<List<ClubMember>> watchMembers({
    required String groupId,
    required String projectId,
  });

  Stream<String?> watchAdminId({
    required String groupId,
    required String projectId,
  });

  Future<List<ClubMemberCandidate>> getAvailableMembers({
    required String groupId,
    required String projectId,
  });

  Future<void> createPayment({
    required String groupId,
    required String projectId,
    required String userId,
    required double amount,
    required String month,
    required PaymentStatus status,
    required PaymentMethod paymentMethod,
    required String submittedBy,
    String? note,
    String? imageUrl,
  });

  Future<void> updatePaymentStatus({
    required String groupId,
    required String projectId,
    required String paymentId,
    required PaymentStatus status,
    required String reviewedBy,
  });

  Future<void> addMember({
    required String groupId,
    required String projectId,
    required ClubMemberCandidate member,
  });

  Future<void> removeMember({
    required String groupId,
    required String projectId,
    required String memberId,
  });

  Future<void> transferAdmin({
    required String groupId,
    required String projectId,
    required String currentAdminId,
    required String newAdminId,
  });
}
