import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppActivityIndicator extends StatelessWidget {
  const AppActivityIndicator({super.key, this.color, this.strokeWidth = 4});

  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return CupertinoActivityIndicator(color: color);
    }
    return CircularProgressIndicator(color: color, strokeWidth: strokeWidth);
  }
}
