import 'package:flutter/material.dart';

enum SlidingTrayOrientation { vertical, horizontal }

class SlidingTray extends StatefulWidget {
  const SlidingTray({
    super.key,
    required this.height,
    this.width,
    required this.child,
    required this.slidingTrayOrientation,
    this.onSlideDown,
    this.onSlideUp,
    this.onSlideRight,
    this.onSlideLeft,
    this.rounding,
    this.showAnimation = true,
  });

  final double height;
  final double? width;
  final Widget child;
  final SlidingTrayOrientation slidingTrayOrientation;
  final VoidCallback? onSlideDown;
  final VoidCallback? onSlideUp;
  final VoidCallback? onSlideRight;
  final VoidCallback? onSlideLeft;
  final BorderRadius? rounding;
  final bool showAnimation;

  @override
  State<SlidingTray> createState() => _SlidingTrayState();
}

class _SlidingTrayState extends State<SlidingTray> {
  late double _initialPan;
  late double _distancePan;
  @override
  Widget build(BuildContext context) {
    bool isVertical = widget.slidingTrayOrientation == SlidingTrayOrientation.vertical;

    return AnimatedContainer(
      height: widget.height,
      width: widget.width,
      duration:  Duration(milliseconds: widget.showAnimation ? 600 : 0),
      curve: Curves.linear,
      child: GestureDetector(
        onPanStart: (details) => setState(() =>
            _initialPan = isVertical ? details.globalPosition.dy : details.globalPosition.dx),
        onPanUpdate: (details) => setState(() => _distancePan =
            (isVertical ? details.globalPosition.dy : details.globalPosition.dx) - _initialPan),
        onPanEnd: (details) {
          if (_distancePan > 0) {
            if (isVertical) {
              widget.onSlideDown != null ? widget.onSlideDown!() : null;
            } else {
              widget.onSlideRight != null ? widget.onSlideRight!() : null;
            }
          } else if (_distancePan < 0) {
            if (isVertical) {
              widget.onSlideUp != null ? widget.onSlideUp!() : null;
            } else {
              widget.onSlideRight != null ? widget.onSlideRight!() : null;
            }
          }
        },
        child: widget.child,
      ),
    );
  }
}
