import 'dart:io';

import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/storage.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/user_invites.dart';
import 'package:mura/screens/sign_up/widgets/intl_phone_number_input.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';
import 'package:mura/widgets/program_dialog_content/widgets/deet_fields/widgets/border_labelled_box.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:shimmer/shimmer.dart';

class MotivatorbelieverInvitePU extends StatefulWidget {
  const MotivatorbelieverInvitePU(
    {super.key,
    this.isConfirm = false,
    required this.isbeliever,
    required this.currentUserInfo,
    this.alpha2Code,
    this.onConfirm});

  final bool isConfirm;
  final bool isbeliever;
  final String? alpha2Code;
  final UserInfo currentUserInfo;
  final Function(String relation)? onConfirm;

  @override
  State<MotivatorbelieverInvitePU> createState() =>
      _MotivatorbelieverInvitePUState();
}

class _MotivatorbelieverInvitePUState extends State<MotivatorbelieverInvitePU> {
  late final TextEditingController _firstNameController;

  late final TextEditingController _relationshipController;
  late final TextEditingController _emailController;
  late final TextEditingController _notesController;

  late final UserInvite _userInvite;
  bool _isLoading = false;
  String _isoCode = "";
  bool _importByEmail = true;

  @override
  void initState() {
    _firstNameController = TextEditingController();
    _relationshipController = TextEditingController();
    _emailController = TextEditingController();
    _notesController = TextEditingController();
    _relationshipController.text = AppConstants.defaultRelation;
    _notesController.text = AppConstants.defaultNote;

    _userInvite = UserInvite(
      authorFirstName: widget.currentUserInfo.firstName,
      authorLastName: widget.currentUserInfo.lastName,
      authorId: widget.currentUserInfo.userId,
      createdOn: TimeStamp.now(),
      isMotivator: !widget.isbeliever);

    super.initState();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _relationshipController.dispose();
    _emailController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header,
            Space(),
            _relationshipRow,
            if (!widget.isConfirm)
              Space(
                spacing: Spacing.small,
              ),
            if (!widget.isConfirm) _thePersonRow,
            Space(
              spacing: Spacing.normal,
            ),
            _inviteConfirmButton(context),
          ],
        ),
      ),
    );
  }

  Widget get _toggleButton => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _importByEmail = false;
              });
            },
            child: Text(
              AppLanguage.sms,
              style: TextStyle(
                color: _importByEmail ? Colors.black : Colors.blue,
              ),
            ),
          ),
          Space(
            spacing: Spacing.normal
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _importByEmail = true;
              });
            },
            child: Text(
              AppLanguage.email,
              style: TextStyle(
                color: _importByEmail ? Colors.blue : Colors.black,
              ),
            ),
          ),
        ],
      );

  Widget get _header => Center(
        child: TextDisplay(
          text: widget.isConfirm
              ? (widget.isbeliever
                  ? AppLanguage.confirmYourNewbeliever
                  : AppLanguage.confirmYourNewMotivator)
              : AppLanguage.newInvite,
          fontSize: FontSize.xlarge,
          fontColor: FontColor.deepBlue,
          fontWeight: FontWeight.bold,
          textAlign: TextAlign.center,
        ),
      );

  Widget get _thePersonRow {
    return Stack(
      children: [BorderLabelledBox(
        title: AppLanguage.thePerson,
        child: Column(
          children: [
            Row(
          children: [
            Expanded(
              flex: 3,
              child: DialogInputField(
                controller: _firstNameController,
                type: DialogInputType.string,
                title: AppLanguage.firstName,
                textAlign: TextAlign.start,
                onChanged: (value) {
                  _userInvite.firstName = value;
                },
              ),
            ),
            Space(
              spacing: Spacing.xsmall,
            ),
            if (_importByEmail)
              Expanded(
                flex: 6,
                child: DialogInputField(
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(25),
                  ],
                  controller: _emailController,
                  onChanged: (String value) {
                _userInvite.email = value;
                    _emailController.value = _emailController.value.copyWith(
                      text: value.toLowerCase(),
                      selection: TextSelection.collapsed(offset: value.length),
                    );
                  },
                  type: DialogInputType.string,
                  textAlign: TextAlign.start,
                  title: AppLanguage.email,
                ),
              )
            else 
              Expanded(
                flex: 6,
                child: SizedBox(
                  height: Dimensions.DIALOG_INPUT_HEIGHT*1.2,
                  child: IntlPhoneNumberInput(
                    alpha2Code: widget.alpha2Code,
                    phone: _userInvite.phoneNumber,
                    countryCode: _userInvite.countryCode,
                    isoCode: _isoCode,
                    hintText: AppLanguage.phone,
                    hintColor: AppColors.white,
                    textColor: AppColors.deepBlue,
                    onChanged: (PhoneNumber value) {
                      _userInvite.phoneNumber = value.phoneNumber ?? "";
                      _userInvite.countryCode = value.dialCode ?? "";
                      _isoCode = value.isoCode ?? "";
                      setState(() {});
                    },
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.start,
                    fontWeight: FontWeight.bold,
                    contentPadding: EdgeInsets.zero,
                    fillColor: AppColors.transparent,
                    border: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: AppColors.thickWhiteBorder,
                          width: AppConstants.thickWhiteBorderWidth,
                        ),
                        borderRadius: BorderRadius.all(
                          Radius.circular(Dimensions.CARD_ROUNDING),
                        ),
                      ),
                    focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: AppColors.thickWhiteBorder,
                          width: AppConstants.thickWhiteBorderWidth,
                        ),
                        borderRadius: BorderRadius.all(
                          Radius.circular(Dimensions.CARD_ROUNDING),
                        ),
                      ),
                  ),
                ),
              ),
          ],
        ), Space(spacing: Spacing.small,), 
        if(_importByEmail)
         SizedBox(
          height: Dimensions.DIALOG_INPUT_HEIGHT * 1.6,
          child: Stack(
            children: [
              DialogInputField(
                maxLines: 2,
                multiline: true,
                isReturnVisible: false,
                inputFormatters: [LengthLimitingTextInputFormatter(70)],
                controller: _notesController,
                onChanged: (String value) {
                  _userInvite.note = value;
                  _notesController.value = _notesController.value.copyWith(
                    text: value,
                    selection: TextSelection.collapsed(offset: value.length),
                  );
                },
                type: DialogInputType.string,
                textAlign: TextAlign.start,
                title: AppLanguage.notes,
              ),
              if (widget.currentUserInfo.avatar.isEmpty)
                Positioned(
                  bottom: Dimensions.SLIM_MARGIN,
                  right: Dimensions.SLIM_MARGIN,
                  child: GlassContainer(
                    onTap: () async {
                      File? imageFile = await AppMethods.takeImage();
                      if (imageFile != null) {
                        final downloadUrl = await Storage.uploadUserAvatar(
                            userId: widget.currentUserInfo.userId, filename: imageFile.path);
                        if (downloadUrl != null) {
                          Database(userId: widget.currentUserInfo.userId).updateUserAvatar(downloadUrl);
                        }
                      }
                    },
                    alternateColor: AppColors.white,
                    opacity: 1,
                    height: Dimensions.XSMALL_AVATAR_HEIGHT,
                    width: Dimensions.XSMALL_AVATAR_HEIGHT,
                    rounding: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
                    child: GlassContainer(
                      rounding: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
                      alternateColor: AppColors.mainAccent,
                      border: Border.all(color: AppColors.spcardcolor),
                      opacity: .7,
                    ),
                  ))
            ],
          )),
        Space(spacing: Spacing.small,)
      ],
    ),
  ),
      Positioned(
        top: 28, 
        right: 17,
        child: _toggleButton,
      ),
    ],
  );
}

  Widget get _relationshipRow {
    return BorderLabelledBox(
        title: AppLanguage.whoAreYouToThisPerson,
        child: Row(
          children: [
            Expanded(
                flex: 2,
                child: TextDisplay(
                  text: AppLanguage.hisHer,
                  fontWeight: FontWeight.bold,
                  fontColor: FontColor.deepBlue,
                )),
            Expanded(
              flex: 6,
              child: DialogInputField(
                inputFormatters: [
                  LengthLimitingTextInputFormatter(12),
                ],
                controller: _relationshipController,
                onChanged: (String value) {
                  _userInvite.relation = value;
                  _relationshipController.value =
                      _relationshipController.value.copyWith(
                    text: value.toLowerCase(),
                    selection: TextSelection.collapsed(offset: value.length),
                  );
                },
                type: DialogInputType.string,
                textAlign: TextAlign.start,
                title: AppLanguage.relationship,
              ),
            ),
          ],
        ));
  }

  Widget _inviteConfirmButton(context) {
    return Center(
      child: _isLoading
          ? _loadingButton
          : TappableContainer(
              onTap: _onInviteConfirmTap,
              width: MediaQuery.of(context).size.width * 0.4,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _isLoading
                    ? AppColors.feintDark
                    : (_buttonActive
                        ? AppColors.mainAccent
                        : AppColors.feintDark),
                borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                    vertical: Dimensions.SLIM_MARGIN * 1.2),
                child: TextDisplay(
                  text: widget.isConfirm ? AppLanguage.confirm : AppLanguage.invite,
                  fontColor: FontColor.white,
                  fontSize: FontSize.xlarge,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
    );
  }

  Widget get _loadingButton {
    return Stack(
      children: [
        Shimmer.fromColors(
          baseColor: AppColors.feintDark,
          highlightColor: AppColors.feinterDark,
          period: Duration(milliseconds: 1500),
          child: TappableContainer(
            onTap: _onInviteConfirmTap,
            width: MediaQuery.of(context).size.width * 0.4,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.feintDark,
              borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
            ),
            child: Padding(
              padding:
                  EdgeInsets.symmetric(vertical: Dimensions.SLIM_MARGIN * 1.2),
              child: TextDisplay(
                text: widget.isConfirm ? AppLanguage.confirm : AppLanguage.invite,
                fontColor: FontColor.white,
                fontSize: FontSize.xlarge,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: Center(
            child: TextDisplay(
              text: AppLanguage.invite,
              fontColor: FontColor.white,
              fontSize: FontSize.xlarge,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  bool get _buttonActive {
    return (widget.isConfirm && _relationshipController.text.isNotEmpty) ||
      (_relationshipController.text.isNotEmpty &&
        _firstNameController.text.isNotEmpty &&
       (_importByEmail
        ? _userInvite.email.isNotEmpty
        : _userInvite.phoneNumber.isNotEmpty));
  }

  void _onInviteConfirmTap() async {
    if (widget.isConfirm) {
      widget.onConfirm?.call(_relationshipController.text);
      Navigator.pop(context);
    } else {
      setState(() {
        _isLoading = true;
      });
      await _validate().then((error) async {
        if (error == null) {
          _userInvite.relation = _relationshipController.text;
          _userInvite.firstName = _firstNameController.text;
          _userInvite.email = _emailController.text;
          _userInvite.note = _notesController.text;
          final database = Database();
          await (_importByEmail
            ? database.inviteUserViaEmail(_userInvite.toEmailInvite())
            : database.inviteUserViaSMS(_userInvite.toSMSInvite()))
          .then((value) {
            setState(() {
              _isLoading = false;
            });
            AppMethods.showToast(context, message: AppLanguage.invited);
            var userChecklistHolder = widget.currentUserInfo.checklist;

              if (userChecklistHolder?.motivator == false ||
          userChecklistHolder?.motivator == null) {
                userChecklistHolder!.motivator = true;
                var newDatabase = Database();
                newDatabase = Database(userId: widget.currentUserInfo.userId);
                newDatabase.updateUserChecklist(update: userChecklistHolder.toMap());
              }
              Navigator.pop(context);  
          });
        } else {
            setState(() {
              _isLoading = false;
            });
            AppMethods.showToast(context, message: error);
        }
      });
    }
  }

  Future<String?> _validate() async {
    if (_relationshipController.text.isEmpty) return AppLanguage.pleaseEnterARelationship;
    if (_firstNameController.text.isEmpty) return AppLanguage.pleaseEnterFirstName;
    if (_importByEmail) {
      if (!EmailValidator.validate(_emailController.text.trim())) {
        return AppLanguage.enterValidEmail;
      }
      if (_notesController.text.isEmpty) return AppLanguage.enterValidNote;
      final already = await Database().checkIfEmailInviteAlreadySent(email: _userInvite.email);
      if (already?.isNotEmpty ?? false) return AppLanguage.alreadyInUseEmailError;
    } else {
      if (_userInvite.phoneNumber.length >= 15 ||
          _userInvite.phoneNumber.length <= 11) {
        return AppLanguage.pleaseEnterValidPhoneNumber;
      }
      final already = await Database().checkIfSMSInviteAlreadySent(phoneNumber: _userInvite.phoneNumber);
      if (already?.isNotEmpty ?? false) return AppLanguage.phoneNumberAlreadyInvited;
    }
    return null;
  }
}
