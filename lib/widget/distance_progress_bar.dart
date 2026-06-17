import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../generated/assets.dart';
import 'hs_triangle.dart';

/// 首页距离装货地距离进度条
class DistanceProgressBar extends StatefulWidget {
  const DistanceProgressBar({
    super.key,
    this.backgroundColor,
    this.circleIcon,
    required this.width,
    this.section = 0,
    this.minValue = 0,
    this.maxValue = 30,
    this.initValue = 5,
    this.onDistance,
    this.showValue = true,
    this.enabled = true,
    this.debounceMilliseconds = 300,
  });

  final Color? backgroundColor;
  final String? circleIcon;
  final double width;
  final int section;
  final num minValue;
  final num maxValue;
  final num initValue;
  final ValueChanged<num>? onDistance;
  final bool showValue;
  final bool enabled;
  final int debounceMilliseconds;

  @override
  State<DistanceProgressBar> createState() =>
      _DistanceProgressBarState();
}

class _DistanceProgressBarState extends State<DistanceProgressBar>
    with TickerProviderStateMixin {
  late double _progress;
  int? _lastReportedDistance;
  Timer? _debounceTimer;
  bool _isDragging = false;
  late AnimationController _animationController;

  double get _handleAnchorSize => 60.w;

  double get _handleSize => 72.w;

  double get _handleHitPadding => 24.w;

  double get _tooltipWidth => 126.w;

  num get _distanceRange => max(widget.maxValue - widget.minValue, 0);

  bool get _isValidRange => widget.maxValue > widget.minValue && widget.enabled;

  int get _currentDistanceValue {
    if (_distanceRange <= 0) {
      return widget.minValue.round();
    }
    return (_progress * _distanceRange + widget.minValue).round();
  }

  @override
  void initState() {
    super.initState();
    _progress = _progressFromValue(widget.initValue);
    _lastReportedDistance = _currentDistanceValue;

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void didUpdateWidget(covariant DistanceProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.maxValue != oldWidget.maxValue ||
        widget.minValue != oldWidget.minValue ||
        widget.initValue != oldWidget.initValue) {
      final double newProgress = _progressFromValue(widget.initValue);
      _updateProgressSmoothly(newProgress);
      _lastReportedDistance = _currentDistanceValue;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  double _progressFromValue(num value) {
    if (_distanceRange <= 0) {
      return 0;
    }
    return ((value - widget.minValue) / _distanceRange).clamp(0.0, 1.0);
  }

  void _updateProgressSmoothly(double targetProgress) {
    setState(() {
      _progress = targetProgress;
    });
    _animationController.forward(from: 0);
  }

  void _updateProgressByOffset(double rawOffset, double trackWidth) {
    if (trackWidth <= 0 || !_isValidRange) {
      return;
    }
    final double nextProgress = (rawOffset / trackWidth).clamp(0.0, 1.0);
    if ((nextProgress - _progress).abs() < 0.0001) {
      return;
    }
    setState(() {
      _progress = nextProgress;
    });
    _notifyDistanceChanged();
  }

  void _notifyDistanceChanged() {
    final int currentDistance = _currentDistanceValue;
    if (_lastReportedDistance == currentDistance || widget.onDistance == null) {
      return;
    }

    _debounceTimer?.cancel();

    if (_isDragging) {
      _lastReportedDistance = currentDistance;
      widget.onDistance!(currentDistance);
    } else {
      _debounceTimer = Timer(
        Duration(milliseconds: widget.debounceMilliseconds),
        () {
          _lastReportedDistance = currentDistance;
          widget.onDistance!(currentDistance);
        },
      );
    }
  }

  void _onTapDown(TapDownDetails details, double trackWidth) {
    if (!_isValidRange) return;
    _updateProgressByOffset(
      details.localPosition.dx - _handleAnchorSize / 2,
      trackWidth,
    );
  }

  void _onHorizontalDragStart(DragStartDetails details) {
    if (!_isValidRange) return;
    setState(() {
      _isDragging = true;
    });
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details, double trackWidth) {
    if (!_isValidRange) return;
    _updateProgressByOffset(
      _progress * trackWidth + details.delta.dx,
      trackWidth,
    );
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    if (!_isValidRange) return;
    setState(() {
      _isDragging = false;
    });
    _notifyDistanceChanged();
  }

  @override
  Widget build(BuildContext context) {
    final Color activeColor = widget.backgroundColor ?? Color(0xff0486FE);
    final Color disabledColor = const Color(0xFFBDC4D0);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double resolvedWidth =
            constraints.maxWidth.isFinite && constraints.maxWidth > 0
            ? constraints.maxWidth
            : widget.width;

        return Container(
          clipBehavior: Clip.none,
          width: resolvedWidth,
          child: Column(
            children: <Widget>[
              if (widget.showValue) ...<Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      '${widget.minValue}km',
                      style:
                          TextStyle(
                            fontSize: 28.sp,
                            color: Color(0xff41485D),
                          ).copyWith(
                            color: _isValidRange
                                ? Color(0xff41485D)
                                : disabledColor,
                          ),
                    ),
                    Text(
                      '${widget.maxValue}km',
                      style:
                          TextStyle(
                            fontSize: 28.sp,
                            color: Color(0xff41485D),
                          ).copyWith(
                            color: _isValidRange
                                ? Color(0xff41485D)
                                : disabledColor,
                          ),
                    ),
                  ],
                ),
                SizedBox(height: 11.h),
              ],
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double trackWidth = max(
                    constraints.maxWidth - _handleAnchorSize,
                    0,
                  );
                  final double handleCenterX =
                      _handleAnchorSize / 2 + trackWidth * _progress;
                  final double handleHitSize =
                      _handleSize + _handleHitPadding * 2;

                  return Stack(
                    alignment: Alignment.centerLeft,
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTapDown: _isValidRange
                            ? (TapDownDetails details) =>
                                  _onTapDown(details, trackWidth)
                            : null,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: _handleAnchorSize / 2,
                          ),
                          child: SizedBox(
                            height: 54.h,
                            child: Center(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12.h),
                                child: RepaintBoundary(
                                  child: SizedBox(
                                    width: double.infinity,
                                    height: 12.h,
                                    child: CustomPaint(
                                      painter: _SegmentedTrackPainter(
                                        progress: _progress,
                                        sectionCount: widget.section,
                                        baseColor: const Color(0xFFF1F3F7),
                                        activeColor: _isValidRange
                                            ? activeColor
                                            : disabledColor,
                                        spacing: 2.w,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: handleCenterX - handleHitSize / 2,
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onHorizontalDragStart: _isValidRange
                              ? _onHorizontalDragStart
                              : null,
                          onHorizontalDragUpdate: _isValidRange
                              ? (DragUpdateDetails details) =>
                                    _onHorizontalDragUpdate(details, trackWidth)
                              : null,
                          onHorizontalDragEnd: _isValidRange
                              ? _onHorizontalDragEnd
                              : null,
                          child: Padding(
                            padding: EdgeInsets.all(_handleHitPadding),
                            child: Image.asset(
                              widget.circleIcon ??
                                  Assets.imagesIcProgressHandle,
                              width: _handleSize,
                              height: _handleSize,
                              color: _isValidRange ? null : disabledColor,
                            ),
                          ),
                        ),
                      ),
                      if (widget.showValue)
                        Positioned(
                          top: -96.h,
                          left: handleCenterX - _tooltipWidth / 2,
                          child: AnimatedOpacity(
                            opacity: _isDragging || _isValidRange ? 1.0 : 0.6,
                            duration: const Duration(milliseconds: 200),
                            child: _DistanceTooltip(
                              value: _currentDistanceValue,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DistanceTooltip extends StatelessWidget {
  const _DistanceTooltip({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '当前选择距离: $value 千米',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 126.w,
            height: 64.h,
            decoration: BoxDecoration(
              color: Color(0xff000000).withValues(alpha: .8),
              borderRadius: BorderRadius.circular(8.w),
            ),
            alignment: Alignment.center,
            child: Text(
              '$value km',
              style: TextStyle(fontSize: 28.sp, color: Colors.white),
            ),
          ),
          HSTriangle(
            direction: HSTriangleDirection.bottom,
            width: 19.w,
            height: 24.h,
            color: Color(0xff000000).withValues(alpha: .8),
          ),
        ],
      ),
    );
  }
}

class _SegmentedTrackPainter extends CustomPainter {
  const _SegmentedTrackPainter({
    required this.progress,
    required this.sectionCount,
    required this.baseColor,
    required this.activeColor,
    required this.spacing,
  });

  final double progress;
  final int sectionCount;
  final Color baseColor;
  final Color activeColor;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    if (sectionCount <= 0 || size.width <= 0 || size.height <= 0) {
      return;
    }

    final Paint basePaint = Paint()..color = baseColor;
    final Paint activePaint = Paint()..color = activeColor;
    final double totalSpacing = spacing * (sectionCount - 1);
    final double sectionWidth = (size.width - totalSpacing) / sectionCount;
    final double activeWidth = size.width * progress.clamp(0.0, 1.0);

    for (int index = 0; index < sectionCount; index++) {
      final double left = index * (sectionWidth + spacing);
      final Rect sectionRect = Rect.fromLTWH(
        left,
        0,
        sectionWidth,
        size.height,
      );
      canvas.drawRect(sectionRect, basePaint);

      final double fillRatio = ((activeWidth - left) / sectionWidth).clamp(
        0.0,
        1.0,
      );
      if (fillRatio <= 0) {
        continue;
      }
      canvas.drawRect(
        Rect.fromLTWH(left, 0, sectionWidth * fillRatio, size.height),
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentedTrackPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.sectionCount != sectionCount ||
        oldDelegate.baseColor != baseColor ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.spacing != spacing;
  }
}
