import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class RemindNoMoreDialogContent extends StatefulWidget {
  const RemindNoMoreDialogContent({
    super.key, 
    required this.body,
    required this.onGotItClick,
  });
  
  final String body;
  final Function() onGotItClick;

  @override
  State<RemindNoMoreDialogContent> createState() => _RemindNoMoreDialogContentState();
}

class _RemindNoMoreDialogContentState extends State<RemindNoMoreDialogContent> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
              child: Center(
                  child: TextDisplay(
                    text: widget.body,
                    textAlign: TextAlign.center,
                    fontSize: FontSize.header,
                    fontWeight: FontWeight.bold,
                    fontColor: FontColor.button,
                  )
              )
          ),
          Space(),
          BaseButton(
            text: AppLanguage.gotIt,
            onTap: (){
              Navigator.pop(context);
              widget.onGotItClick();
            },
          )
        ],
      )
    );
  }
}


