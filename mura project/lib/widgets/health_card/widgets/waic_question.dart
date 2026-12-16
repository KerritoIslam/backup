
import 'package:flutter/material.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/checkbox.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class HealthCardWAICQuestion extends StatelessWidget {
  const HealthCardWAICQuestion({
    super.key,
    required this.fontColor,
    required this.waicTermsAccepted,
    required this.onWaicTermsChange
  });

  final FontColor fontColor;
  final bool waicTermsAccepted;
  final VoidCallback onWaicTermsChange;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          MuraCheckbox(
            checked: waicTermsAccepted,
            type: CheckboxType.square,
            onChanged: (){
              // If already checked, just uncheck
              if (waicTermsAccepted) {
                onWaicTermsChange();
              } else {
                _waicPopUp(context);
              }
            }
          ),
          Space(),
          TextDisplay(
            text: AppLanguage.WAICTermsShort,
            fontColor: fontColor,
          )
        ],
      )
    );
  }

  void _waicPopUp(context) => Navigation.goToFullScreenPU(context,
  header: AppLanguage.WAICTermsHeader,
  bodyText: AppLanguage.WAICTerms,
  buttonText: AppLanguage.iAccept,
  onButtonTap: onWaicTermsChange
  );
}