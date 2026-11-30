import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Uses a native iOS sliver refresh control with an Android refresh indicator.
class AppAdaptiveRefresh extends StatelessWidget {
  const AppAdaptiveRefresh({
    super.key,
    required this.onRefresh,
    required this.scrollView,
  });

  final Future<void> Function() onRefresh;
  final CustomScrollView scrollView;

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return CupertinoScrollbar(
        child: CustomScrollView(
          key: scrollView.key,
          controller: scrollView.controller,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            CupertinoSliverRefreshControl(onRefresh: onRefresh),
            ...scrollView.slivers,
          ],
        ),
      );
    }
    return RefreshIndicator(onRefresh: onRefresh, child: scrollView);
  }
}
