import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/objects/eval.dart';

class UserRatingIcon extends StatelessWidget {
  const UserRatingIcon({
    super.key,
    required this.rating,
    this.size
  });

  final Rating? rating;
  final double? size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(_ratingImage!,
      height: size,
      width: size
    );
  }

  String? get _ratingImage {
    switch(rating){
      case Rating.positive:
        return Assets.positive;
      case Rating.leanPositive:
        return Assets.lean_positive;
      case Rating.leanNegative:
        return Assets.lean_negative;
      case Rating.negative:
        return Assets.negative;
      default:
        return Assets.neutral;
    }
  }
}