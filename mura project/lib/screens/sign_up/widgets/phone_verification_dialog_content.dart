import 'dart:ui';
import 'package:mura/screens/sign_up/widgets/signup_input.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import '../../../miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:flutter/material.dart';


class PhoneVerificationDialogContent extends StatefulWidget{
  PhoneVerificationDialogContent({required this.onDone});

  final Function onDone;

  @override
  _PhoneVerificationDialogContentState createState() => _PhoneVerificationDialogContentState();
}

class _PhoneVerificationDialogContentState extends State<PhoneVerificationDialogContent> {
  String codeInput = "";

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                  flex: 2,
                  child: Center(
                      child: TextDisplay(
                        text: AppLanguage.enterCodePrompt,
                        fontSize: FontSize.header,
                        textAlign: TextAlign.center,
                      )
                  )
              ),
              Expanded(
                  child: SignupInput(
                    hintText: AppLanguage.enterCodeHint,
                    onChanged: (value) => codeInput = value,
                    validation: (value) => value.length == 0? AppLanguage.emptyFieldError: null,
                  )
              ),
              SubmitButton(
                onTap: () => widget.onDone(codeInput),
              )
            ]
        )
    );
  }
}