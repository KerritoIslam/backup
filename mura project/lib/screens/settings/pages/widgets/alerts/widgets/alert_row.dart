import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class AlertRow extends StatelessWidget {
  const AlertRow({super.key, this.title});
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Row(
            children: [
              Expanded(
                flex: title != null ? 1 : 2,
                child: title != null
                    ? TextDisplay(
                        text: title!,
                        fontColor: FontColor.black,
                        fontWeight: FontWeight.bold,
                        fontSize: FontSize.large,
                      )
                    : SizedBox(),
              ),
              Expanded(
                  flex: title != null ? 1 : 5,
                  child: Row(
                    mainAxisAlignment: title != null
                        ? MainAxisAlignment.spaceBetween
                        : MainAxisAlignment.end,
                    children: [
                      if (title != null) ...[
                        TextDisplay(
                          fontColor: FontColor.black,
                          text: AppLanguage.push,
                          fontWeight: FontWeight.normal,
                          fontSize: FontSize.normalPlus,
                        ),
                        TextDisplay(
                          fontColor: FontColor.black,
                          text: AppLanguage.bell,
                          fontWeight: FontWeight.normal,
                          fontSize: FontSize.normalPlus,
                        ),
                        TextDisplay(
                          fontColor: FontColor.black,
                          text: AppLanguage.email,
                          fontWeight: FontWeight.normal,
                          fontSize: FontSize.normalPlus,
                        ),
                      ],
                      if (title == null) ...[
                        TextDisplay(
                          fontColor: FontColor.black,
                          text: AppLanguage.villagers,
                          fontWeight: FontWeight.normal,
                          fontSize: FontSize.small,
                        ),
                        Space(),
                        TextDisplay(
                          fontColor: FontColor.black,
                          text: AppLanguage.motivators,
                          fontWeight: FontWeight.normal,
                          fontSize: FontSize.small,
                        ),
                        Space(),
                        TextDisplay(
                          fontColor: FontColor.black,
                          text: AppLanguage.believers,
                          fontWeight: FontWeight.normal,
                          fontSize: FontSize.small,
                        ),
                        Space(),
                        TextDisplay(
                          fontColor: FontColor.black,
                          text: AppLanguage.believing,
                          fontWeight: FontWeight.normal,
                          fontSize: FontSize.small,
                        ),
                      ],
                    ],
                  )),
            ],
          ),
        ),
        Divider(
          thickness: 4,
          color: AppColors.white,
        ),
      ],
    );
  }
}
