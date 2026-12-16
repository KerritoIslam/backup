import 'package:flutter/cupertino.dart';

class TappableContainer extends StatefulWidget {
  const TappableContainer({
    super.key,
    this.color,
    this.width,
    this.height,
    this.decoration,
    this.onTap,
    this.onDoubleTap,
    this.onTapUp,
    this.onTapDown,
    this.child,
    this.margin,
    this.constraints,
    this.padding,
    this.alignment,
  });
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final Function(TapUpDetails)? onTapUp;
  final Function(TapDownDetails)? onTapDown;
  final Color? color;
  final double? width;
  final double? height;
  final BoxDecoration? decoration;
  final EdgeInsets? margin;
  final Widget? child;
  final BoxConstraints? constraints;
  final EdgeInsets? padding;
  final Alignment? alignment;

  @override
  State<TappableContainer> createState() => _TappableContainerState();
}

class _TappableContainerState extends State<TappableContainer> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapUp: widget.onTapUp,
      onTap: widget.onTap,
      onTapDown: widget.onTapDown,
      onDoubleTap: widget.onDoubleTap,
      child: Container(
        padding: widget.padding,
        width: widget.width,
        height: widget.height,
        color: widget.color,
        decoration: widget.decoration,
        margin: widget.margin,
        constraints: widget.constraints,
        alignment: widget.alignment,
        child: widget.child,
      ),
    );
  }
}
