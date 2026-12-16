import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';

class SwipeableOverline extends StatefulWidget {
  const SwipeableOverline({super.key, required this.width, required this.height, this.onSwipeDown, this.onSwipeUp, this.onTap});
  final double width;
  final double height;
  final VoidCallback? onSwipeDown;
  final VoidCallback? onSwipeUp;
  final VoidCallback? onTap;

  @override
  State<SwipeableOverline> createState() => _SwipeableOverlineState();
}

class _SwipeableOverlineState extends State<SwipeableOverline> {

  late double _swipeStart;
  late double _swipeDistance;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      width: widget.width,
      height: widget.height,
      duration: const Duration(milliseconds: 500),
      curve: Curves.ease,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
        border: Border.all(width: 1, color: AppColors.black),
      ),
      child: GestureDetector(
        onPanStart: (details) => _swipeStart = details.globalPosition.dy,
        onPanUpdate: (details) => _swipeDistance = details.globalPosition.dy - _swipeStart,
        onPanEnd: (details) {
          if(_swipeDistance > 0) {
            widget.onSwipeDown?.call();
          } else if(_swipeDistance < 0) {
            debugPrint('Closing');
            widget.onSwipeUp?.call();
          } 
        },
        onTap: widget.onTap,
      ),
    );
  }
}