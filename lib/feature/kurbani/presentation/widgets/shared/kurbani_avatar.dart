import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/material.dart';

class KurbaniAvatar extends StatelessWidget {
  const KurbaniAvatar({
    super.key,
    required this.id,
    required this.name,
    required this.photoUrl,
    this.size = 46,
  });

  final String id;
  final String name;
  final String photoUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    const gradients = AppThemeColors.avatarGradients;
    final gradient = gradients[id.hashCode.abs() % gradients.length];
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: gradient),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: photoUrl.isEmpty
          ? Center(
              child: Text(
                _initials(name),
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: MyString.poppinsBold,
                  fontSize: size * .28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          : Image.network(
              photoUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Center(
                child: Text(
                  _initials(name),
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: MyString.poppinsBold,
                    fontSize: size * .28,
                  ),
                ),
              ),
            ),
    );
  }

  String _initials(String value) {
    final words = value.trim().split(RegExp(r'\s+'));
    if (words.isEmpty || words.first.isEmpty) return '?';
    if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
    return '${words.first[0]}${words.last[0]}'.toUpperCase();
  }
}
