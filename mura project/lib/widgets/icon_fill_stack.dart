import 'package:flutter/material.dart';


class IconFillStack extends StatelessWidget {
  const IconFillStack({
    super.key,
    required this.selectedWidget,
    required this.unselectedWidget,
    this.fillLeft,
    this.fillRight,
    this.fillTop,
    this.fillBottom,
    required this.isSelected,
  });

  final Widget selectedWidget;
  final Widget unselectedWidget;
  final double? fillLeft;
  final double? fillRight;
  final double? fillTop;
  final double? fillBottom;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        unselectedWidget,
        if (isSelected) ...[
          Positioned(
              left: fillLeft,
              right: fillRight,
              bottom: fillBottom,
              top: fillTop,
              child: selectedWidget)
        ]
      ],
    );
  }
}
