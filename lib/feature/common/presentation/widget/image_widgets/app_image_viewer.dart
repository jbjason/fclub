import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/cupertino.dart';
import 'app_image_source.dart';

/// Opens [AppImageViewer] in a full-screen iOS modal route.
Future<void> showAppImageViewer(
  BuildContext context, {
  required List<AppImageSource> images,
  int initialIndex = 0,
}) {
  if (images.isEmpty) return Future<void>.value();
  final safeIndex = initialIndex.clamp(0, images.length - 1);
  return Navigator.of(context, rootNavigator: true).push<void>(
    CupertinoPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => AppImageViewer(
        images: images,
        initialIndex: safeIndex,
      ),
    ),
  );
}

/// Full-screen swipeable image viewer with close button, pinch/double-tap zoom, and zoom controls.
class AppImageViewer extends StatefulWidget {
  const AppImageViewer({
    super.key,
    required this.images,
    this.initialIndex = 0,
  });

  final List<AppImageSource> images;
  final int initialIndex;

  @override
  State<AppImageViewer> createState() => _AppImageViewerState();
}

class _AppImageViewerState extends State<AppImageViewer>
    with SingleTickerProviderStateMixin {
  static const double _minScale = 1.0;
  static const double _maxScale = 4.5;
  static const double _doubleTapScale = 2.5;
  static const double _stepScale = 0.5;

  late final PageController _pageController;
  late final TransformationController _transformController;
  late final AnimationController _zoomAnimController;

  Animation<Matrix4>? _matrixAnimation;
  Offset? _doubleTapPosition;
  late int _index;
  double _currentScale = _minScale;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.images.length - 1);
    _pageController = PageController(initialPage: _index);
    _transformController = TransformationController()..addListener(_syncScale);
    _zoomAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(() {
      if (_matrixAnimation != null) {
        _transformController.value = _matrixAnimation!.value;
      }
    });
  }

  @override
  void dispose() {
    _zoomAnimController.dispose();
    _transformController
      ..removeListener(_syncScale)
      ..dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _syncScale() {
    final next = _transformController.value.getMaxScaleOnAxis();
    if ((next - _currentScale).abs() > 0.01 && mounted) {
      setState(() => _currentScale = next);
    }
  }

  void _animateToMatrix(Matrix4 target) {
    _matrixAnimation = Matrix4Tween(
      begin: _transformController.value,
      end: target,
    ).animate(CurvedAnimation(
      parent: _zoomAnimController,
      curve: Curves.easeOutCubic,
    ));
    _zoomAnimController.forward(from: 0);
  }

  void _resetZoom({bool animated = true}) {
    final identity = Matrix4.identity();
    if (!animated) {
      _zoomAnimController.stop();
      _transformController.value = identity;
      if (_currentScale != _minScale && mounted) {
        setState(() => _currentScale = _minScale);
      }
      return;
    }
    _animateToMatrix(identity);
  }

  void _handleDoubleTap() {
    if (_currentScale > _minScale + 0.05) {
      _resetZoom();
      return;
    }
    final tap = _doubleTapPosition;
    final size = MediaQuery.sizeOf(context);
    final focal = tap ?? Offset(size.width / 2, size.height / 2);
    final target = Matrix4.identity()
      ..translateByDouble(
        focal.dx * (1 - _doubleTapScale),
        focal.dy * (1 - _doubleTapScale),
        0,
        1,
      )
      ..scaleByDouble(_doubleTapScale, _doubleTapScale, 1, 1);
    _animateToMatrix(target);
  }

  void _stepZoom(double delta) {
    final nextScale = (_currentScale + delta).clamp(_minScale, _maxScale);
    if ((nextScale - _currentScale).abs() < 0.01) return;
    if (nextScale <= _minScale + 0.02) {
      _resetZoom();
      return;
    }
    final size = MediaQuery.sizeOf(context);
    final center = Offset(size.width / 2, size.height / 2);
    final ratio = nextScale / _currentScale;
    final scaled = Matrix4.copy(_transformController.value)
      ..translateByDouble(center.dx * (1 - ratio), center.dy * (1 - ratio), 0, 1)
      ..scaleByDouble(ratio, ratio, 1, 1);
    _animateToMatrix(scaled);
  }

  @override
  Widget build(BuildContext context) {
    final isZoomed = _currentScale > _minScale + 0.05;
    final activeTitle = widget.images[_index].title?.trim();

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            physics: isZoomed
                ? const NeverScrollableScrollPhysics()
                : const BouncingScrollPhysics(),
            itemCount: widget.images.length,
            onPageChanged: (value) {
              _resetZoom(animated: false);
              setState(() => _index = value);
            },
            itemBuilder: (pageContext, index) => GestureDetector(
              onDoubleTapDown: (details) =>
                  _doubleTapPosition = details.localPosition,
              onDoubleTap: _handleDoubleTap,
              child: InteractiveViewer(
                transformationController: index == _index
                    ? _transformController
                    : null,
                minScale: _minScale,
                maxScale: _maxScale,
                panEnabled: index == _index && isZoomed,
                child: SizedBox.expand(
                  child: Center(
                    child: AppImageContent(
                      source: widget.images[index],
                      fit: BoxFit.contain,
                      onDarkSurface: true,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                  child: Row(
                    children: [
                      if (widget.images.length > 1)
                        _ViewerPill(
                          child: Text(
                            '${_index + 1} / ${widget.images.length}',
                            style: const TextStyle(
                              fontFamily: MyString.poppinsMedium,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: CupertinoColors.white,
                            ),
                          ),
                        )
                      else if (activeTitle != null && activeTitle.isNotEmpty)
                        Flexible(
                          child: _ViewerPill(
                            child: Text(
                              activeTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: MyString.poppinsMedium,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: CupertinoColors.white,
                              ),
                            ),
                          ),
                        ),
                      const Spacer(),
                      CupertinoButton(
                        key: const ValueKey('app-image-viewer-close'),
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(40, 40),
                        onPressed: () => Navigator.of(context).pop(),
                        child: Semantics(
                          button: true,
                          label: 'close'.tr(),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: CupertinoColors.black.withValues(
                                alpha: 0.6,
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: CupertinoColors.white.withValues(
                                  alpha: 0.24,
                                ),
                              ),
                            ),
                            child: const Icon(
                              CupertinoIcons.xmark,
                              size: 18,
                              color: CupertinoColors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _ViewerPill(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CupertinoButton(
                          key: const ValueKey('app-image-zoom-out'),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: const Size(36, 36),
                          onPressed: isZoomed
                              ? () => _stepZoom(-_stepScale)
                              : null,
                          child: Icon(
                            CupertinoIcons.zoom_out,
                            size: 18,
                            semanticLabel: 'attachments.zoom_out'.tr(),
                            color: isZoomed
                                ? CupertinoColors.white
                                : CupertinoColors.white.withValues(alpha: 0.35),
                          ),
                        ),
                        CupertinoButton(
                          key: const ValueKey('app-image-zoom-reset'),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(44, 36),
                          onPressed: isZoomed ? _resetZoom : null,
                          child: Semantics(
                            button: isZoomed,
                            label: 'attachments.reset_zoom'.tr(),
                            child: Text(
                              '${_currentScale.toStringAsFixed(1)}×',
                              style: const TextStyle(
                                fontFamily: MyString.poppinsMedium,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: CupertinoColors.white,
                              ),
                            ),
                          ),
                        ),
                        CupertinoButton(
                          key: const ValueKey('app-image-zoom-in'),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: const Size(36, 36),
                          onPressed: _currentScale < _maxScale - 0.05
                              ? () => _stepZoom(_stepScale)
                              : null,
                          child: Icon(
                            CupertinoIcons.zoom_in,
                            size: 18,
                            semanticLabel: 'attachments.zoom_in'.tr(),
                            color: _currentScale < _maxScale - 0.05
                                ? CupertinoColors.white
                                : CupertinoColors.white.withValues(alpha: 0.35),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewerPill extends StatelessWidget {
  const _ViewerPill({
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: CupertinoColors.black.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: CupertinoColors.white.withValues(alpha: 0.2)),
    ),
    child: child,
  );
}
