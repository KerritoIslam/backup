import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';
import '../../../../../../../../../../miscellaneous/constants/app_language.dart';

class UpcomingTabEmptyFaves extends StatelessWidget {
  const UpcomingTabEmptyFaves({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: Dimensions.LARGE_MARGIN),
      child: Align(
        alignment: Alignment.topCenter,
        child: TextDisplay(
          text: AppLanguage.noFaves,
          fontColor: FontColor.primary, 
          fontSize: FontSize.large,
          fontWeight: FontWeight.bold
        ),
      )
    );
  }
}