import 'package:flutter/material.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/space.dart';
import 'dart:async';

class CustomRangeSlider extends StatefulWidget {
  final RangeValues values;
  final ValueChanged<RangeValues> onChanged;
  final ValueChanged<RangeValues>? onChangeStart;
  final ValueChanged<RangeValues>? onChangeEnd;
  final double min;
  final double max;
  final int? divisions;

  const CustomRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    required this.min,
    required this.max,
    this.divisions,
  });

  @override
  State<CustomRangeSlider> createState() => CustomRangeSliderState();
}

class CustomRangeSliderState extends State<CustomRangeSlider> {
  RangeValues currentValues = const RangeValues(0, 0);
 
  bool isDragging = false;
  bool isStartThumbActive = false;
  bool isEndThumbActive = false;
  bool showStartThumbLabel = false;
  bool showEndThumbLabel = false;
  Timer? startThumbTimer;
  Timer? endThumbTimer;
  bool isTap = false;
  bool isHoldOrDrag = false;
  // this gap is used to prevent the thumbs from overlapping
  static const int minGap = 1;
  static const double minThumbPixelGap = 12.0;

  final GlobalKey _sliderKey = GlobalKey();
  double _sliderWidth = 0;

  bool? lastTappedThumbIsStart;

  @override
  void initState() {
    super.initState();
    currentValues = widget.values;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateSliderWidth();
    });
  }

  void _updateSliderWidth() {
    final context = _sliderKey.currentContext;
    if (context != null) {
      final box = context.findRenderObject() as RenderBox?;
      if (box != null) {
        setState(() {
          _sliderWidth = box.size.width;
        });
      }
    }
  }

  @override
  void dispose() {
    startThumbTimer?.cancel();
    endThumbTimer?.cancel();
    super.dispose();
  }

  // Helper method to set thumb timer
  Timer? _setThumbTimer({
    required bool isStart, 
    required bool isTap, 
    required Timer? timer,
    required VoidCallback onTimeout
  }) {
    timer?.cancel();
    return Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      onTimeout();
    });
  }

  // Helper method to enforce minimum gap between thumbs
  double _calculateMinValueGap(double start, double end, double min, double max) {
    final double range = max - min;
    double minValueGap = 1;
    
    if (_sliderWidth > 0) {
      double valuePerPixel = range / _sliderWidth;
      minValueGap = minThumbPixelGap * valuePerPixel;
    }
    
    return minValueGap < 1 ? 1 : minValueGap;
  }

  // Helper method to enforce minimum gap constraint
  RangeValues _enforceMinimumGap(RangeValues values, double minValueGap, double min, double max) {
    double start = values.start;
    double end = values.end;
    
    if ((end - start) < minValueGap) {
      if (currentValues.start != start) {
        start = end - minValueGap;
        if (start < min) start = min;
      } else {
        end = start + minValueGap;
        if (end > max) end = max;
      }
    }
    
    return RangeValues(start, end);
  }

  void _showLabel({required bool isStart, required bool isTap}) {
    setState(() {
      lastTappedThumbIsStart = isTap ? isStart : null;
      if (isStart) {
        showStartThumbLabel = true;
        showEndThumbLabel = isTap ? false : true;
        startThumbTimer = _setThumbTimer(
          isStart: true,
          isTap: isTap,
          timer: startThumbTimer,
          onTimeout: () {
            setState(() {
              showStartThumbLabel = false;
              if (isTap) lastTappedThumbIsStart = null;
            });
          }
        );
        if (!isTap) {
          endThumbTimer = _setThumbTimer(
            isStart: false,
            isTap: isTap,
            timer: endThumbTimer,
            onTimeout: () {
              setState(() {
                showEndThumbLabel = false;
              });
            }
          );
        }
      } else {
        showEndThumbLabel = true;
        showStartThumbLabel = isTap ? false : true;
        endThumbTimer = _setThumbTimer(
          isStart: false,
          isTap: isTap,
          timer: endThumbTimer,
          onTimeout: () {
            setState(() {
              showEndThumbLabel = false;
              if (isTap) lastTappedThumbIsStart = null;
            });
          }
        );
        if (!isTap) {
          startThumbTimer = _setThumbTimer(
            isStart: true,
            isTap: isTap,
            timer: startThumbTimer,
            onTimeout: () {
              setState(() {
                showStartThumbLabel = false;
              });
            }
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        activeTrackColor: AppColors.blue,
        inactiveTrackColor: AppColors.white,
        thumbColor: AppColors.blue,
        overlayColor: AppColors.blue.withOpacity(0.2),
        valueIndicatorColor: AppColors.white,
        valueIndicatorTextStyle: TextStyle(color: AppColors.blue),
        activeTickMarkColor: AppColors.blue,
        inactiveTickMarkColor: AppColors.white,
        overlayShape: RoundSliderOverlayShape(overlayRadius: 18),        trackHeight: 2.0,
        rangeThumbShape: CustomRangeThumbShape(
          min: widget.min,
          max: widget.max,
          isAtStartLimit: currentValues.start == widget.min,
          isAtEndLimit: currentValues.end == widget.max,
          isStartThumbActive: isStartThumbActive,
          isEndThumbActive: isEndThumbActive,
          showStartThumbLabel: showStartThumbLabel,
          showEndThumbLabel: showEndThumbLabel,
          startValue: currentValues.start.round(),
          endValue: currentValues.end.round(),
          lastTappedThumbIsStart: lastTappedThumbIsStart,
        ),
        showValueIndicator: ShowValueIndicator.never,
        allowedInteraction: SliderInteraction.tapAndSlide
      ),
      child: GestureDetector(
        key: _sliderKey,
        onTapDown: (TapDownDetails details) {
          RenderBox box = context.findRenderObject() as RenderBox;
          double tapPosition = box.globalToLocal(details.globalPosition).dx;
          double newValue = widget.min + (tapPosition / box.size.width) * (widget.max - widget.min);
          setState(() {
            double start = currentValues.start;
            double end = currentValues.end;
            if ((newValue - start).abs() < (newValue - end).abs()) {
              isStartThumbActive = true;
              isEndThumbActive = false;
              _showLabel(isStart: true, isTap: true);
            } else {
              isStartThumbActive = false;
              isEndThumbActive = true;
              _showLabel(isStart: false, isTap: true);
            }
            isTap = true;
            isHoldOrDrag = false;
          });
        },
        child: RangeSlider(
          values: currentValues,
          min: widget.min,
          max: widget.max,
          divisions: widget.divisions,
          labels: RangeLabels(
            currentValues.start.round().toString(),
            currentValues.end.round().toString(),
          ),
          onChanged: (RangeValues values) {
            final double minValueGap = _calculateMinValueGap(values.start, values.end, widget.min, widget.max);
            final RangeValues adjustedValues = _enforceMinimumGap(values, minValueGap, widget.min, widget.max);
            
            setState(() {
              currentValues = adjustedValues;
              isDragging = true;
              isStartThumbActive = true;
              isEndThumbActive = true;
              _showLabel(isStart: true, isTap: false);
              _showLabel(isStart: false, isTap: false);
              isTap = false;
              isHoldOrDrag = true;
            });
            widget.onChanged(currentValues);
          },
          onChangeStart: (RangeValues values) {
            setState(() {
              isDragging = true;
              isStartThumbActive = true;
              isEndThumbActive = true;
              _showLabel(isStart: true, isTap: false);
              _showLabel(isStart: false, isTap: false);
              isTap = false;
              isHoldOrDrag = true;
            });
            widget.onChangeStart?.call(currentValues);
          },
          onChangeEnd: (RangeValues values) {
            setState(() {
              isDragging = false;
              isStartThumbActive = false;
              isEndThumbActive = false;
              isTap = false;
              isHoldOrDrag = false;
            });
            widget.onChangeEnd?.call(currentValues);
          },
        ),
      ),
    );
  }
}

class CustomRangeThumbShape extends RangeSliderThumbShape {
  final double enabledThumbRadius;
  final double elevation;
  final double min;
  final double max;
  final bool isAtStartLimit;
  final bool isAtEndLimit;
  final bool isStartThumbActive;
  final bool isEndThumbActive;
  final bool showStartThumbLabel;
  final bool showEndThumbLabel;
  final int startValue;
  final int endValue;
  final bool? lastTappedThumbIsStart;

  const CustomRangeThumbShape({
    this.enabledThumbRadius = 8.0,
    this.elevation = 1.0,
    required this.min,
    required this.max,
    required this.isAtStartLimit,
    required this.isAtEndLimit,
    required this.isStartThumbActive,
    required this.isEndThumbActive,
    required this.showStartThumbLabel,
    required this.showEndThumbLabel,
    required this.startValue,
    required this.endValue,
    this.lastTappedThumbIsStart,
  });

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(enabledThumbRadius);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    bool isDiscrete = false,
    bool isEnabled = false,
    bool? isOnTop,
    required SliderThemeData sliderTheme,
    TextDirection? textDirection,
    Thumb? thumb,
    bool? isPressed,
  }) {
    final Canvas canvas = context.canvas;
    final paint = Paint()
      ..color = sliderTheme.thumbColor ?? Colors.blue
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final bool isStartThumb = thumb == Thumb.start;
    final bool isEndThumb = thumb == Thumb.end;
    bool isActive = (isStartThumb && isStartThumbActive) || (isEndThumb && isEndThumbActive);
    bool showLabel = (isStartThumb && showStartThumbLabel) || (isEndThumb && showEndThumbLabel);
    int value = isStartThumb ? startValue : endValue;
    bool atLimit = (isStartThumb && isAtStartLimit) || (isEndThumb && isAtEndLimit);

    if (lastTappedThumbIsStart != null) {
      if ((isStartThumb && lastTappedThumbIsStart == true) || (isEndThumb && lastTappedThumbIsStart == false)) {
        showLabel = true;
      } else {
        showLabel = false;
      }
    }

    final Offset adjustedCenter = center;

    // Show circle when active (dragging/holding) or at limit
    if (atLimit || isActive) {
      canvas.drawCircle(adjustedCenter, enabledThumbRadius, paint);
      if (showLabel) {
        _drawLabel(canvas, adjustedCenter, value, sliderTheme);
      }
    } else {
      final Path path = Path();
      final double arrowSize = enabledThumbRadius * 0.8;
      final double curveRadius = arrowSize * 0.2;
      bool isRightArrow =
          (thumb == Thumb.start && textDirection == TextDirection.ltr) ||
              (thumb == Thumb.end && textDirection == TextDirection.rtl);
      if (isRightArrow) {
        _drawRightArrow(path, adjustedCenter, arrowSize, curveRadius);
      } else {
        _drawLeftArrow(path, adjustedCenter, arrowSize, curveRadius);
      }
      canvas.drawPath(path, paint);
      if (showLabel) {
        _drawLabel(canvas, adjustedCenter, value, sliderTheme);
      }
    }
  }

  void _drawLabel(Canvas canvas, Offset center, int value, SliderThemeData sliderTheme) {
    final textSpan = TextSpan(
      text: value.toString(),
      style: TextStyle(
        color: sliderTheme.valueIndicatorTextStyle?.color ?? Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.bold,
      ),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    final offset = Offset(center.dx - textPainter.width / 2, center.dy - enabledThumbRadius - 24);
    canvas.drawRect(
      Rect.fromLTWH(offset.dx - 6, offset.dy - 2, textPainter.width + 12, textPainter.height + 4),
      Paint()..color = Colors.white.withOpacity(0.9),
    );
    textPainter.paint(canvas, offset);
  }

  void _drawRightArrow(Path path, Offset center, double arrowSize, double curveRadius) {
    path.moveTo(center.dx - arrowSize, center.dy);
    path.lineTo(center.dx + arrowSize - curveRadius, center.dy - arrowSize);
    path.quadraticBezierTo(center.dx + arrowSize, center.dy - arrowSize,
        center.dx + arrowSize, center.dy - arrowSize + curveRadius);
    path.lineTo(center.dx + arrowSize, center.dy + arrowSize - curveRadius);
    path.quadraticBezierTo(center.dx + arrowSize, center.dy + arrowSize,
        center.dx + arrowSize - curveRadius, center.dy + arrowSize);
    path.close();
  }

  void _drawLeftArrow(Path path, Offset center, double arrowSize, double curveRadius) {
    path.moveTo(center.dx + arrowSize, center.dy);
    path.lineTo(center.dx - arrowSize + curveRadius, center.dy - arrowSize);
    path.quadraticBezierTo(center.dx - arrowSize, center.dy - arrowSize,
        center.dx - arrowSize, center.dy - arrowSize + curveRadius);
    path.lineTo(center.dx - arrowSize, center.dy + arrowSize - curveRadius);
    path.quadraticBezierTo(center.dx - arrowSize, center.dy + arrowSize,
        center.dx - arrowSize + curveRadius, center.dy + arrowSize);
    path.close();
  }
}

class AgeRangeSlider extends StatefulWidget {
  const AgeRangeSlider({
    super.key,
    required this.rangeValues,
    required this.onRangeChange,
    this.padding,
    this.minRange,
    this.maxRange,
    this.textColor = AppColors.black,
  });

  final Function(RangeValues) onRangeChange;
  final RangeValues rangeValues;
  final double? minRange;
  final double? maxRange;
  final Color textColor;
  final EdgeInsetsGeometry? padding;

  @override
  State<AgeRangeSlider> createState() => _AgeRangeSliderState();
}

class _AgeRangeSliderState extends State<AgeRangeSlider> {
  late RangeValues _currentValues;
  bool _showAgeText = false;
  Timer? _ageTextTimer;

  @override
  void initState() {
    super.initState();
    _currentValues = widget.rangeValues;
  }

  @override
  void dispose() {
    _ageTextTimer?.cancel();
    super.dispose();
  }

  void _showAgeTextBox({required bool isActive, int duration = 2}) {
    setState(() {
      _showAgeText = isActive;
    });
    _ageTextTimer?.cancel();
    if (isActive) {
      _ageTextTimer = Timer(Duration(seconds: duration), () {
        setState(() {
          _showAgeText = false;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final actualMinRange = widget.minRange ?? AppConstants.nonMinorMinAge;
    final actualMaxRange = widget.maxRange ?? AppConstants.maximumAge;
    String ageRangeText = " ${_currentValues.start.round()}-${_currentValues.end.round()}";

    return Padding(
      padding: widget.padding ?? EdgeInsets.zero,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: Dimensions.XXLARGE_SPACE),
        child: Column(
          children: [
            AnimatedOpacity(
              opacity: 1.0,
              duration: AppConstants.quickAnimationDuration,
              child: Container(
                padding: EdgeInsets.symmetric(vertical: Dimensions.THIN_MARGIN),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadiusExtension.thickBorderRadius,
                ),
                width: 75,
                child: Text(
                  _showAgeText ? AppLanguage.age : ageRangeText,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: widget.textColor,
                  ),
                ),
              ),
            ),
            Space(spacing: Spacing.small),
            Expanded(
              child: CustomRangeSlider(
                values: _currentValues,
                min: actualMinRange,
                max: actualMaxRange,
                divisions: getDivisions,
                onChanged: (RangeValues values) {
                  setState(() {
                    _currentValues = values;
                  });
                  _showAgeTextBox(isActive: true, duration: 4);
                  widget.onRangeChange(values);
                },
                onChangeStart: (RangeValues values) {
                  _showAgeTextBox(isActive: true, duration: 4);
                },
                onChangeEnd: (RangeValues values) {
                  setState(() {
                    _currentValues = values;
                  });
                  _showAgeTextBox(isActive: false);
                  widget.onRangeChange(values);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  int get getDivisions {
    final min = widget.minRange ?? AppConstants.nonMinorMinAge;
    final max = widget.maxRange ?? AppConstants.maximumAge;
    return (max - min).toInt();
  }
}