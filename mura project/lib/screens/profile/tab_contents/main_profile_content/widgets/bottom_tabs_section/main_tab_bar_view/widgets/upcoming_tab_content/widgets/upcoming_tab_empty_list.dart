import 'package:flutter/material.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';

class UpcomingTabEmptyList extends StatelessWidget {
  const UpcomingTabEmptyList({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: Dimensions.LARGE_MARGIN),
      child: Align(
        alignment: Alignment.topCenter,
        child: Column(
            children: [
              TextDisplay(
                text: text,
                fontColor: FontColor.primary, 
                fontSize: FontSize.large,
                fontWeight: FontWeight.bold
              ),
              TappableText(
                text: AppLanguage.joinOrCreateOne,
                fontColor: FontColor.appAccent, 
                fontSize: FontSize.large,
                fontWeight: FontWeight.bold,
                onTap: () => Navigation.goToSeek(context)
              )
            ]
          )
      )
    );
  }
}