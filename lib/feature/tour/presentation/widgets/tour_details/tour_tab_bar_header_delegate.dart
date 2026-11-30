import 'package:flutter/material.dart';

class TourTabBarHeaderDelegate extends SliverPersistentHeaderDelegate {
  TourTabBarHeaderDelegate(this.child, {required this.height});

  final Widget child;
  final double height;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: Theme.of(context).cardColor, child: child);
  }

  @override
  bool shouldRebuild(covariant TourTabBarHeaderDelegate oldDelegate) =>
      oldDelegate.child != child || oldDelegate.height != height;
}
