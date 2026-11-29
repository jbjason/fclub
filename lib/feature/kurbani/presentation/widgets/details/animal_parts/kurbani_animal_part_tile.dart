import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_animal_part.dart';
import 'package:fclub/feature/kurbani/data/models/kurbani_participant.dart';
import 'package:fclub/feature/kurbani/presentation/extensions/kurbani_part_display_extension.dart';
import 'package:fclub/feature/kurbani/presentation/widgets/shared/kurbani_card_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class KurbaniAnimalPartTile extends StatelessWidget {
  const KurbaniAnimalPartTile({
    super.key,
    required this.part,
    required this.participants,
    required this.totalWeight,
    this.onDelete,
  });

  final KurbaniAnimalPart part;
  final List<KurbaniParticipant> participants;
  final double totalWeight;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final assignedName = _assignedName();
    final percent = totalWeight <= 0 ? 0 : part.weightKg / totalWeight * 100;
    return KurbaniCardShell(
      accent: MyColor.warning,
      borderRadius: BorderRadius.circular(18.r),
      padding: EdgeInsets.all(11.w),
      child: Row(
        children: [
          Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [MyColor.warning, MyColor.tertiary],
              ),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.set_meal_rounded, color: Colors.white, size: 19.r),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  part.name.localizedKurbaniPartName,
                  style: TextStyle(
                    fontFamily: MyString.poppinsBold,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  assignedName == null
                      ? 'kurbani_unassigned'.tr()
                      : 'kurbani_assigned_to'.tr(
                          namedArgs: {'name': assignedName},
                        ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontFamily: MyString.rubikRegular,
                    fontSize: 9.sp,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'kurbani_weight_value'.tr(
                  namedArgs: {'weight': part.weightKg.toStringAsFixed(1)},
                ),
                style: TextStyle(
                  color: MyColor.warning,
                  fontFamily: MyString.poppinsBold,
                  fontSize: 12.sp,
                ),
              ),
              Text(
                'kurbani_weight_percent'.tr(
                  namedArgs: {'percent': percent.toStringAsFixed(0)},
                ),
                style: TextStyle(
                  color: colors.outline,
                  fontFamily: MyString.rubikRegular,
                  fontSize: 8.sp,
                ),
              ),
            ],
          ),
          if (onDelete != null)
            IconButton(
              tooltip: 'delete'.tr(),
              onPressed: onDelete,
              icon: Icon(
                Icons.delete_outline_rounded,
                color: MyColor.error,
                size: 18.r,
              ),
            ),
        ],
      ),
    );
  }

  String? _assignedName() {
    final id = part.assignedToUid;
    if (id == null) return null;
    for (final participant in participants) {
      if (participant.id == id) return participant.username;
    }
    return null;
  }
}
