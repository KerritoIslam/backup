import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/assets.dart';

class VillageResponseIcon extends StatelessWidget {
  const VillageResponseIcon({
    super.key,
    required this.onTap,
    this.isIcon = false,
    required this.imagepath,
    required this.iconSize,
    this.isQuestion = false,
    this.isPost = false,
    this.isResponseQuestion = false,
    this.isTopReply = false,
    this.showSelectedFlex = false,
    this.isFlex = false,
  });

  final VoidCallback onTap;
  final bool isIcon;
  final dynamic imagepath;
  final double iconSize;
  final bool isQuestion;
  final bool isPost;
  final bool isResponseQuestion;
  final bool isTopReply;
  final bool showSelectedFlex;
  final bool isFlex;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onTap(),
      child: isIcon
          ? /*Text(String.fromCharCode(imagepath
              .codePoint))*/
          Icon(
        imagepath, 
              color: isQuestion || isResponseQuestion && !isPost ? AppColors.responseCard : AppColors.white,
              
        size: iconSize * 1.2
      )
      : isFlex 
        ? Stack(
            children: [
              Image.asset(
                imagepath,
                height: iconSize,
                width: iconSize,
                color: isQuestion || isResponseQuestion && !isPost ? AppColors.responseCard : AppColors.white,
              ),

              if (showSelectedFlex)
                Image.asset(
                  Assets.flex_selected,
                  height: iconSize,
                  width: iconSize,
                  color: isQuestion || isResponseQuestion && !isPost ? AppColors.responseCard : AppColors.white,
                ),
            ],
          )
        : Image.asset(
        imagepath,
        height: iconSize,
        width: iconSize,
              color: isQuestion || isResponseQuestion && !isPost ? AppColors.responseCard : AppColors.white,
      ),
    );
  }
}