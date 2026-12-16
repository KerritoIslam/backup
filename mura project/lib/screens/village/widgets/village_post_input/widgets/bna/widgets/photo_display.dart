import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/icon_buttons.dart';
import 'package:mura/widgets/text_display.dart';

class PhotoDisplay extends StatelessWidget {
  const PhotoDisplay({
    super.key,
    required this.onTap,
    required this.image,
    required this.imageSize,
    required this.hintText,
    required this.onRemove
  });

  final VoidCallback onTap;
  final File? image;
  final double imageSize;
  final String hintText;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => onTap(),
      child: Container(
        height: imageSize,
        width: imageSize,
        decoration: BoxDecoration(
            boxShadow: const [
              BoxShadow(
                color: Colors.white,
                blurRadius: 25.0,
              )
            ],
          shape: BoxShape.rectangle,
          border: Border.all(color: Colors.white),
          color: AppColors.offWhite.withAlpha(150),
          borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING))
        ),
        child: Center(
          child: image == null
              ? TextDisplay(
                  text: hintText,
                  fontSize: FontSize.xlarge,
                  fontColor: FontColor.deepBlue,
                )
              : Stack(
                  children: [
                    Avatar(
                      sourceUrl: image!.path,
                      imageSource: MediaSourceType.file,
                      height: imageSize,
                      width: imageSize,
                    ),
                    MuraIconButton(
                      icon: Icon(Icons.cancel, color: AppColors.stopAccent),
                      position: IconPosition.topLeft,
                      onTap: () => onRemove(),
                    )
                  ]
                )
        )
      )
    );
  }
}