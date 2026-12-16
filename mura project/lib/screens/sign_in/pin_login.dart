import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/bcryption.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/pages.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/screens/sign_up/widgets/signup_input.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/widgets/loading_indicator.dart';

import '../../miscellaneous/constants/app_constants.dart';
import "../../widgets/buttons.dart";

// deprecated - 
class PinLogin extends StatelessWidget {
  const PinLogin(
      {super.key,
        required this.userPinEncrypted,
        required this.userid,
        this.isDialog = false,
        this.onPinFailure,
        this.onPinSucess});

  final String userPinEncrypted;
  final String? userid;
  final bool isDialog;
  final void Function()? onPinSucess;
  final void Function()? onPinFailure;

  @override
  Widget build(BuildContext context) {
    return BasePage(
      hasAppBar: false,
      showAppBar: false,
      leftAction: LeftAction.back,
      backgroundImage: Assets.signin_background,
      child: PinLoginContent(
          onPinFailure: onPinFailure,
          userPinEncrypted: userPinEncrypted,
          userid: userid,
          onPinSucess: onPinSucess,
          signUp: false),
    );
  }
}

class PinLoginContent extends StatefulWidget {
  const PinLoginContent({
    super.key,
    required this.userPinEncrypted,
    required this.userid,
    this.signUp = false,
    this.signUpCompleted,
    this.onPinSucess,
    this.onPinFailure,
    this.isDialog = false,
    this.isShowBackArrow = true,
    this.isShowSignOut = false,
    this.isShowForgot = false,
    this.showHeyText = false,
  });
  final String userPinEncrypted;
  final String? userid;
  final bool signUp;
  final bool isDialog;
  final bool isShowBackArrow;
  final bool isShowSignOut;
  final bool isShowForgot;
  final bool showHeyText;
  final Function(String)? signUpCompleted;
  final Function()? onPinSucess;
  final Function()? onPinFailure;

  @override
  State<PinLoginContent> createState() => _PinLoginContentState();
}

class _PinLoginContentState extends State<PinLoginContent> {
  final TextEditingController _myController = TextEditingController();
  final TextEditingController resetPinController = TextEditingController();

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController middleInitialsController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController accountStateController = TextEditingController();
  final TextEditingController motivatorController = TextEditingController();

  FocusNode firstNameFocusNode = FocusNode();
  FocusNode lastNameFocusNode = FocusNode();
  FocusNode miFocusNode = FocusNode();
  
  String pinError = "";
  double layerBlur = 1;
  final user = FirebaseAuth.instance.currentUser;
  String firstEntry = "";
  double iconSize = kToolbarHeight * 0.65;
  Widget? _showBackArrow;
  String? userName = '';
  bool showForgotPin = false;
  bool resetPin = false;

  bool showHeyText = false;
  bool signup = false;
  bool _isLoading = false;
  
  @override
  initState() {
    super.initState();
    showHeyText = widget.showHeyText;
    signup = widget.signUp;
    getUserFirstName();
  }

  @override
  void dispose() {
    firstNameFocusNode.dispose();
    lastNameFocusNode.dispose();
    miFocusNode.dispose();
    firstNameController.dispose();
    middleInitialsController.dispose();
    lastNameController.dispose();
    accountStateController.dispose();
    motivatorController.dispose();
    super.dispose();
  }

  resetToOriginalProps() {
    setState(() {
      showHeyText = widget.showHeyText;
      signup = widget.signUp;
    });
  }

  void getUserFirstName () async {
    final firstName = await AppPreferences.getFirstName();
    setState(() {
      userName = firstName;
    });
  }

  @override
  Widget build(BuildContext context) {
    if(widget.isShowBackArrow) {
      _showBackArrow = IconButton(
        icon: Icon(Icons.arrow_back_rounded,
        color: AppColors.appbarIcons, size: iconSize),
        onPressed: () {
          Navigator.pop(context);
        });
    } else if (!widget.isShowBackArrow && widget.isShowForgot) {
       _showBackArrow = IconButton(
        icon: Icon(Icons.arrow_back_rounded,
        color: AppColors.appbarIcons, size: iconSize),
        onPressed: () {
          Navigator.pop(context);
          UserAuthentication.signOut();
        });
    }
    return showForgotPin ? forgotPin : inputPin;  
  }

  Widget get inputPin => Column(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 50),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (_showBackArrow != null) _showBackArrow!,
            Spacer(),
              if(widget.isShowSignOut)
                BaseButton(
                  height: 40,
                  fontColor: FontColor.white,
                  width: 100,
                  color: AppColors.transparent,
                  onTap: () {
                    UserAuthentication.signOut();
                    Navigation.goToSignIn(context, makeFirst: true);
                  },
                  text: AppLanguage.signout,
                ), 
              if(widget.isShowForgot && !resetPin)
                BaseButton(
                  height: 40,
                  fontColor: FontColor.white,
                  width: 100,
                  color: AppColors.transparent,
                  onTap: () {
                    setState(() {
                      showForgotPin = true;
                      resetPin = true;
                    });
                  },
                  text: AppLanguage.forgotQuestion
                ),
            ],
          ),
        ),
        Space(spacing: Spacing.xxxlarge,),
        Flexible(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!signup && !widget.isDialog)
                showHeyText ? Padding(
                  padding: EdgeInsets.only(top: Dimensions.NORMAL_MARGIN),
                  child: TextDisplay(
                    text: '${AppLanguage.pinLoginHey} $userName',
                    fontWeight: FontWeight.bold,
                    fontSize: FontSize.header,
                  ),
                ) : SizedBox.shrink(),
              TextDisplay(
                text: signup
                    ? firstEntry.isEmpty
                        ? AppLanguage.pinLoginSignUp
                        : AppLanguage.pinLoginReenter
                    : AppLanguage.enterYourPin,
                fontWeight: FontWeight.bold,
                fontSize: FontSize.header,
              ),
              Space(customHeight: Dimensions.NORMAL_MARGIN),
              if(!resetPin)
               _pinCodeTextField(context, _myController),
              if(!showForgotPin && resetPin)
                _pinCodeTextField(context, resetPinController),
              if(pinError.isNotEmpty)
                TextDisplay(
                  text: pinError,
                  fontSize: FontSize.normal,
                  fontColor: FontColor.error,
                ),
            ],
          ),
        ),
        resetPin ? Flexible(
          flex: 3,
          child: NumPad(
            iconColor: Colors.grey,
            controller: resetPinController,
            delete: () {
              if (resetPinController.text.isNotBlank) {
                resetPinController.text = resetPinController.text
                    .substring(0, resetPinController.text.length - 1);
              }
            },
          ),
        ) : Flexible(
          flex: 3,
          child: NumPad(
            iconColor: Colors.grey,
            controller: _myController,
            delete: () {
              if (_myController.text.isNotBlank) {
                _myController.text = _myController.text
                    .substring(0, _myController.text.length - 1);
              }
            },
          ),
        )
      ],
    ); 

  Widget get forgotPin => Column(
    mainAxisAlignment: MainAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 65),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (_showBackArrow != null) _showBackArrow!,
            Padding(
              padding: EdgeInsets.only(left: 85),
              child: TextDisplay(
                text:AppLanguage.confirmTheFollowing,
                fontWeight: FontWeight.bold,
                fontSize: FontSize.normal,
              ),
            ),
          ],
        ),
      ),
      Space(spacing: Spacing.xlarge,),
      Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(children: [
              Expanded(
                  flex: 2,
                  child: SignupInput(
                    focusNode: firstNameFocusNode,
                    border: OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.white),
                        borderRadius: BorderRadius.horizontal(
                            left: Radius.circular(Dimensions.CARD_ROUNDING))),
                    textAlign: TextAlign.start,
                    height: 34,
                    controller: firstNameController,
                    hintText: AppLanguage.firstName,
                    onChanged: (value) => {},
                    validation: (String value) {},
                  )),
              Expanded(
                  child: SignupInput(
                focusNode: miFocusNode,
                border: OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.white),
                    borderRadius: BorderRadius.all(Radius.zero)),
                textAlign: TextAlign.start,
                height: 34,
                controller: middleInitialsController,
                hintText: AppLanguage.middleInitial,
                onChanged: (value) => {},
                validation: (String value) {},
              )),
              Expanded(
                  flex: 2,
                  child: SignupInput(
                    focusNode: lastNameFocusNode,
                    border: OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.white),
                        borderRadius: BorderRadius.horizontal(
                            right: Radius.circular(Dimensions.CARD_ROUNDING))),
                    textAlign: TextAlign.start,
                    height: 34,
                    controller: lastNameController,
                    hintText: AppLanguage.lastName,
                    onChanged: (value) {},
                    validation: (String value) {},
                    )),
            ]),
          ),
          if (firstNameFocusNode.hasFocus ||
              miFocusNode.hasFocus ||
              lastNameFocusNode.hasFocus)
            Row(
              children: [
                Expanded(
                  child: Text(
                    firstNameFocusNode.hasFocus
                        ? AppLanguage.firstLastNameMatch
                        : miFocusNode.hasFocus
                            ? AppLanguage.middleNameMatch
                            : lastNameFocusNode.hasFocus
                                ? AppLanguage.firstLastNameMatch
                                : "",
                    textAlign: TextAlign.start,
                    style: TextStyle(fontSize: FontSize.smaller.fontSize))
                  ),
              ]
            ),
        ],
      ),
      Space(
        spacing: Spacing.normal,
      ),
      Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              children: [
               TextDisplay(
                text:AppLanguage.accountStateOrRegion,
                fontWeight: FontWeight.bold,
                fontSize: FontSize.normal,
                ),
                Space(spacing: Spacing.normal),
                 Expanded(
                    child: SignupInput(
                  border: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.white),
                      borderRadius: BorderRadius.all(
                          Radius.circular(Dimensions.CARD_ROUNDING))),
                  onTap: () {},
                  controller: accountStateController,
                  height: 34,
                  textAlign: TextAlign.start,
                  onChanged: (value) {},
                  validation: (String value) {},
                  keyboardType: TextInputType.text,
                  onFieldSubmitted: (value) {}
                )),
              ],
            ),
          )
        ],
      ),
      Space(
        spacing: Spacing.normal,
      ),
      Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            children: [
              TextDisplay(
                text:AppLanguage.yourMotivator,
                fontWeight: FontWeight.bold,
                fontSize: FontSize.normal,
              ),
              Space(spacing: Spacing.normal),
              Expanded(
                child: SignupInput(
                  border: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.white),
                      borderRadius: BorderRadius.all(
                          Radius.circular(Dimensions.CARD_ROUNDING))),
                  onTap: () {},
                  controller: motivatorController,
                  textAlign: TextAlign.start,
                  height: 34,
                  hintText: AppLanguage.firstName,
                  onChanged: (value) {},
                  validation: (String value) {},
                  keyboardType: TextInputType.text,
                  onFieldSubmitted: (value) async {
                    setState(() {
                      _isLoading = true;
                    });

                    final fnameEmptiness = 
                      SignupModel.validateEmptiness(firstNameController.text);
                    final mnameEmptiness = 
                      SignupModel.validateEmptiness(middleInitialsController.text);
                    final lnameEmptiness = 
                      SignupModel.validateEmptiness(lastNameController.text);
                    final acctStateEmptiness = 
                      SignupModel.validateEmptiness(accountStateController.text);
                    final userMotivEmptiness = 
                      SignupModel.validateEmptiness(value);

                    if(
                      fnameEmptiness != null ||
                      mnameEmptiness != null || 
                      lnameEmptiness != null || 
                      acctStateEmptiness != null ||
                      userMotivEmptiness != null
                    ) {
                      AppMethods.showToast(context, message: AppLanguage.fieldsDoesNotMatch);
                      setState(() {
                        _isLoading = false;
                      });
                      return;
                    }

                    final fieldsValid = await _validateForgotQuestionFields(
                      firstNameController.text,
                      middleInitialsController.text,
                      lastNameController.text,
                      accountStateController.text,
                      motivatorController.text
                    );

                    if (!fieldsValid) {
                      AppMethods.showToast(context, message: AppLanguage.fieldsDoesNotMatch);
                      setState(() {
                        _isLoading = false;
                      });
                      return;
                    }
                    
                    setState(() {
                    _isLoading = false;
                    showForgotPin = false;
                    signup = true;
                    showHeyText = false;
                  });
                  },
              )
            ),
            ],
          ),
        )
      ],
    ),
    SizedBox(height: 200,),
    _isLoading ? SizedBox(height: 25, width: 25, child: LoadingIndicator(color: AppColors.white)): SizedBox.shrink(),
    ],
  ); 

  Widget _pinCodeTextField(BuildContext context, TextEditingController currentController) => Padding(
      padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
      child: PinCodeTextField(
        onCompleted: (value) {
          _onCompletePin(value, currentController);
        },
        showCursor: false,
        keyboardType: TextInputType.none,
        controller: currentController,
        textStyle: const TextStyle(
          fontSize: 15,
          color: Colors.white,
        ),
        obscureText: true,
        obscuringWidget: obscureWidget,
        appContext: context,
        length: 6,
        onChanged: (value) {
          setState(() {
            pinError = "";
          });
        },
        pinTheme: PinTheme(
          activeColor: AppColors.deepBlue,
          inactiveColor: pinError.isEmpty ? AppColors.white: AppColors.red,
          selectedColor: AppColors.white,
          shape: PinCodeFieldShape.box,
          fieldHeight: Dimensions.PIN_LOGIN_ICON_SIZE,
          borderWidth: AppConstants.thickWhiteBorderWidth,
          borderRadius: BorderRadius.circular(6.0)),
      ),
    );
  
  Widget get obscureWidget => Container(
      margin: EdgeInsets.all(Dimensions.SLIM_MARGIN),
      decoration: BoxDecoration(
        color: AppColors.deepBlue, // change this to the color you want
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(5), // adjust this as needed
      ),
    );

  Future<bool> _validateForgotQuestionFields (
      firstName,
      middleInitial,
      lastName,
      accountState,
      userMotivator,
    ) async {
    final Database database = Database();

    final userId = await AppPreferences.getUserId();
    
    bool fieldsMatch = await database.checkForgotQuestionFields(
      enteredFirstName: firstName, 
      enteredMiddleInitials: middleInitial, 
      enteredLastName: lastName, 
      enteredAccountState: accountState, 
      enteredUserMotivator: userMotivator, 
      userID: userId);

    if(!fieldsMatch) {
      return false;
    }
    return true;
  }

  void _onCompletePin(value, currentController) {
    if (widget.isDialog) {
      widget.onPinSucess?.call();
      return;
    }
    if (signup) {
      if (firstEntry.isEmpty) {
        setState(() {
          firstEntry = value;
          currentController.text = "";
        });
      } else {
        if (firstEntry == value && widget.signUpCompleted != null) {
          Navigator.pop(context);
          widget.signUpCompleted!(value);
        } else if (firstEntry == value && resetPin) {
          resetToOriginalProps();
          _updateUserPin(value, context);
        } else {
            currentController.text = "";
            setState(() {
              pinError = AppLanguage.pinMatchError;
              firstEntry = "";
            });
          widget.onPinFailure?.call();
        }
      }
    } else {
      if (Bcryption.match(value: currentController.text, encrypted: widget.userPinEncrypted)) {
        Navigation.goHome(context, widget.userid!,
            replaceCurrent: true);
        widget.onPinSucess?.call();
      } else {
        currentController.text = "";
        pinError = AppLanguage.incorrectPinError;
      }
    }
  }

}

Future<void> _updateUserPin (String newPin, context) async {
  final Database database = Database();
  final userId = await AppPreferences.getUserId();

  await database.setUserPin(pin: newPin, userId: userId);

  AppMethods.showToast(context, message: AppLanguage.pinUpdateSuccess);
  await Future.delayed(Duration(seconds: 2));

  UserAuthentication.signOut();
  Navigation.goToSignIn(context, makeFirst: true);
}

class NumPad extends StatefulWidget {
  final Color iconColor;
  final TextEditingController controller;
  final Function delete;

  const NumPad({
    super.key,
    this.iconColor = Colors.black,
    required this.delete,
    required this.controller,
  });

  @override
  State<NumPad> createState() => _NumPadState();
}

class _NumPadState extends State<NumPad> {
  final trianglePainterRed = TrianglePainterRed();
  List<String> numbers = [
    AppLanguage.decimal,
    AppLanguage.zero,
    AppLanguage.seven,
    AppLanguage.eight,
    AppLanguage.nine,
    AppLanguage.four,
    AppLanguage.five,
    AppLanguage.six,
    AppLanguage.one,
    AppLanguage.two,
    AppLanguage.three,
  ];
  @override
  Widget build(BuildContext context) {
    numbers.remove(AppLanguage.blank);
    numbers.insert(2, AppLanguage.blank);
    return GridView(
      shrinkWrap: true,
      reverse: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: Dimensions.THIN_MARGIN),
      children: numbers
        .map<Widget>((text) {
          if (text.isEmpty) {
            return _shuffelEraseWidget;
          }
          return NumberButton(number: text, controller: widget.controller);
        })
        .toList());
  }

  Widget get _shuffelEraseWidget => Container(
      decoration: BoxDecoration(
          boxShadow: const [
          BoxShadow(
            color: Colors.white,
            blurRadius: 25.0,
          )
        ],
        shape: BoxShape.rectangle,
        border: Border.all(color: Colors.white),
      ),
    child: Stack(
      children: [
        GestureDetector(
          onTapDown: (TapDownDetails details) => widget.delete(),
          child: CustomPaint(
            size: Size.infinite,
            painter: trianglePainterRed,
          ),
        ),

        Positioned(
          top: 5.0,
          left: 5.0,
          child: IconButton(
            onPressed: () => setState(() {
              numbers.shuffle();
            }),
            iconSize: 30,
            icon: Image.asset(
              height: 40,
              width: 40,
              Assets.randomisationIcon
            ),
          ),
        ),
      ],
    ));
}

class NumberButton extends StatefulWidget {
  final String number;
  final TextEditingController controller;

  const NumberButton({
    super.key,
    required this.number,
    required this.controller,
  });

  @override
  State<NumberButton> createState() => _NumberButtonState();
}

class _NumberButtonState extends State<NumberButton> {
  bool isPressed = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          isPressed = true;
        });
        Future.delayed(const Duration(milliseconds: 100), () {
          setState(() {
            isPressed = false;
          });
        });
        if (widget.controller.text.length < 6) {
          widget.controller.text += widget.number;
        }
      },
      child: Container(
        decoration: BoxDecoration(
          boxShadow: const [
            BoxShadow(
              color: Colors.white,
              blurRadius: 25.0,
            )
          ],
          shape: BoxShape.rectangle,
          border: Border.all(color: Colors.white),
        ),
        child: Center(
          child: Opacity(
            opacity: isPressed ? 0.5 : 1.0,
            child: Text(
              widget.number,
              style: TextStyle(
                fontSize: MediaQuery.sizeOf(context).width * 0.11,
                color: AppColors.deepBlue,
                fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }
}

class TrianglePainterRed extends CustomPainter {
  final Function? onTapRed;
  var path = Path();

  TrianglePainterRed({this.onTapRed});

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint1 = Paint()
      ..color = AppColors.white; // var path = Path();
    // second triangle
    Paint paint2 = Paint()
      ..color = AppColors.red
      ..maskFilter =
      MaskFilter.blur(BlurStyle.inner, 15.0); // var path = Path();

    path.moveTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawPath(path, paint1);
    canvas.drawPath(path, paint2);
  }

  @override
  bool hitTest(Offset position) {
    return path.contains(position);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// Test - firstname
// A - mi
// Account - last name
// Michigan - account state
// R52 - Family
// npuH2 - Test2