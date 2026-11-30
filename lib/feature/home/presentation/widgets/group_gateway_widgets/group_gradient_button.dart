import 'package:fclub/core/widgets/app_activity_indicator.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GroupGradientButton extends StatelessWidget {
  const GroupGradientButton({
    super.key,
    required this.label,
    required this.icon,
    required this.colors,
    required this.onTap,
    this.isLoading = false,
  });

  final String label;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: colors.first.withValues(alpha: 0.24),
              blurRadius: 18,
              spreadRadius: -5,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16.r),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: InkWell(
              key: ValueKey<String>('group-action-$label'),
              onTap: isLoading ? null : onTap,
              borderRadius: BorderRadius.circular(16.r),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isLoading)
                      SizedBox(
                        width: 19.r,
                        height: 19.r,
                        child: const AppActivityIndicator(
                          color: Colors.white,
                          strokeWidth: 2.2,
                        ),
                      )
                    else
                      Icon(icon, color: Colors.white, size: 19.r),
                    SizedBox(width: 9.w),
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: MyString.poppinsBold,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.sp,
                          color: Colors.white,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                    SizedBox(width: 9.w),
                    if (!isLoading)
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white.withValues(alpha: 0.85),
                        size: 17.r,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
