import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/address_finder/pages/main_address_finder.dart';
import 'package:mura/screens/address_finder/widget/location_input.dart';
import 'package:mura/screens/sign_in/pin_login.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/screens/sign_up/widgets/intl_phone_number_input.dart';
import 'package:flutter/material.dart';
import 'package:mura/screens/sign_up/widgets/signup_input.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/controllers/navigation.dart';

class ProfileBasicInfo extends StatefulWidget {
  const ProfileBasicInfo({
    super.key,
    required this.userinfo,
  });
  final UserInfo userinfo;
  @override
  BasicInfoState createState() => BasicInfoState();
}

class BasicInfoState extends State<ProfileBasicInfo> {
  late bool isBusiness;
  late bool isInstitution;

  final regionTextEditingController = TextEditingController();
  final countryTextEditingController = TextEditingController();
  final cityTextEditingController = TextEditingController();
  final passTextEditingController = TextEditingController();
  final confirmPassTextEditingController = TextEditingController();
  final mVerifyController = TextEditingController();
  final pinTextEditingController = TextEditingController();
  FocusNode firstNameFocusNode = FocusNode();
  FocusNode lastNameFocusNode = FocusNode();
  FocusNode miFocusNode = FocusNode();
  Place? selectedPlace;
  String isoCode = "";
  String alpha2Code = "";
  String pin = "000000";
  String pass = "";
  String confirmPass = "";

  @override
  void initState() {
    super.initState();
    getUserInfo();
    firstNameFocusNode.addListener(() {
      setState(() {});
    });
    lastNameFocusNode.addListener(() {
      setState(() {});
    });
    miFocusNode.addListener(() {
      setState(() {});
    });

    passTextEditingController.addListener(() {
      setState(() => pass = passTextEditingController.text);
    });
  }

  void getUserInfo() async {
    selectedPlace = await PlaceApi.getLocationInfo(
        widget.userinfo.basedInPosition?.latitude ?? 0,
        widget.userinfo.basedInPosition?.longitude ?? 0);
    countryTextEditingController.text = selectedPlace?.country ?? "";
    regionTextEditingController.text = selectedPlace?.state ?? "";
    cityTextEditingController.text = selectedPlace?.city ?? "";
    isoCode = selectedPlace?.alpha2Code ?? "";
    alpha2Code = selectedPlace?.alpha2Code ?? "";
  }

  String? validateEmptiness(String value) =>
      value.trim().isNotEmpty ? null : AppLanguage.emptyEmailError;

  static bool isNumber(String string) {
    if (string.isEmpty) return false;

    final number = int.tryParse(string);
    if (number == null) return false;

    return true;
  }

  @override
  void dispose() {
    firstNameFocusNode.dispose();
    lastNameFocusNode.dispose();
    miFocusNode.dispose();
    passTextEditingController.dispose();
    regionTextEditingController.dispose();
    countryTextEditingController.dispose();
    cityTextEditingController.dispose();
    pinTextEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => fields;
  final bool isTapEnabled = false;

  Widget get fields {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      
      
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
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.transparent),
                    ),        
                    textAlign: TextAlign.start,
                    height: 34,
                    initText: widget.userinfo.firstName,
                    hintText: AppLanguage.firstName,
                    onChanged: (value) => widget.userinfo.firstName = value,
                    validation: (String value) {},
                    readOnly: true,)),
            Expanded(
                child: SignupInput(
                    focusNode: miFocusNode,
                    border: OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.white),
                        borderRadius: BorderRadius.all(Radius.zero)),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.transparent),
                    ),
                    textAlign: TextAlign.start,
                    height: 34,
                    initText: widget.userinfo.middleInitial,
                    hintText: AppLanguage.middleInitial,
                    onChanged: (value) => widget.userinfo.middleInitial = value,
                    validation: (String value) {},
                    readOnly: true)),
            Expanded(
                flex: 2,
                child: SignupInput(
                    focusNode: lastNameFocusNode,
                    border: OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.white),
                        borderRadius: BorderRadius.horizontal(
                            right: Radius.circular(Dimensions.CARD_ROUNDING))),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.transparent),
                    ),                          
                    textAlign: TextAlign.start,
                    height: 34,
                    initText: widget.userinfo.lastName,
                    hintText: AppLanguage.lastName,
                    onChanged: (value) => widget.userinfo.lastName = value,
                  validation: (String value) {},
                  readOnly: true,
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
                      style: TextStyle(fontSize: FontSize.small.fontSize))),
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
              onTap: isTapEnabled ? () {
                AppDialog.glassDialog(context,
                    fullScreen: true,
                    content: MainAddressFinder(
                      defaultPlace: selectedPlace,
                      clearLocation: () {},
                      isBasicInfo: true,
                      isSesh: false,
                      onChanged: (value) async {},
                      seshProgram: null,
                      onSubmit: (value) {},

                    ));
              } : null,
              border: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.white),
                  borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(Dimensions.CARD_ROUNDING))),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.transparent),),
              textAlign: TextAlign.start,
              height: 34,
              initText: widget.userinfo.email,
              hintText: AppLanguage.country,
              onChanged: (String text) {},
            )),
        Expanded(
            flex: 6,
            child: SignupInput(
              readOnly: true,
              controller: regionTextEditingController,
              onTap: isTapEnabled ? () {
                AppDialog.glassDialog(context,
                    fullScreen: true,
                    content: MainAddressFinder(
                      defaultPlace: selectedPlace,
                      clearLocation: () {},
                      isBasicInfo: true,
                      isSesh: false,
                      onChanged: (value) async {
                        selectedPlace = value;
                        countryTextEditingController.text = value.country;
                      },
                      seshProgram: null,
                      onSubmit: (value) {},
                    ));
              }: null,
              border: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.white),
                  borderRadius: BorderRadius.all(Radius.zero)),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.transparent),),
              textAlign: TextAlign.start,
              height: 34,
              initText: widget.userinfo.basedInStateRegion,
              hintText: AppLanguage.stateRegion,
              onChanged: (String text) {},
            )),
        Expanded(
            flex: 6,
            child: SignupInput(
              readOnly: true,
              controller: cityTextEditingController,
              onTap: isTapEnabled ? () {
                AppDialog.glassDialog(context,
                    fullScreen: true,
                    content: MainAddressFinder(
                      clearLocation: () {},
                      isBasicInfo: true,
                      isSesh: false,
                      onChanged: (value) async {},
                      defaultPlace: selectedPlace,
                      seshProgram: null,
                      onSubmit: (value) {},
                    ));
              }: null,
              border: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.white),
                  borderRadius: BorderRadius.horizontal(
                      right: Radius.circular(Dimensions.CARD_ROUNDING))),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.transparent),),
              textAlign: TextAlign.start,
              height: 34,
              initText: widget.userinfo.basedInCity,
              hintText: AppLanguage.city,
              onChanged: (String value) => widget.userinfo.basedInCity = value,
            )),
      ]),
      Space(
        spacing: Spacing.small,
      ),
      Column(children: [
        SignupInput(
          onSubmit: (value) {},
          border: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.white),
              borderRadius:
                  BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING))),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: AppColors.transparent),),
          textAlign: TextAlign.start,
          height: 34,
          initText: widget.userinfo.email,
          hintText: AppLanguage.email,
          onChanged: (value) {},
          isEmail: true,
          keyboardType: TextInputType.emailAddress,
          validationIcon: true,
          readOnly: true,
        ),
        Space(
          spacing: Spacing.small,
        ),
        Column(
          children: [
            Row(children: [
              Expanded(
                  flex: 2,
                  child: IntlPhoneNumberInput(
                      checkMarkCallBack: () {
                        setState(() {});
                      },
                      onSubmit: (value) {},
                      alpha2Code: alpha2Code,
                      isoCode: isoCode,
                      onTap: () {
                        if (widget.userinfo.basedInCity.isNotEmpty ||
                            widget.userinfo.basedInStateRegion.isNotEmpty) {
                          AppMethods.showToast(context,
                              message: AppLanguage.areaCodeDisabled);
                        }
                      },
                      onSelected: () {
                        setState(() {});
                      },
                      isDisabled: true,
                      validationIcon: true,
                      textAlign: TextAlign.start,
                      border: OutlineInputBorder(
                          borderSide: BorderSide(color: AppColors.white),
                          borderRadius: BorderRadius.all(
                              Radius.circular(Dimensions.CARD_ROUNDING))),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.transparent),),
                      contentPadding: EdgeInsets.zero,
                      height: 34,
                      phone: widget.userinfo.phoneNumberInfo?.phoneNumber ?? "",
                      hintText: AppLanguage.phoneNo,
                      readOnly: true,
                      onChanged: (value) {
                        setState(() {});
                      },
                      keyboardType: TextInputType.number)),
              Space(spacing: Spacing.xsmall),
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
                    useSafeArea: false,
                    content: PinLoginContent(
                      onPinFailure: () {
                        pinTextEditingController.text = "";
                      },
                      signUpCompleted: (value) {
                        pinTextEditingController.text = value;
                        _updateUserPin(value);
                      },
                      signUp: true,
                      userPinEncrypted: "",
                      userid: "",
                    ),
                  );
                },
                controller: pinTextEditingController,
                validationIcon: true,
                contentPadding: EdgeInsets.zero,
                height: 34,
                hintText: AppLanguage.pin,
                validated: pin.length == 6,
                onChanged: (value) {},
                validation: (String value) {
                  final emptiness = validateEmptiness(value);
                  if (emptiness != null) return AppLanguage.emptyPinError;
                  return isNumber(value)
                      ? value.length == 6
                          ? null
                          : AppLanguage.sixDigitsError
                      : AppLanguage.notNumError;
                },
                keyboardType: TextInputType.number,
                obscureText: true,
              )),
            ]),
          ],
        ),
        Space(
          spacing: Spacing.small,
        ),
      ]),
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
              initText: pass,
              hintText: AppLanguage.password,
              onChanged: (value) {},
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
              validated: pass == confirmPass,
              validation: (String value) {
                if (value != pass) {
                  return AppLanguage.confirmPasswordError;
                }
                return null;
              },
              initText: confirmPass,
              hintText: AppLanguage.reEnterPass,
              onChanged: (value) {},
              validationIcon: true,
              onFieldSubmitted: (value) {
                if (value != pass) {
                  return;
                }
                _updatePassword(value);
              },
            ),
          )
        ],
      ),
      Space(
        spacing: Spacing.small,
      ),
    ]);
  }

  Future<void> _updateUserPin (String newPin) async {
    final Database database = Database();

    await database.setUserPin(pin: newPin, userId: widget.userinfo.userId);

    AppMethods.showToast(context, message: AppLanguage.pinUpdateSuccess);

    await Future.delayed(Duration(seconds: 2));
    UserAuthentication.signOut();
    Navigation.goToSignIn(context, makeFirst: true);
  }

  Future<void> _updatePassword(String newPassword) async {
    await UserAuthentication.updateUserPassword(newPassword).then((updateResult) {
      AppMethods.showToast(context, message: updateResult as String);
    });
  
    await Future.delayed(Duration(seconds: 2));
    UserAuthentication.signOut();
    Navigation.goToSignIn(context, makeFirst: true);
  }
}
