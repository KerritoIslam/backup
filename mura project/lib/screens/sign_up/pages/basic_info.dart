import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/screens/address_finder/pages/main_address_finder.dart';
import 'package:mura/screens/address_finder/widget/location_input.dart';
import 'package:mura/screens/sign_in/pin_login.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/widgets/date_chooser.dart';
import 'package:mura/widgets/location_chooser.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/screens/sign_up/widgets/intl_phone_number_input.dart';
import 'package:mura/screens/sign_up/widgets/signup_template.dart';
import 'package:flutter/material.dart';
import 'package:mura/screens/sign_up/widgets/signup_input.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:country_codes/country_codes.dart';

class BasicInfo extends StatefulWidget {
  const BasicInfo(
      {Key? key,
      required this.sendEmailVerificationCode,
      required this.sendSMSVerificationCode,
      required this.verifyPhoneVerificationCode,
      required this.verifyEmailVerificationCode,
      required this.emailTextEditingController,
      required this.phoneTextEditingController,
      required this.pinTextEditingController,
      required this.mPhoneVerifyController})
      : super(key: key);
  final TextEditingController emailTextEditingController;
  final TextEditingController phoneTextEditingController;
  final TextEditingController pinTextEditingController;
  final TextEditingController mPhoneVerifyController;
  final Function(SignupModel signupModel) sendEmailVerificationCode;
  final Function(SignupModel signupModel, BuildContext context)
      sendSMSVerificationCode;
  final Function(
    BuildContext context,
  ) verifyPhoneVerificationCode;
  final Function(
    BuildContext context,
  ) verifyEmailVerificationCode;
  @override
  _BasicInfoState createState() => _BasicInfoState();
}

class _BasicInfoState extends State<BasicInfo> {
  late SignupModel signupModel;
  late bool isBusiness;
  late bool isInstitution;

  final regionTextEditingController = TextEditingController();
  final countryTextEditingController = TextEditingController();
  final cityTextEditingController = TextEditingController();
  final passTextEditingController = TextEditingController();
  final mVerifyController = TextEditingController();

  FocusNode firstNameFocusNode = FocusNode();
  FocusNode lastNameFocusNode = FocusNode();
  FocusNode miFocusNode = FocusNode();
  Place? selectedPlace;
  String alpha2Code = "";
  String alpha3Code = "";
  @override
  void dispose() {
    firstNameFocusNode.dispose();
    lastNameFocusNode.dispose();
    miFocusNode.dispose();
    passTextEditingController.dispose();
    regionTextEditingController.dispose();
    countryTextEditingController.dispose();
    cityTextEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);
    if (signupModel.subType.contains(AppConstants.companyBusiness) ||
        signupModel.subType.contains(AppConstants.organizationBusiness)) {
      signupModel.topLogoFlex = SignupFlex.small;
    } else
      signupModel.topLogoFlex = SignupFlex.xsmall;
    signupModel.mainInputFlex = SignupFlex.large;
    isBusiness = signupModel.accountType == AppConstants.business;
    isInstitution =
        signupModel.subType.contains(AppConstants.institutionBusiness);
    return SignupTemplate(
      showTitle: false,
      title: AppLanguage.basicInfoTitle,
      content: [
        Expanded(
            child: SingleChildScrollView(
                child: Column(children: [
          isBusiness ? businessFields : nonBusinessFields
        ])))
      ],
    );
  }

  Widget get businessFields {
    return Column(children: [
      SignupInput(
        initText: signupModel.businessName,
        hintText: "${AppLanguage.nameOf} ${signupModel.subTypeString}",
        onChanged: (value) => signupModel.businessName = value,
        validation: (String value) => SignupModel.validateEmptiness(value),
      ),
      Space(),
      if (isInstitution)
        Column(
          children: [
            SignupInput(
              initText: signupModel.abbreviatedName,
              hintText: AppLanguage.abbreviatedName,
              onChanged: (value) => signupModel.abbreviatedName = value,
              validation: (String value) =>
                  SignupModel.validateEmptiness(value),
            ),
            Space(),
            SignupInput(
              initText: signupModel.subName,
              hintText: AppLanguage.subName,
              onChanged: (value) => signupModel.subName = value,
              validation: (String value) =>
                  SignupModel.validateEmptiness(value),
            ),
          ],
        ),
      if (!signupModel.subType.contains(AppConstants.institutionBusiness))
        SignupInput(
          initText: signupModel.slogan,
          hintText: "${signupModel.subTypeString} ${AppLanguage.slogan}",
          onChanged: (value) => signupModel.slogan = value,
          validation: (String value) => SignupModel.validateEmptiness(value),
        ),
      Space(),
      Container(
          height: MediaQuery.of(context).size.height * .07,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.feintDark),
            borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
            color: AppColors.white,
          ),
          child: Center(
              child: LocationChooser(
                  citiesOnly: false,
                  onSelected: (Map<String, dynamic> list) {
                    signupModel.basedInPosition = list[AppConstants.location];
                    if (list[AppConstants.address] != null)
                      signupModel.officeAddress = list[AppConstants.address];
                    if (list[AppConstants.basedInCity] != null)
                      signupModel.basedInCity = list[AppConstants.basedInCity];
                    if (list[AppConstants.basedInStateRegion] != null)
                      signupModel.basedInStateRegion =
                          list[AppConstants.basedInStateRegion];
                  },
                  address: signupModel.officeAddress.isNotEmpty
                      ? signupModel.officeAddress
                      : AppLanguage.mainOfficeAddress,
                  color: FontColor.feint,
                  position: signupModel.basedInPosition,
                  fontSize: FontSize.normal,
                  fontWeight: FontWeight.normal))),
      Space(),
      Row(
        children: [
          Expanded(
              child: Container(
                  height: MediaQuery.of(context).size.height * .05,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.feintDark),
                    borderRadius:
                        BorderRadius.circular(Dimensions.CARD_ROUNDING),
                    color: AppColors.glassColor,
                  ),
                  child: Center(
                      child: TextDisplay(
                    text: signupModel.basedInCity.isEmpty
                        ? AppLanguage.city
                        : signupModel.basedInCity,
                    fontColor: FontColor.primary,
                  )))),
          Space(
            spacing: Spacing.small,
          ),
          Expanded(
              child: Container(
                  height: MediaQuery.of(context).size.height * .05,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.feintDark),
                    borderRadius:
                        BorderRadius.circular(Dimensions.CARD_ROUNDING),
                    color: AppColors.glassColor,
                  ),
                  child: Center(
                      child: TextDisplay(
                    text: signupModel.basedInStateRegion.isEmpty
                        ? AppLanguage.stateRegion
                        : signupModel.basedInStateRegion,
                    fontColor: FontColor.primary,
                  )))),
        ],
      ),
      Space(),
      IntlPhoneNumberInput(
          phone: signupModel.phone,
          countryCode: signupModel.countryCode,
          isoCode: signupModel.isoCode,
          hintText: AppLanguage.officePhone,
          onChanged: (PhoneNumber value) => {
                signupModel.phone = value.phoneNumber!
                    .replaceFirst(value.dialCode as String, ""),
                signupModel.countryCode = value.dialCode as String,
                signupModel.isoCode = value.isoCode as String,
              },
          validation: (String value) => SignupModel.validatePhone(signupModel.countryCode,value),
          keyboardType: TextInputType.number),
      Space(),
      SignupInput(
          initText: signupModel.email,
          hintText: AppLanguage.email,
          onChanged: (value) => signupModel.email = value,
          validation: (String value) => SignupModel.validateEmail(value),
          onTap: () => AppDialog.messageDialog(context,
              message: AppLanguage.useAGeneralEmail))
    ]);
  }

  Widget get nonBusinessFields {
    return Column(children: [
      Column(
        children: [
          Row(children: [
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
                  initText: signupModel.firstName,
                  hintText: AppLanguage.firstName,
                  onChanged: (value) => signupModel.firstName = value,
                  validation: (String value) =>
                      SignupModel.validateEmptiness(value),
                )),
            Expanded(
                child: SignupInput(
              focusNode: miFocusNode,
              border: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.white),
                  borderRadius: BorderRadius.all(Radius.zero)),
              textAlign: TextAlign.start,
              height: 34,
              initText: signupModel.middleInitial,
              hintText: AppLanguage.middleInitial,
              onChanged: (value) => signupModel.middleInitial = value,
              validation: (String value) =>
                  signupModel.validateMiddleInitial(value),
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
                  initText: signupModel.lastName,
                  hintText: AppLanguage.lastName,
                  onChanged: (value) => signupModel.lastName = value,
                  validation: (String value) =>
                      SignupModel.validateEmptiness(value),
                )),
          ]),
          if (firstNameFocusNode.hasFocus ||
              miFocusNode.hasFocus ||
              lastNameFocusNode.hasFocus)
            Row(children: [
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
                      style: TextStyle(fontSize: FontSize.smaller.fontSize))),
            ]),
        ],
      ),
      Space(
        spacing: Spacing.small,
      ),
      Row(children: [
        Expanded(
            flex: 5,
            child: SignupInput(
              readOnly: true,
              controller: countryTextEditingController,
              onTap: () {
                //Navigation.goToAddressFinder(context,isSesh: false,onChanged:(value){} ,onSubmit: (value){},seshProgram: null,clearLocation: (){},isBasicInfo: true);
                AppDialog.glassDialog(context,
                    fullScreen: true,
                    content: MainAddressFinder(
                      defaultPlace: selectedPlace,
                      clearLocation: () {
                        countryTextEditingController.text = "";
                        regionTextEditingController.text = "";
                        cityTextEditingController.text = "";
                        signupModel.basedInCity = "";
                        signupModel.basedInStateRegion = "";
                        signupModel.countryCode = "";
                      },
                      isBasicInfo: true,
                      isSesh: false,
                      onChanged: (value) async {
                        selectedPlace = value;
                        countryTextEditingController.text = value.country;
                        regionTextEditingController.text = value.state;
                        cityTextEditingController.text = value.city;
                        signupModel.basedInCity = value.city;
                        signupModel.basedInPosition = value.location;
                        signupModel.basedInStateRegion = value.state;
                        await CountryCodes.init();
                        final CountryDetails details =
                            CountryCodes.detailsFromAlpha2(value.alpha2Code);
                        signupModel.countryCode = details.dialCode!;
                        alpha2Code = value.alpha2Code;
                        setState(() {});
                      },
                      seshProgram: null,
                      onSubmit: (value) {},
                    ));
              },
              border: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.white),
                  borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(Dimensions.CARD_ROUNDING))),
              textAlign: TextAlign.start,
              height: 34,
              initText: signupModel.email,
              hintText: AppLanguage.country,
              onChanged: (String text) {},
            )),
        Expanded(
            flex: 6,
            child: SignupInput(
              readOnly: true,
              controller: regionTextEditingController,
              onTap: () {
                AppDialog.glassDialog(context,
                    fullScreen: true,
                    content: MainAddressFinder(
                      defaultPlace: selectedPlace,
                      clearLocation: () {
                        countryTextEditingController.text = "";
                        regionTextEditingController.text = "";
                        cityTextEditingController.text = "";
                        signupModel.basedInCity = "";
                        signupModel.basedInStateRegion = "";
                        signupModel.countryCode = "";
                      },
                      isBasicInfo: true,
                      isSesh: false,
                      onChanged: (value) async {
                        selectedPlace = value;
                        countryTextEditingController.text = value.country;
                        regionTextEditingController.text = value.state;
                        cityTextEditingController.text = value.city;
                        signupModel.basedInCity = value.city;
                        signupModel.basedInStateRegion = value.state;
                        signupModel.basedInPosition = value.location;
                        await CountryCodes.init();
                        final CountryDetails details =
                            CountryCodes.detailsFromAlpha2(value.alpha2Code);
                        signupModel.countryCode = details.dialCode!;
                        alpha2Code = value.alpha2Code;
                        setState(() {});
                      },
                      seshProgram: null,
                      onSubmit: (value) {},
                    ));
              },
              border: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.white),
                  borderRadius: BorderRadius.all(Radius.zero)),
              textAlign: TextAlign.start,
              height: 34,
              initText: signupModel.basedInStateRegion,
              hintText: AppLanguage.stateRegion,
              onChanged: (String text) {},
            )),
        Expanded(
            flex: 6,
            child: SignupInput(
              readOnly: true,
              controller: cityTextEditingController,
              onTap: () {
                AppDialog.glassDialog(context,
                    fullScreen: true,
                    content: MainAddressFinder(
                      clearLocation: () {
                        countryTextEditingController.text = "";
                        regionTextEditingController.text = "";
                        cityTextEditingController.text = "";
                        signupModel.basedInCity = "";
                        signupModel.basedInStateRegion = "";
                        signupModel.countryCode = "";
                      },
                      isBasicInfo: true,
                      isSesh: false,
                      onChanged: (value) async {
                        selectedPlace = value;
                        countryTextEditingController.text = value.country;
                        regionTextEditingController.text = value.state;
                        cityTextEditingController.text = value.city;
                        signupModel.basedInCity = value.city;
                        signupModel.basedInStateRegion = value.state;
                        signupModel.basedInPosition = value.location;
                        await CountryCodes.init();
                        final CountryDetails details =
                            CountryCodes.detailsFromAlpha2(value.alpha2Code);
                        signupModel.countryCode = details.dialCode!;
                        alpha2Code = value.alpha2Code;
                        setState(() {});
                      },
                      defaultPlace: selectedPlace,
                      seshProgram: null,
                      onSubmit: (value) {},
                    ));
              },
              border: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.white),
                  borderRadius: BorderRadius.horizontal(
                      right: Radius.circular(Dimensions.CARD_ROUNDING))),
              textAlign: TextAlign.start,
              height: 34,
              initText: signupModel.basedInCity,
              hintText: AppLanguage.city,
              onChanged: (String value) => signupModel.basedInCity = value,
            )),
      ]),
      Space(
        spacing: Spacing.small,
      ),
      Column(
        children: [
          Row(children: [
            Expanded(
                flex: 4,
                child: Opacity(
                  opacity: signupModel.isEmailCodeVerified
                      ? AppConstants.disabledOpacity
                      : 1,
                  child: SignupInput(
                    loading: signupModel.sendingEmail,
                    controller: widget.emailTextEditingController,
                    checkMarkCallBack: () {
                      if (signupModel.isEmailCodeVerified) {
                        AppMethods.showToast(context,
                            message: AppLanguage.emailVerified);
                      } else {
                        AppMethods.showToast(context,
                            message: AppLanguage.enterEmailForVerification);
                      }
                    },
                    validated: signupModel.isEmailCodeVerified,
                    readOnly: signupModel.isEmailCodeVerified,
                    onSubmit: (value) {
                      _sendEmailValidation();
                    },
                    border: OutlineInputBorder(
                        borderSide: BorderSide(
                            color: signupModel.submited ||
                                    (signupModel
                                        .emailValidationError.isNotEmpty)
                                ? AppColors.red
                                : AppColors.white),
                        borderRadius: BorderRadius.all(
                            Radius.circular(Dimensions.CARD_ROUNDING))),
                    textAlign: TextAlign.start,
                    height: 34,
                    initText: signupModel.email,
                    hintText: AppLanguage.email,
                    onChanged: (value) {
                      bool isTyping = value.length > signupModel.email.length;
                      signupModel.email = value;
                      signupModel.emailAlreadyInUser = false;
                      if (!isTyping) {
                        signupModel.isEmailCodeSent = false;
                        signupModel.wrongEmailCodeVerified = false;
                      } else {
                        signupModel.isEmailCodeSent = true;
                      }
                    },
                    isEmail: true,
                    keyboardType: TextInputType.emailAddress,
                    validation: (String value) =>
                        SignupModel.validateEmail(value),
                    validationIcon: true,
                  ),
                )),
            Space(
              spacing: Spacing.xsmall,
            ),
            if (!signupModel.isEmailCodeSent)
              Expanded(
                  child: SizedBox(
                height: 34,
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.white,
                    focusedBorder: OutlineInputBorder(
                      borderSide:
                          BorderSide(color: AppColors.mainAccent, width: 1),
                      borderRadius: BorderRadius.all(
                          Radius.circular(Dimensions.CARD_ROUNDING)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide:
                          BorderSide(color: AppColors.transparent, width: 0),
                      borderRadius: BorderRadius.all(
                          Radius.circular(Dimensions.CARD_ROUNDING)),
                    ),
                    border: OutlineInputBorder(
                      borderSide:
                          BorderSide(color: AppColors.transparent, width: 0),
                      borderRadius: BorderRadius.all(
                          Radius.circular(Dimensions.CARD_ROUNDING)),
                    ),
                    contentPadding: EdgeInsets.zero,
                  ),
                  hint: Align(
                    alignment: Alignment.center,
                    child: Text(
                      AppLanguage.gender,
                      style: TextStyle(
                          fontSize: FontSize.normal.fontSize,
                          color: FontColor.hintText.color),
                    ),
                  ),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      signupModel.gender = newValue.trim().toLowerCase();
                    }
                  },
                  items: <String>['M', 'F']
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(value),
                      ),
                    );
                  }).toList(),
                  validator: (String? value) =>
                      signupModel.validateSex(value ?? ''),
                  icon: Container(), // Remove dropdown icon
                  isExpanded:
                      true, // Make the dropdown expand to fill its parent, helping center the text
                  dropdownColor: Colors.white,
                ),
              )),
            if (!signupModel.isEmailCodeSent)
              Space(
                spacing: Spacing.xsmall,
              ),
            if (!signupModel.isEmailCodeSent)
              Expanded(
                  child: TappableContainer(
                      height: 34,
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(Dimensions.CARD_ROUNDING),
                        border: Border.all(color: AppColors.white, width: 1),
                        color: AppColors.textField,
                      ),
                      child: Align(
                          alignment: Alignment.center,
                          child: DateChooser(
                              fontColor: FontColor.hintText,
                              yearsBefore: AppConstants.maximumAge.toInt(),
                              yearsAfter: -1 * AppConstants.minimumAge.toInt(),
                              fontWeight: FontWeight.normal,
                              fontSize: FontSize.normal,
                              textAlign: TextAlign.center,
                              textOverride: signupModel.age.isNotEmpty
                                  ? signupModel.age
                                  : AppLanguage.age,
                              onSelected: (DateTime date) =>
                                  signupModel.dateOfBirth = date)))),
            if (signupModel.isEmailCodeSent)
              Expanded(
                  flex: 2,
                  child: SignupInput(
                    isGlassContainer: true,
                    onSubmit: (value) {
                      if (value.length > 4) {
                        widget.verifyEmailVerificationCode(context);
                      }
                    },
                    controller: mVerifyController,
                    border: OutlineInputBorder(
                        borderSide:
                            BorderSide(color: AppColors.transparent, width: 0),
                        borderRadius: BorderRadius.all(
                            Radius.circular(Dimensions.CARD_ROUNDING))),
                    contentPadding: EdgeInsets.zero,
                    height: 34,
                    hintText: AppLanguage.mVerify,
                    onTap: () {
                      if (mVerifyController.text.isEmpty) {
                        mVerifyController.text = "M-";
                      }
                    },
                    onChanged: (value) {
                      if (!value.startsWith('M-')) {
                        final correctedValue =
                            'M-${value.replaceAll('M-', '')}';
                        mVerifyController.value = TextEditingValue(
                          text: correctedValue,
                          // Keep the cursor at the end of the input
                          selection: TextSelection.collapsed(
                              offset: correctedValue.length),
                        );
                      }
                      signupModel.emailVerificationCode = value;
                    },
                    keyboardType: TextInputType.number,
                  )),
          ]),
          if (signupModel.wrongEmailCodeVerified ||
              signupModel.emailAlreadyInUser ||
              signupModel.emailValidationError.isNotEmpty)
            Row(children: [
              Expanded(
                  flex: 4,
                  child: signupModel.emailValidationError.isNotEmpty ||
                          signupModel.emailAlreadyInUser
                      ? Text(
                          signupModel.emailValidationError.isNotEmpty
                              ? signupModel.emailValidationError
                              : AppLanguage.alreadyInUseEmailError,
                          textAlign: TextAlign.start,
                          style: TextStyle(
                              fontSize: FontSize.smaller.fontSize,
                              color: AppColors.red))
                      : SizedBox.shrink()),
              Space(
                spacing: Spacing.xsmall,
              ),
              if (signupModel.wrongEmailCodeVerified)
                Expanded(
                    flex: 2,
                    child: Text(AppLanguage.incorrectCode,
                        textAlign: TextAlign.start,
                        style: TextStyle(
                            fontSize: FontSize.smaller.fontSize,
                            color: AppColors.red))),
            ]),
        ],
      ),
      Space(
        spacing: Spacing.small,
      ),
      Column(
        children: [
          Row(children: [
            Expanded(
                flex: 2,
                child: Opacity(
                  opacity: signupModel.isSmsCodeVerified
                      ? AppConstants.disabledOpacity
                      : 1,
                  child: IntlPhoneNumberInput(
                      loading: signupModel.sendingSms,
                      validated: signupModel.isSmsCodeVerified,
                      checkMarkCallBack: () {
                        if (signupModel.isSmsCodeVerified) {
                          AppMethods.showToast(context,
                              message: AppLanguage.phoneVerified);
                        } else {
                          AppMethods.showToast(context,
                              message: AppLanguage.enterPhoneForVerification);
                        }
                      },
                      onSubmit: (value) {
                        if (SignupModel.validatePhone(signupModel.countryCode,signupModel.phone) ==
                            null) {
                          widget.sendSMSVerificationCode(signupModel, context);
                        }
                      },
                      alpha2Code: alpha2Code,
                      readOnly: signupModel.isSmsCodeVerified,
                      isDisabled: signupModel.isSmsCodeVerified ||
                          signupModel.basedInCity.isNotEmpty ||
                          signupModel.basedInStateRegion.isNotEmpty,
                      controller: widget.phoneTextEditingController,
                      onTap: () {
                        if (signupModel.basedInCity.isNotEmpty ||
                            signupModel.basedInStateRegion.isNotEmpty) {
                          AppMethods.showToast(context,
                              message: AppLanguage.areaCodeDisabled);
                        }
                      },
                      onSelected: () {},
                      validationIcon: true,
                      textAlign: TextAlign.start,
                      border: OutlineInputBorder(
                          borderSide: BorderSide(
                              color: signupModel.submited ||
                                      (signupModel
                                          .phoneValidationError.isNotEmpty)
                                  ? AppColors.red
                                  : AppColors.white),
                          borderRadius: BorderRadius.all(
                              Radius.circular(Dimensions.CARD_ROUNDING))),
                      contentPadding: EdgeInsets.zero,
                      height: 34,
                      phone: signupModel.phone,
                      countryCode: signupModel.countryCode,
                      isoCode: signupModel.isoCode,
                      hintText: AppLanguage.phoneNo,
                      onChanged: (PhoneNumber value) {
                        signupModel.phoneAlreadyInUse = false;
                        bool isTyping = value.phoneNumber!
                                .replaceFirst(value.dialCode as String, "")
                                .length >
                            signupModel.phone.length;
                        signupModel.phone = value.phoneNumber!
                            .replaceFirst(value.dialCode as String, "");
                        signupModel.countryCode = value.dialCode as String;
                        signupModel.isoCode = value.isoCode as String;
                        if (!isTyping) {
                          widget.pinTextEditingController.text =
                              signupModel.pin;
                          signupModel.isSmsCodeSent = false;
                          signupModel.wrongSmsCodeVerified = false;
                        } else {
                          widget.pinTextEditingController.text = "";
                          signupModel.isSmsCodeSent = true;
                        }
                      },
                      validation: (String value) =>
                          SignupModel.validatePhone(signupModel.countryCode,value),
                      keyboardType: TextInputType.number),
                )),
            Space(spacing: Spacing.xsmall),
            if (!signupModel.isSmsCodeSent)
              Expanded(
                  child: SignupInput(
                readOnly: true,
                border: OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.white),
                    borderRadius: BorderRadius.all(
                        Radius.circular(Dimensions.CARD_ROUNDING))),
                onTap: () {
                  AppDialog.glassDialog(
                    context,
                    fullScreen: true,
                    content: PinLoginContent(
                      onPinFailure: () {
                        widget.pinTextEditingController.text = "";
                      },
                      signUpCompleted: (value) {
                        widget.pinTextEditingController.text = value;
                        signupModel.pin = value;
                      },
                      signUp: true,
                      userPinEncrypted: "",
                      userid: "",
                    ),
                  );
                },
                controller: widget.pinTextEditingController,
                validationIcon: true,
                contentPadding: EdgeInsets.zero,
                height: 34,
                initText: signupModel.pin,
                hintText: AppLanguage.pin,
                onChanged: (value) => signupModel.pin = value,
                validation: (String value) {
                  return signupModel.validatePin(value);
                },
                keyboardType: TextInputType.number,
                obscureText: true,
              )),
            if (signupModel.isSmsCodeSent)
              Expanded(
                  child: SignupInput(
                initText: "M-",
                isGlassContainer: true,
                onSubmit: (value) {
                  if (signupModel.phoneVerificationCode.length > 4) {
                    widget.verifyPhoneVerificationCode(context);
                  }
                },
                isEnabled: true,
                controller: widget.mPhoneVerifyController,
                border: OutlineInputBorder(
                    borderSide:
                        BorderSide(color: AppColors.transparent, width: 0),
                    borderRadius: BorderRadius.all(
                        Radius.circular(Dimensions.CARD_ROUNDING))),
                contentPadding: EdgeInsets.zero,
                height: 34,
                hintText: AppLanguage.mVerify,
                onTap: () {
                  if (widget.mPhoneVerifyController.text.isEmpty) {
                    widget.mPhoneVerifyController.text = "M-";
                  }
                },
                onChanged: (value) {
                  if (!value.startsWith('M-')) {
                    final correctedValue = 'M-${value.replaceAll('M-', '')}';
                    widget.mPhoneVerifyController.value = TextEditingValue(
                      text: correctedValue,
                      // Keep the cursor at the end of the input
                      selection: TextSelection.collapsed(
                          offset: correctedValue.length),
                    );
                  }
                  signupModel.phoneVerificationCode = value;
                },
                keyboardType: TextInputType.number,
              )),
          ]),
          if (signupModel.wrongSmsCodeVerified ||
              signupModel.phoneValidationError.isNotEmpty)
            Row(children: [
              Expanded(
                  flex: 2,
                  child: signupModel.phoneAlreadyInUse ||
                          signupModel.phoneValidationError.isNotEmpty
                      ? Text(
                          signupModel.phoneValidationError.isNotEmpty
                              ? signupModel.phoneValidationError
                              : AppLanguage.alreadyInUsePhoneError,
                          textAlign: TextAlign.start,
                          style: TextStyle(
                              fontSize: FontSize.smaller.fontSize,
                              color: AppColors.red))
                      : SizedBox.shrink()),
              Space(
                spacing: Spacing.xsmall,
              ),
              if (signupModel.wrongSmsCodeVerified)
                Expanded(
                    child: Text(AppLanguage.incorrectCode,
                        textAlign: TextAlign.start,
                        style: TextStyle(
                            fontSize: FontSize.smaller.fontSize,
                            color: AppColors.red))),
            ]),
        ],
      ),
      Space(
        spacing: Spacing.small,
      ),
      Row(
        children: [
          Expanded(
            child: SignupInput(
              controller: passTextEditingController,
              border: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.white),
                  borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(Dimensions.CARD_ROUNDING))),
              textAlign: TextAlign.start,
              height: 34,
              initText: signupModel.password,
              hintText: AppLanguage.password,
              onChanged: (value) => signupModel.password = value,
              validation: (String value) => signupModel.validatePassword(value),
              obscureText: true,
            ),
          ),
          Expanded(
            child: SignupInput(
              borderRadius: BorderRadius.horizontal(
                  right: Radius.circular(Dimensions.CARD_ROUNDING)),
              readOnly: passTextEditingController.text.isEmpty,
              border: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.white),
                  borderRadius: BorderRadius.horizontal(
                      right: Radius.circular(Dimensions.CARD_ROUNDING))),
              textAlign: TextAlign.start,
              height: 34,
              initText: signupModel.confirmPassword,
              hintText: AppLanguage.reEnterPass,
              onChanged: (value) => signupModel.confirmPassword = value,
              validation: (String value) => value.isEmpty ||
                      signupModel.confirmPassword != signupModel.password
                  ? AppLanguage.passwordDoesNotMatch
                  : null,
              validationIcon: true,
              obscureText: true,
            ),
          )
        ],
      ),
    ]);
  }

  void _sendEmailValidation() {
    widget.sendEmailVerificationCode(signupModel);
  }
}
