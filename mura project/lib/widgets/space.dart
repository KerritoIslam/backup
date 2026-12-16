import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';

enum Spacing { zero, xsmall, small, normal, large, xlarge, xxlarge, xxxlarge, xxxxlarge, ambitious }

extension SpacingExtension on Spacing {
  double get dimension {
    switch (this) {
      case Spacing.xsmall:
        return Dimensions.XSMALL_SPACE;
      case Spacing.small:
        return Dimensions.SMALL_SPACE;
      case Spacing.normal:
        return Dimensions.NORMAL_SPACE;
      case Spacing.large:
        return Dimensions.LARGE_SPACE;
      case Spacing.xlarge:
        return Dimensions.XLARGE_SPACE;
      case Spacing.xxlarge:
        return Dimensions.XXLARGE_SPACE;
      case Spacing.xxxlarge:
        return Dimensions.XXXLARGE_SPACE;
       case Spacing.xxxxlarge:
        return Dimensions.XXXXLARGE_SPACE;
      default:
        return -1;
    }
  }
}

enum Axis { horizonal, vertical, symmetrical }

class Space extends StatelessWidget {
  const Space({
    super.key,
    this.spacing = Spacing.normal,
    this.axis = Axis.symmetrical,
    this.customHeight,
    this.customWidth,
  });

  final double? customHeight;
  final double? customWidth;
  final Spacing spacing;
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    double? height;
    double? width;
    if (spacing == Spacing.ambitious) {
      return Expanded(child: Container());
    } else {
      height = spacing.dimension;
      if (axis == Axis.symmetrical) {
        width = height;
      } else if (axis == Axis.horizonal) {
        width = height;
        height = null;
      }
      return SizedBox(
        height: customHeight ?? height,
        width: customWidth ?? width,
      );
    }
  }
}
