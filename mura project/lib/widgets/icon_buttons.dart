import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';

enum IconPosition {
  topLeft
}

class MuraIconButton extends StatelessWidget {
  const MuraIconButton({super.key, required this.onTap, required this.position, required this.icon});

  final VoidCallback onTap;
  final IconPosition position;
  final Icon icon;

  @override
  Widget build(BuildContext context) {
    Alignment alignment = _getAlignment;
    return Padding(
      padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
      child: Align(
        alignment: alignment,
        child: GestureDetector(
          onTap: () => onTap(),
          child: icon
        )
      )
    );
  }

  Alignment get _getAlignment {
    switch (position) {
      case IconPosition.topLeft:
        return Alignment.topLeft;
    }
  }
}