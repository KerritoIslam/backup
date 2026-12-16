import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/text_display.dart';
import '../../widgets/buttons.dart';
import '../../widgets/pages.dart';
import '../../miscellaneous/constants/app_language.dart';
import '../../widgets/space.dart';

class ForgotPassword extends StatelessWidget {
  ForgotPassword({super.key, this.child, this.width, this.height});

  final Widget? child;
  final double? width;
  final double? height;
  final TextEditingController controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return SigninPage(
      leftAction: LeftAction.back,
      cardPadding: EdgeInsets.symmetric(vertical: Dimensions.LARGE_MARGIN, horizontal: Dimensions.XXLARGE_MARGIN),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            TextDisplay(
              text: AppLanguage.forgotPasswordTitle,
              textAlign: TextAlign.center,
                fontSize: FontSize.cardTitle,
                fontWeight: FontWeight.bold,
            ),
            Space(spacing: Spacing.large),
            TextDisplay(
              text: AppLanguage.forgotPassowrdInstructions,
              textAlign: TextAlign.center,
                fontWeight: FontWeight.w600,
            ),
            Space(spacing: Spacing.large),
            SizedBox(
              height: 34,
              child: TextFormField(
                controller: controller,
                style: TextStyle(
                  fontSize: FontSize.large.fontSize,
                  color: FontColor.primary.color
                ),
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.email_outlined),
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
                  ),
                  filled: true,
                  fillColor: AppColors.textField,
                  hintText: AppLanguage.email,
                  hintStyle: TextStyle(
                    fontSize: FontSize.large.fontSize,
                    color: FontColor.hintText.color
                  ),
                ),
              ),
            ),
            Space(spacing: Spacing.xxxlarge),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SubmitButton(
                  onTap: () async {
                    String email = controller.text;
                    _validateAndAttemptReset(context, email);
                  },
                ),
              ]
            ),
            Space(spacing: Spacing.xxxlarge),
          ]
        )
      ),
    );
  }

  void _validateAndAttemptReset(context, email) async {
    SignupModel.validateEmptiness(email) == null ? 
      await UserAuthentication.passwordReset(email)
      .then((resetResult) async {
        if (resetResult == null) {
          await AppDialog.messageDialog(
              context,
              message: AppLanguage.passwordResetEmailSent,
              onOkClick: ()=>Navigator.pop(context)
          );
        } else {
          await AppMethods.showToast(context, message: AppLanguage.tryAgain);
        }
      }) : AppMethods.showToast(context, message: AppLanguage.tryAgain);
      // 
  }
}