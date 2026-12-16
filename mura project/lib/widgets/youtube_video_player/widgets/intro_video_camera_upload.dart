import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'dart:math' as math;

class IntroVideoCameraUpload extends StatelessWidget {
  const IntroVideoCameraUpload({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: EdgeInsets.only(left: MediaQuery.of(context).size.width * .01),
        child: Align(
            alignment: Alignment.bottomLeft,
            child: TappableContainer(
                height: 30,
                width: 30,
                decoration: BoxDecoration(
                  color: AppColors.mainAccent,
                  borderRadius: BorderRadius.all(
                      Radius.circular(Dimensions.CARD_ROUNDING)),
                ),
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.rotationY(math.pi)
                    ..rotateZ(-math.pi / 1.5),
                  child: Icon(Icons.attachment, color: AppColors.white),
                ),
                onTap: () => onTap())));
  }
}
