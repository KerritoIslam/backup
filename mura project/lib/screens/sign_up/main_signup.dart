import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/controllers/firebase/bcryption.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/screens/sign_up/pages/account_type.dart';
import 'package:mura/screens/sign_up/pages/additional_info/additional_info.dart';
import 'package:mura/screens/sign_up/pages/basic_info.dart';
import 'package:mura/screens/sign_up/pages/goals.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/pages.dart';
import 'package:mura/widgets/popups/info_series_popup.dart';
import 'package:cloud_functions/cloud_functions.dart';

class MainSignUp extends StatefulWidget {
  const MainSignUp({Key? key}) : super(key: key);

  @override
  _MainSignUpState createState() => _MainSignUpState();
}

class _MainSignUpState extends State<MainSignUp> {
  late List<Widget> consumerSteps;
  late List<Widget> providerSteps;
  UserCredential? user;
  late PhoneAuthCredential _phoneCredential;
  TextEditingController mPhoneVerifyController = TextEditingController();
  TextEditingController pinTextEditingController = TextEditingController();
  TextEditingController emailTextEditingController = TextEditingController();
  TextEditingController phoneTextEditingController = TextEditingController();
  String accountType = "";
  bool isConsumer = true;
  bool isBusiness = false;
  String _verificationId = '';
  String userId = "";
  int index = 0;

  @override
  void dispose() {
    emailTextEditingController.dispose();
    phoneTextEditingController.dispose();
    mPhoneVerifyController.dispose();
    pinTextEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    providerSteps = [
      AccountType(
        onNext: next,
      ),
      AdditionalInfo(
          isKeyboardOpen: MediaQuery.of(context).viewInsets.bottom > 0),
      BasicInfo(
        mPhoneVerifyController: mPhoneVerifyController,
        pinTextEditingController: pinTextEditingController,
        emailTextEditingController: emailTextEditingController,
        phoneTextEditingController: phoneTextEditingController,
        verifyEmailVerificationCode: _verifyEmailVerificationCode,
        verifyPhoneVerificationCode: _verifyPhoneVerificationCode,
        sendEmailVerificationCode: _sendEmailVerificationCode,
        sendSMSVerificationCode: _sendSMSVerificationCode,
      ),
      const SignupGoals()
    ];
    consumerSteps = [
      AccountType(
        onNext: next,
      ),
      BasicInfo(
        mPhoneVerifyController: mPhoneVerifyController,
        pinTextEditingController: pinTextEditingController,
        emailTextEditingController: emailTextEditingController,
        phoneTextEditingController: phoneTextEditingController,
        verifyEmailVerificationCode: _verifyEmailVerificationCode,
        verifyPhoneVerificationCode: _verifyPhoneVerificationCode,
        sendEmailVerificationCode: _sendEmailVerificationCode,
        sendSMSVerificationCode: _sendSMSVerificationCode,
      ),
      const SignupGoals()
    ];

    final signupModel = SignupModel.of(context);
    isConsumer = signupModel.isConsumer;
    isBusiness = signupModel.accountType == AppConstants.business;
    bool isBasicInfo =
        index == 2 && signupModel.accountType != AppConstants.individual ||
            index == 1 && signupModel.accountType == AppConstants.individual;

    return PopScope(
      canPop: !isBasicInfo || user == null,
      onPopInvoked: (didPop) async {
        if (isBasicInfo) {
          signupModel.showNavigation = false;
        }
        _deleteUser();
        Navigator.of(context).pop();
      },
      child: SignupPage(
        showNavigation: signupModel.showNavigation,
        cardPadding: EdgeInsets.only(
            top: Dimensions.LARGE_MARGIN, bottom: Dimensions.SLIM_MARGIN),
        currentIndex: index,
        count: steps.sublist(1).length,
        onDone: () {
          _completeSignup(context);
        },
        returnToSelection: () => setState(() {
          index = 0;
          signupModel.showNavigation = false;
        }),
        onPrevious: () => setState(() {
          --index;
          if (index == 0) {
            signupModel.showNavigation = false;
          }
        }),
        onNext: next,
        canNext: () {
          if (index == 0) {
            return signupModel.firstValidation;
          } else if (index == 1) {
            bool validated = signupModel.secondValidation;
            if (!signupModel.isConsumer && !validated) {
              if (signupModel.areaOfSpecialty.isEmpty) {
                AppMethods.showToast(context,
                    message: AppLanguage.specialityError);
              } else if (signupModel.expertTrainerSince == null) {
                AppMethods.showToast(context,
                    message: AppLanguage.experienceDateError);
              }
            }
            return validated;
          } else if (index == 2) {
            return signupModel.thirdValidation;
          } else {
            return signupModel.fourthValidation;
          }
        },
        canPrevious: () {
          if (index == 1) return signupModel.subSectionValidation;
          return true;
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
          child: steps[index],
        ),
      ),
    );
  }

  Future<void> _sendSMSVerificationCode(
      SignupModel signupModel, BuildContext context) async {
    signupModel.phoneAlreadyInUse = false;
    signupModel.sendingSms = true;
    signupModel.wrongSmsCodeVerified = false;
    // Check if the phone number exists in the database
    final userRecord = await FirebaseFirestore.instance
        .collection(AppConstants.users)
        .where(AppConstants.phoneNumber,
            isEqualTo: signupModel.fullPhoneNo.trim())
        .limit(1)
        .get();

    if (userRecord.docs.isNotEmpty) {
      // Phone number already exists
      phoneTextEditingController.text = "";
      signupModel.sendingSms = false;
      signupModel.phoneAlreadyInUse = true;
      signupModel.isSmsCodeSent = false;
      AppMethods.showToast(context,
          message: AppLanguage.alreadyInUsePhoneError);
    } else {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: signupModel.fullPhoneNo,
        verificationFailed: (FirebaseAuthException e) async {
          signupModel.sendingSms = false;
          if (e.code == AppConstants.phoneAlreadyExistCodeError) {
            phoneTextEditingController.text = "";
            signupModel.phoneAlreadyInUse = true;
            signupModel.isSmsCodeSent = false;
          } else {
            e.message != null
                ? AppDialog.messageDialog(context, message: e.message!)
                : AppMethods.showToast(context,
                    message: AppLanguage.somethingWentWrong);
          }
        },
        verificationCompleted: (PhoneAuthCredential phoneCredential) {
          signupModel.sendingSms = false;
          _phoneCredential = phoneCredential;
          signupModel.isSmsCodeVerified = true;
          signupModel.isSmsCodeSent = false;
          AppMethods.showToast(context,
              message: AppLanguage.phoneNumberVerified);
        },
        codeSent: (String verificationId, int? resendToken) async {
          signupModel.sendingSms = false;
          _verificationId = verificationId;
          signupModel.isSmsCodeSent = true;
          AppDialog.messageDialog(context,
              buttonText: AppLanguage.gotIt,
              height: DialogPopUpHeight.halfPlus,
              message: AppLanguage.verificationCodeSentToPhone);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
    }
  }

  Future<void> _sendEmailVerificationCode(SignupModel signupModel) async {
    signupModel.sendingEmail = true;
    signupModel.emailAlreadyInUser = false;
    signupModel.wrongEmailCodeVerified = false;
    int? emailValidation =
        await UserAuthentication.nSignInMethods(signupModel.email.trim());
    if (emailValidation == null || emailValidation > 0) {
      signupModel.sendingEmail = false;
      String errorMessage = emailValidation == null
          ? AppLanguage.invalidEmailError
          : AppLanguage.alreadyInUseEmailError;
      if (errorMessage == AppLanguage.alreadyInUseEmailError) {
        emailTextEditingController.text = "";
        signupModel.emailAlreadyInUser = true;
        signupModel.isEmailCodeSent = false;
      } else {
        _signupIssue(context, errorMessage);
      }
    } else {
      final emailCredential = EmailAuthProvider.credential(
          email: signupModel.email, password: signupModel.password);
      userId = emailCredential.providerId;
      await FirebaseFunctions.instance
          .httpsCallable(AppConstants.sendEmailVerificationOTP)
          .call(
        {
          AppConstants.emailUserId: userId,
          AppConstants.userFirstName: signupModel.firstName.trim(),
          AppConstants.userLastName: signupModel.lastName.trim(),
          AppConstants.userEmail: signupModel.email.trim(),
        },
      ).then((_) {
        signupModel.sendingEmail = false;
        signupModel.isEmailCodeSent = true;
        AppDialog.messageDialog(context,
            height: DialogPopUpHeight.halfPlus,
            buttonText: AppLanguage.gotIt,
            message: AppLanguage.verificationCodeSentToEmail);
      }).catchError((onError) {
        signupModel.sendingEmail = false;
        AppMethods.showToast(context, message: AppLanguage.somethingWentWrong);
      });
    }
  }

  goToEmailPage() => setState(() {
        index = isConsumer ? 1 : 2;
      });
  get steps => isConsumer
      ? consumerSteps
      : isBusiness
          ? providerSteps.sublist(0, 3)
          : providerSteps;
  next() {
    final signupModel = SignupModel.of(context);
    signupModel.showNavigation = true;
    if (index == steps.length - 2) {
      _setDBUserBasicInfo(signupModel);
    } else {
      setState(() {
        ++index;
      });
      if (index == 1 && isBusiness) {
        AppDialog.messageDialog(context,
            message: AppLanguage.iAttestAuthorized,
            buttonText: AppLanguage.iAmAuthorized);
      }
      if (index == steps.length - 1 && !isBusiness) {
        bool isMinor = int.parse(signupModel.age) < 18;
        AppDialog.messageDialog(context, message: AppLanguage.signupGoalPrompt);
        if (isMinor && signupModel.accountType == AppConstants.family) {
          setState(() {
            index = consumerSteps.length - 1;
          });
          signupModel.convertToIndividualAccount();
          AppDialog.messageDialog(context,
              message: AppLanguage.minorMustBeIndividual);
        }
      }
    }
  }

  Future<void> _setDBUserBasicInfo(SignupModel signupModel) async {
    signupModel.emailAlreadyInUser = false;
    signupModel.phoneAlreadyInUse = false;
    int? emailValidation = signupModel.isEmailCodeVerified
        ? 0
        : await UserAuthentication.nSignInMethods(signupModel.email.trim());
    if (emailValidation == null || emailValidation > 0) {
      String errorMessage = emailValidation == null
          ? AppLanguage.invalidEmailError
          : AppLanguage.alreadyInUseEmailError;
      if (errorMessage == AppLanguage.alreadyInUseEmailError) {
        emailTextEditingController.text = "";
        signupModel.emailAlreadyInUser = true;
        signupModel.isEmailCodeSent = false;
      } else {
        _signupIssue(context, errorMessage);
      }
    } else if (!signupModel.hasBasicInfo) {
      _signupIssue(context, signupModel.basicInfoValidation);
    } else if (!signupModel.isEmailCodeVerified) {
      _signupIssue(context, AppLanguage.emailNotVerified);
    } else if (!signupModel.isSmsCodeVerified) {
      _signupIssue(context, AppLanguage.phoneNotVerified);
    } else {
      AppDialog.twoButtonDialog(context,
          height: DialogPopUpHeight.halfPlus,
          rightButtonMessage: AppLanguage.iAttest,
          rightButtonColor: AppColors.mainAccent,
          leftButtonColor: AppColors.mainAccent,
          leftButtonMessage: AppLanguage.review,
          message: AppLanguage.iAttestMessage,
          onLeftClick: () {}, onRightClick: () {
        setState(() {
          ++index;
        });
      });
    }
  }

  _signupIssue(BuildContext context, String errorMessage) {
    AppMethods.showToast(context, message: errorMessage);
    goToEmailPage();
  }

  _deleteUser() {
    final signupModel = SignupModel.of(context);
    if (user != null && !signupModel.isSmsCodeVerified) {
      user!.user!.delete();
      user = null;
    }
  }

  Future<void> _verifyEmailVerificationCode(BuildContext context) async {
    final signupModel = SignupModel.of(context);
    signupModel.wrongEmailCodeVerified = false;
    try {
      await FirebaseFunctions.instance
          .httpsCallable(AppConstants.verifyEmailOTP)
          .call(
        {
          AppConstants.emailUserId: userId,
          AppConstants.otp: signupModel.emailVerificationCode.trim()
        },
      ).then((value) async {
        signupModel.isEmailCodeVerified = true;
        signupModel.isEmailCodeSent = false;
        // await user!.user!.delete();
        AppMethods.showToast(context, message: AppLanguage.emailVerified);
      });
    } catch (e) {
      signupModel.wrongEmailCodeVerified = true;
    }
  }

  Future<void> _verifyPhoneVerificationCode(BuildContext context) async {
    final signupModel = SignupModel.of(context);
    signupModel.wrongSmsCodeVerified = false;
    try {
      _phoneCredential = PhoneAuthProvider.credential(
          verificationId: _verificationId,
          smsCode: signupModel.phoneVerificationCode.trim());
      user = await FirebaseAuth.instance.signInWithCredential(_phoneCredential);
      signupModel.isSmsCodeVerified = true;
      signupModel.isSmsCodeSent = false;
      mPhoneVerifyController.text = "";
      pinTextEditingController.text = signupModel.pin;
      AppMethods.showToast(context, message: AppLanguage.phoneNumberVerified);
    } catch (e) {
      signupModel.wrongSmsCodeVerified = true;
    }
  }

  _completeSignup(BuildContext context) async {
    final signupModel = SignupModel.of(context);
    final userId = user!.user!.uid;
    final emailCredential = EmailAuthProvider.credential(
        email: signupModel.email, password: signupModel.password);
    await user!.user!.linkWithCredential(emailCredential);
    initiateDatabase(userId, signupModel);
    setAppPreferences(userId, signupModel);
    InfoSeriesPopup.showWelcomDialog(signupModel.accountType, userId, context);
  }

  void setAppPreferences(userId, SignupModel signupModel) {
    AppPreferences.setUserId(userId);
    AppPreferences.setFirstName(signupModel.firstName);
    AppPreferences.setTitle(signupModel.title);
    AppPreferences.setMiddleInitial(signupModel.middleInitial);
    AppPreferences.setLastName(signupModel.lastName);
    AppPreferences.setPin(Bcryption.encrypt(signupModel.pin));
    AppPreferences.setAccountType(signupModel.accountType);
    AppPreferences.setBasedInUS(signupModel.basedInUS);
    AppPreferences.setBasedInCity(signupModel.basedInCity);
    AppPreferences.setBasedInStateRegion(signupModel.basedInStateRegion);
    if (signupModel.dateOfBirth != null)
      AppPreferences.setDateOfBirth(signupModel.dateOfBirth!);
    AppPreferences.setGender(signupModel.gender);
  }

  void initiateDatabase(userId, SignupModel signupModel) {
    final database = Database(userId: userId);

    if (!isConsumer) {
      database.uploadCredentials(signupModel.credentials.toMap());
      if ((signupModel.credentials.degrees?.length ?? 0) > 1 &&
              signupModel.credentials.degrees![1].fullText.isNotEmpty ||
          (signupModel.credentials.degrees?.length ?? 0) > 2 &&
              signupModel.credentials.degrees![2].fullText.isNotEmpty) {
        AppPreferences.setIsMaster(true);
      }
    }
    if (isBusiness) database.uploadLeaders(signupModel.leadersList);
    signupModel.dateJoinedMura = DateTime.now();
    final userInfo = signupModel.userInfo;
    userInfo.userId = userId;
    database.uploadUserInfo(userInfo.toMap());
    database.setUserPin(pin: signupModel.pin, userId: userId);
    database.uploadSignupGoals(List<Map<String, dynamic>>.from(
        signupModel.goals.map((Goal goal) => goal.toMap()).toList()));
    database.startChatWithMura();
  }
}
