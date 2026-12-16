import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/objects/user_info.dart' as uinfo;
import 'package:mura/screens/sign_in/pin_login.dart';
import 'package:mura/screens/sign_up/widgets/intl_phone_number_input.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';

import '../../miscellaneous/constants/app_language.dart';
import '../../widgets/buttons.dart';
import '../../widgets/pages.dart';

import 'package:intl_phone_number_input/intl_phone_number_input.dart';

class MainSignIn extends StatefulWidget {
  const MainSignIn(
      {super.key,
      this.child,
      this.width,
      this.height,
      this.isNewInstall = false});
  final Widget? child;
  final double? width;
  final double? height;
  final bool isNewInstall;

  @override
  State<MainSignIn> createState() => _MainSignInState();
}

class _MainSignInState extends State<MainSignIn> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final businessEmailController = TextEditingController();
  final phoneController = TextEditingController();
  bool businessVisible = false;
  final TextEditingController controller = TextEditingController();
  bool _isLoading = false;
  final PageController _pageController = PageController();
  bool _isFirstPage = true;
  bool _isAccess = true;
  bool _isPhoneAccess = true;
  String phoneNumber = "";
  String isoCode = "";
  String dialCode = "";
  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _isFirstPage = _pageController.page == 0;
      });
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    businessEmailController.dispose();
    controller.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isNewInstall) {
      Future.microtask(() => Navigation.goToSignUp(context));
    }

    return SigninPage(
      // isKeyBoardOpen: MediaQuery.of(context).viewInsets.bottom != 0,
      leftAction: LeftAction.none,
      cardPadding: EdgeInsets.symmetric(vertical: Dimensions.LARGE_MARGIN),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Space(
            spacing: Spacing.large,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BaseButton(
                height: 35,
                width: 110,
                fontColor: !_isFirstPage ? FontColor.black : FontColor.white,
                color:
                    _isFirstPage ? AppColors.mainAccent : AppColors.transparent,
                onTap: () {
                  setState(() {
                    _pageController.animateToPage(0,
                        duration: Duration(milliseconds: 300),
                        curve: Curves.easeInOut);
                  });
                },
                text: AppLanguage.access,
              ),
              SizedBox(width: 20),
              BaseButton(
                  height: 35,
                  fontColor: !_isFirstPage ? FontColor.white : FontColor.black,
                  width: 110,
                  color: !_isFirstPage
                      ? AppColors.mainAccent
                      : AppColors.transparent,
                  onTap: () {
                    setState(() {
                      _pageController.animateToPage(1,
                          duration: Duration(milliseconds: 300),
                          curve: Curves.easeInOut);
                    });
                  },
                  text: AppLanguage.forgotQuestion),
            ],
          ),
          Space(
            spacing: Spacing.large,
          ),
          Expanded(
            child: PageView(controller: _pageController, children: [
              Column(
                children: [
                  _isPhoneAccess
                      ? _signinInput(const Icon(Icons.phone), AppLanguage.phone,
                          phoneController, suffixIcon: true, isPhone: true)
                      : _signinInput(const Icon(Icons.alternate_email_outlined),
                          AppLanguage.email, emailController,
                          suffixIcon: true),
                  Space(
                    spacing: Spacing.xsmall,
                  ),
                  _signinInput(const Icon(Icons.lock_outlined),
                      AppLanguage.password, passwordController,
                      obscureText: true),
                  Space(
                    spacing: Spacing.xsmall,
                  ),
                  Visibility(
                      visible: businessVisible,
                      child: _signinInput(
                          const Icon(Icons.alternate_email_outlined),
                          AppLanguage.businessEmail,
                          businessEmailController)),
                  if (businessVisible) Space(),
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: Dimensions.NORMAL_MARGIN),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TappableText(
                            fontWeight: FontWeight.bold,
                            text: !_isAccess
                                ? AppLanguage.revert
                                : AppLanguage.businessAccess,
                            onTap: () {
                              AppMethods.showToast(context,
                                  message: AppLanguage.inAlpha("B-account"));
                            }),
                      ],
                    ),
                  ),
                  Space(
                    spacing: Spacing.xxlarge,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: Dimensions.SLIM_MARGIN),
                    child: SigninButton(
                      isLoading: _isLoading,
                      onTap: () async {
                        String phone = phoneNumber;
                        String email = emailController.text;
                        String password = passwordController.text;
                        String businessEmail = businessEmailController.text;
                        _validateAndAttemptSignIn(
                            context,
                            email,
                            phone,
                            _isPhoneAccess,
                            password,
                            businessEmail,
                            businessVisible);
                      },
                    ),
                  ),
                  Space(
                    spacing: Spacing.large,
                  ),
                  TappableText(
                    fontSize: FontSize.xlarge,
                    fontWeight: FontWeight.bold,
                    text: AppLanguage.noAccount,
                    textAlign: TextAlign.center,
                    onTap: () => Navigation.goToSignUp(context),
                  ),
                ],
              ),
              Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: Dimensions.SLIM_MARGIN),
                    child: TextDisplay(
                      text: AppLanguage.forgotPassowrdInstructions,
                      textAlign: TextAlign.center,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Space(spacing: Spacing.large),
                  TextFormField(
                    controller: controller,
                    style: TextStyle(
                        fontSize: FontSize.normalPlus.fontSize,
                        color: FontColor.black.color),
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(vertical: 20.0),
                      prefixIcon: Icon(Icons.alternate_email_outlined),
                      border: InputBorder.none,
                      filled: true,
                      fillColor: AppColors.textField,
                      hintText: AppLanguage.email,
                      hintStyle: TextStyle(
                          fontSize: FontSize.normalPlus.fontSize,
                          color: FontColor.hintText.color),
                    ),
                  ),
                  Space(spacing: Spacing.xxxlarge),
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: Dimensions.SLIM_MARGIN),
                    child: SubmitButton(
                      width: double.infinity,
                      onTap: () async {
                        String email = controller.text;
                        _validateAndAttemptReset(context, email);
                      },
                    ),
                  ),
                ],
              )
            ]),
          ),
        ],
      ),
    );
  }

  _signinInput(Icon prefixIcon, String hint, TextEditingController controller,
      {bool obscureText = false,
      bool suffixIcon = false,
      bool isPhone = false}) {
    return isPhone
        ? Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: IntlPhoneNumberInput(
                  alpha2Code: "",
                  isoCode: isoCode,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.zero,
                      borderSide: BorderSide.none),
                  controller: controller,
                  fontSize: FontSize.normalPlus.fontSize,
                  contentPadding: EdgeInsets.symmetric(vertical: 22.0),
                  suffixIcon: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isPhoneAccess = false;
                        });
                      },
                      child: Container(
                        margin: EdgeInsets.only(right: Dimensions.SLIM_MARGIN),
                        height: 5,
                        child: Icon(
                          Icons.alternate_email,
                        ),
                      )),
                  hintColor: FontColor.hintText.color,
                  fillColor: AppColors.textField,
                  hintText: hint,
                  onChanged: (PhoneNumber value) {
                    setState(() {
                      phoneNumber = value.phoneNumber!;
                      isoCode = value.isoCode!;
                    });
                  },
                  keyboardType: TextInputType.number,
                  validated: false,
                  onSubmit: (value) {},
                  validationIcon: true,
                  textAlign: TextAlign.start,
                ),
              ),
            ],
          )
        : TextFormField(
            controller: controller,
            obscureText: obscureText,
            style: TextStyle(
                fontSize: FontSize.normalPlus.fontSize,
                color: FontColor.black.color),
            decoration: InputDecoration(
              contentPadding: EdgeInsets.symmetric(vertical: 22.0),
              prefixIcon: prefixIcon,
              suffixIcon: suffixIcon
                  ? GestureDetector(
                      onTap: () {
                        setState(() {
                          _isPhoneAccess = true;
                        });
                      },
                      child: Icon(Icons.phone_enabled_outlined))
                  : null,
              prefixIconColor: AppColors.textFieldHint,
              border: InputBorder.none,
              filled: true,
              fillColor: AppColors.textField,
              hintText: hint,
              hintStyle: TextStyle(
                  fontSize: FontSize.normalPlus.fontSize,
                  color: FontColor.hintText.color),
            ),
          );
  }

  void _validateAndAttemptSignIn(
      BuildContext context,
      String email,
      String phone,
      bool isPhoneAccess,
      String password,
      String businessEmail,
      bool businessVisible) async {
    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
    });
    String? canSignIn = _canSignIn(isPhoneAccess ? phone : email, isPhoneAccess,
        password, businessEmail, businessVisible);
    if (canSignIn == null) {
      await UserAuthentication.attemptLogin(
              email, phone, isPhoneAccess, password)
          .then((loginResult) async {
        if (loginResult is UserCredential) {
          final database = Database(userId: loginResult.user!.uid);
          final currentUser = await database.downloadCurrentUserInfo();
          setState(() {
            _isLoading = false;
          });
          final userInfo =
              uinfo.UserInfo.fromSnapshot(currentUser, userId: database.userId);

          final userPin = await database.getUserPin(userId: userInfo.userId);

          AppPreferences.setUserId(userInfo.userId);
          AppPreferences.setPin(userPin);
          AppPreferences.setTitle(userInfo.title);
          AppPreferences.setAvatar(userInfo.avatar);
          AppPreferences.setFirstName(userInfo.firstName);
          AppPreferences.setMiddleInitial(userInfo.middleInitial);
          AppPreferences.setLastName(userInfo.lastName);
          AppPreferences.setAccountType(userInfo.userType);
          AppPreferences.setBasedInUS(userInfo.basedInUS);
          AppPreferences.setBasedInCity(userInfo.basedInCity);
          AppPreferences.setBasedInStateRegion(userInfo.basedInStateRegion);
          if (userInfo.dateOfBirth != null) {
            AppPreferences.setDateOfBirth(userInfo.dateOfBirth!);
          }
          AppPreferences.setGender(userInfo.sex);
          if (userInfo.profileRestriction != null) {
            AppPreferences.setProfileRestrictionImposedBy(
                userInfo.profileRestriction!.imposedBy.name);
            AppPreferences.setProfileRestrictionType(
                userInfo.profileRestriction!.type.name);
          }
          AppPreferences.setIsPrivate(userInfo.isPrivate);
          AppPreferences.setPinUnlockedState(true);

          AppDialog.glassDialog(
            context,
            fullScreen: true,
            useSafeArea: false,
            content: PinLoginContent(
              signUp: false,
              userPinEncrypted: userPin,
              userid: userInfo.userId,
              isShowBackArrow: false,
              isShowForgot: true,
              showHeyText: true,
            ),
          );
        } else {
          AppMethods.showToast(context, message: loginResult as String);
        }
      });
    } else {
      AppMethods.showToast(context, message: canSignIn);
    }
    setState(() {
      _isLoading = false;
    });
  }

  String? _canSignIn(String access, bool isPhoneAccess, String password,
      String businessEmail, bool businessVisible) {
        final passwordEmptiness = SignupModel.validateEmptiness(password);
   
        if (isPhoneAccess) {
          if (!checkPhoneEmptiness(access, dialCode) && passwordEmptiness != null) {
            return AppLanguage.phoneAndPassEmpty;
          } else if (!checkPhoneEmptiness(access, dialCode) || passwordEmptiness != null) {
            return AppLanguage.phoneOrPassEmpty;
          }
        } else {
            if (SignupModel.validateEmptiness(access) != null && passwordEmptiness != null) {
              return AppLanguage.emailAndPassEmpty;
            } else if (SignupModel.validateEmptiness(access) != null || passwordEmptiness != null) {
              return AppLanguage.emailOrPassEmpty;
            } 
        }
        
    bool isNotAccess = isPhoneAccess
        ? SignupModel.validatePhone(
                dialCode, phoneNumber.replaceFirst(dialCode, "")) !=
            null
        : SignupModel.validateEmail(access) != null;
    if (isNotAccess ||
       passwordEmptiness != null ||
        SignupModel.validateEmptiness(businessEmail) != null &&
            businessVisible) {
      return AppLanguage.tryAgain;
    } else {
      return null;
    }
  }

  void _validateAndAttemptReset(context, email) async {
    SignupModel.validateEmptiness(email) == null
        ? await UserAuthentication.passwordReset(email)
            .then((resetResult) async {
            if (resetResult == AppLanguage.emailDoesNotExist) {
              await AppMethods.showToast(context, message: AppLanguage.emailDoesNotExist);
              return;
            }

            if (resetResult == null) {
              await AppDialog.messageDialog(context,
                  message: AppLanguage.passwordResetEmailSent,
                  onOkClick: () => Navigator.pop(context));
            } else {
              await AppMethods.showToast(context,
                  message: AppLanguage.tryAgain);
            }
          })
        : AppMethods.showToast(context, message: AppLanguage.tryAgain);
    //
  }

  bool checkPhoneEmptiness (String? phoneNumber, String dialCode) {
    if (phoneNumber == null || dialCode == '') return false;

    return phoneNumber.trim() == dialCode.trim() ? false : true;
  }
}
