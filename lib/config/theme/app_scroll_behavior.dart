import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Native scroll feel on each store platform, with a visible scroll thumb.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  bool get _isApple =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => _isApple
      ? const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
      : super.getScrollPhysics(context);

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (_isApple) {
      return CupertinoScrollbar(controller: details.controller, child: child);
    }
    return super.buildScrollbar(context, child, details);
  }
}
