import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/widgets/text_display.dart';

class OriginalPostDeleted extends StatelessWidget {
  const OriginalPostDeleted({super.key, this.type = BcastType.post});
  final BcastType type;

  @override
  Widget build(BuildContext context) {
    return Container( 
      width: double.infinity, 
      margin: EdgeInsets.only(top: Dimensions.SLIM_MARGIN),
      padding: EdgeInsets.only(top: Dimensions.SLIM_MARGIN, left: Dimensions.SLIM_MARGIN),
      decoration: BoxDecoration(
        color: AppColors.feintDark,
        border: Border(top: BorderSide(width: 3, color: AppColors.transparent))
      ),
      child: TextDisplay(text: AppLanguage.originalBcastDeleted(type),fontColor: FontColor.white,),
    );
  }
}