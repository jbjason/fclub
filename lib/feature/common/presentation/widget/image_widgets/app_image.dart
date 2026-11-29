import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'app_image_source.dart';
import 'app_image_viewer.dart';

/// Common clickable image widget that opens a zoomable full-screen viewer on tap.
class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    required this.source,
    this.gallery,
    this.initialIndex = 0,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.backgroundColor,
    this.semanticLabel,
    this.enabled = true,
    this.onTap,
  });

  AppImage.network(
    String url, {
    super.key,
    String? title,
    this.gallery,
    this.initialIndex = 0,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.backgroundColor,
    this.semanticLabel,
    this.enabled = true,
    this.onTap,
  }) : source = AppImageSource.network(url, title: title);

  AppImage.memory(
    Future<Uint8List> Function() loadBytes, {
    super.key,
    String? title,
    this.gallery,
    this.initialIndex = 0,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.backgroundColor,
    this.semanticLabel,
    this.enabled = true,
    this.onTap,
  }) : source = AppImageSource.memory(loadBytes, title: title);

  final AppImageSource source;
  final List<AppImageSource>? gallery;
  final int initialIndex;
  final double? width, height;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final Color? backgroundColor;
  final String? semanticLabel;
  final bool enabled;
  final VoidCallback? onTap;

  void _handleTap(BuildContext context) {
    if (onTap != null) {
      onTap!();
      return;
    }
    showAppImageViewer(
      context,
      images: gallery ?? [source],
      initialIndex: gallery == null ? 0 : initialIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final frame = Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.scaffoldBackgroundColor,
        borderRadius: borderRadius,
      ),
      child: AppImageContent(
        source: source,
        fit: fit,
        width: width,
        height: height,
        semanticLabel: semanticLabel,
      ),
    );

    if (!enabled) return frame;
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
      onPressed: () => _handleTap(context),
      child: frame,
    );
  }
}
