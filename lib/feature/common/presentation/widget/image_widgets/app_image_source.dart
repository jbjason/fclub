import 'dart:typed_data';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Descriptor for network or in-memory images displayed by [AppImage] and [AppImageViewer].
class AppImageSource {
  const AppImageSource.network(
    String this.url, {
    this.title,
  }) : loadBytes = null;

  const AppImageSource.memory(
    Future<Uint8List> Function() this.loadBytes, {
    this.title,
  }) : url = null;

  final String? url;
  final Future<Uint8List> Function()? loadBytes;
  final String? title;
}

/// Shared image renderer with unified loading and error fallbacks.
class AppImageContent extends StatefulWidget {
  const AppImageContent({
    super.key,
    required this.source,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.semanticLabel,
    this.onDarkSurface = false,
  });

  final AppImageSource source;
  final BoxFit fit;
  final double? width, height;
  final String? semanticLabel;
  final bool onDarkSurface;

  @override
  State<AppImageContent> createState() => _AppImageContentState();
}

class _AppImageContentState extends State<AppImageContent> {
  Future<Uint8List>? _bytesFuture;

  @override
  void initState() {
    super.initState();
    _initBytes();
  }

  @override
  void didUpdateWidget(AppImageContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source.loadBytes != widget.source.loadBytes) {
      _initBytes();
    }
  }

  void _initBytes() {
    _bytesFuture = widget.source.loadBytes?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.source.url case final url?) {
      return Image.network(
        url,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        semanticLabel: widget.semanticLabel ?? widget.source.title,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : _loadingIndicator(),
        errorBuilder: (context, _, _) => _errorPlaceholder(context),
      );
    }

    return FutureBuilder<Uint8List>(
      future: _bytesFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) return _errorPlaceholder(context);
        if (!snapshot.hasData) return _loadingIndicator();
        return Image.memory(
          snapshot.data!,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          semanticLabel: widget.semanticLabel ?? widget.source.title,
          errorBuilder: (context, _, _) => _errorPlaceholder(context),
        );
      },
    );
  }

  Widget _loadingIndicator() => Center(
    child: CupertinoActivityIndicator(
      color: widget.onDarkSurface ? CupertinoColors.white : null,
    ),
  );

  Widget _errorPlaceholder(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final ink = widget.onDarkSurface
        ? Colors.white.withValues(alpha: .78)
        : colors.onSurfaceVariant;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxHeight < 56 || constraints.maxWidth < 56) {
          return Center(child: Icon(CupertinoIcons.photo, size: 18, color: ink));
        }
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: (constraints.maxWidth - 12).clamp(44.0, 220.0),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(CupertinoIcons.photo, size: 22, color: ink),
                    const SizedBox(height: 4),
                    Text(
                      'attachments.error_preview'.tr(),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: ink),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
