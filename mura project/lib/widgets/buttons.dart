import 'dart:core';
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/checklist.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/program/widgets/main_view_content/functions/price_button_on_tap.dart';
import 'package:mura/widgets/program/widgets/main_view_content/functions/program_disabled.dart';
import 'package:mura/widgets/program/widgets/main_view_content/functions/program_rate.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';
import '../miscellaneous/constants/colors.dart';
import '../miscellaneous/constants/app_language.dart';
import '../miscellaneous/constants/dimensions.dart';
import '../extensions/string.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/widgets/program/widgets/main_view_content/functions/program_user_rate.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BaseButton extends StatelessWidget {
  const BaseButton({super.key, 
    this.text = "",
    this.height = 50,
    this.width = 200,
    this.textType = FontSize.xlarge,
    this.fontColor = FontColor.button,
    this.color = AppColors.mainAccent,
    this.onTap,
    this.child,
    this.icon,
    this.rounding,
    this.shadow,
    this.border,
  });
  final IconData? icon;
  final String text;
  final FontSize textType;
  final FontColor fontColor;
  final double? height;
  final double? width;
  final Color color;
  final Widget? child;
  final VoidCallback? onTap;
  final BorderRadius? rounding;
  final List<BoxShadow>? shadow;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    return TappableContainer(
      onTap: onTap,
      height: height,
      width: width,
      decoration: BoxDecoration(
          color: color,
          borderRadius: rounding ?? BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
          boxShadow: shadow,
          border: border),
      child: Center(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            child ??
                TextDisplay(
                  text: text,
                  fontSize: textType,
                  fontWeight: FontWeight.bold,
                  fontColor: fontColor,
                  textAlign: TextAlign.center,
                ),
            if(icon!=null) Space(),
            if(icon!=null) Icon(icon,color: fontColor.color,)
          ],
        ),
      ),
    );
  }
}

class SigninButton extends StatelessWidget {
  const SigninButton({super.key, this.onTap, this.isLoading = false});
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return BaseButton(
      width: double.infinity,
      text: AppLanguage.access,
      onTap: onTap,
      child: isLoading
          ? SizedBox(height: 20, width: 20, child: LoadingIndicator(color: AppColors.white))
          : null,
    );
  }
}

class SubmitButton extends StatelessWidget {
  const SubmitButton({super.key, this.onTap,this.width});
  final VoidCallback? onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return BaseButton(text: AppLanguage.submit, onTap: onTap,width: width,);
  }
}

class SaveButton extends StatelessWidget {
  const SaveButton({super.key, this.onTap, this.width, this.text, this.color, this.size, this.height});
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final FontSize? size;
  final String? text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return BaseButton(
      text: text ?? AppLanguage.save,
      onTap: onTap,
      width: width,
      color: color ?? AppColors.mainAccent,
      textType: size ?? FontSize.xlarge,
    );
  }
}

class CancelButton extends StatelessWidget {
  const CancelButton({super.key, this.onTap, this.width});
  final VoidCallback? onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return BaseButton(
      text: AppLanguage.cancel,
      onTap: onTap ?? () => Navigator.pop(context),
      width: width,
      color: AppColors.stopAccent,
    );
  }
}

class DraftButton extends StatelessWidget {
  const DraftButton({super.key, this.onTap, this.width});
  final VoidCallback? onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return BaseButton(
      text: AppLanguage.saveDraft,
      onTap: onTap,
      width: width,
      color: AppColors.saveDraft,
      fontColor: FontColor.button,
    );
  }
}

class DeleteButton extends StatelessWidget {
  const DeleteButton({super.key, this.onTap, this.width});
  final VoidCallback? onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return BaseButton(
      color: AppColors.stopAccent,
      text: AppLanguage.delete,
      onTap: onTap,
      width: width,
    );
  }
}

class TrackButton extends StatelessWidget {
  const TrackButton(
      {super.key,
      required this.text,
        required this.color,
        this.onTap,
        this.fontSize,
        this.icon,
        this.width = 120});
  final VoidCallback? onTap;
  final Color color;
  final IconData? icon;
  final String? text;
  final FontSize? fontSize;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return BaseButton(
      icon:icon,
      text: text!,
      onTap: onTap,
      height: 50,
      width: width,
      color: color,
      textType: fontSize ?? FontSize.xlarge,
    );
  }
}

class DialogExitButton extends StatelessWidget {
  const DialogExitButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TappableContainer(
        onTap: onTap,
        child: const Align(
            alignment: Alignment.topRight,
            child: Icon(
              Icons.close,
              color: AppColors.white,
            )));
  }
}

class BeginButton extends StatelessWidget {
  const BeginButton({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return BaseButton(
      text: AppLanguage.begin,
      onTap: onTap,
    );
  }
}

class SignOutButton extends StatelessWidget {
  const SignOutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseButton(
        text: AppLanguage.signout,
        onTap: () {
          UserAuthentication.signOut();
          Navigation.goToSignIn(context, makeFirst: true);
        });
  }
}

class ContinueButton extends StatelessWidget {
  const ContinueButton({super.key, this.onTap, this.buttonColor = AppColors.mainAccent});
  final VoidCallback? onTap;
  final Color buttonColor;

  @override
  Widget build(BuildContext context) {
    return BaseButton(
      text: AppLanguage.cont,
      height: 40,
      width: 160,
      color: buttonColor,
      onTap: onTap,
    );
  }
}

class UploadButton extends StatelessWidget {
  const UploadButton({super.key, 
    this.onTap,
    required this.icon,
    this.isAttached = false,
  });
  final bool isAttached;
  final VoidCallback? onTap;
  final Icon icon;

  @override
  Widget build(BuildContext context) {
    return BaseButton(
      onTap: onTap,
      width: 44,
      height: 40,
      child: isAttached ? Icon(Icons.file_upload_outlined, color: AppColors.white) : icon,
    );
  }
}

class PostButton extends StatelessWidget {
  const PostButton({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return BaseButton(
      text: AppLanguage.post,
      width: 50,
      height: 25,
      onTap: onTap,
    );
  }
}

class PriceButton extends StatefulWidget {
  const PriceButton({
    super.key,
    this.currentPosition,
    required this.checklist,
    required this.program,
    this.isAgenda = false,
    this.isProgramScreens = false,
    this.reloadPage,
    this.isLoading = false,
    required this.currentUserInfo, 
    this.editProgramDraft,
    this.onUpdatePrice
  });
  final Position? currentPosition;
  final Checklist checklist;
  final Program program;
  final bool isAgenda;
  final bool isProgramScreens;
  final bool isLoading;
  final UserInfo currentUserInfo;
  final VoidCallback? reloadPage;
  final Function()? editProgramDraft;
  final ValueChanged<String>? onUpdatePrice;

  @override
  State<PriceButton> createState() => _PriceButtonState();
}

class _PriceButtonState extends State<PriceButton> {
  late UserModel _userModel;
  late final ProgramPricingService programService;
  String _errorMessage = "";
  bool userAlreadyHaveMaxGoals = false;
  bool tappedOnce = false;
  bool showUserPrice = false;
  String userPrice = '';
  bool isLoading = false;

  @override
  void initState () {
    super.initState();
    programService = ProgramPricingService(widget.program.id!);
  }

  @override
  Widget build(BuildContext context) {
    _userModel = UserModel.of(context);
    Database database = Database(userId: _userModel.userId);

    return FutureBuilder<Map<String, dynamic>>(
      future: databaseCalls(database, _userModel),
      builder: (context, snapshot) {
        if (snapshot.data == null) {
          return BaseButton(
            height: MediaQuery.of(context).size.height * (widget.isAgenda ? .05 : .028),
            child: Padding(
              padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
              child: AspectRatio(
                  aspectRatio: 1,
                  child: LoadingIndicator(
                    color: AppColors.white,
                  )),
            ),
          );
        }
        final data = snapshot.data ?? {};
        userAlreadyHaveMaxGoals = data[AppLanguage.fetchMaxGoals];
        final programAuthorLocation = data[AppLanguage.programAuthorLocation];
        final userLocation = data[AppLanguage.userLocation].data() as Map<String, dynamic>;

        // check user and program author location
        final isMatch = isUserInProgramAuthorLocation(
          userBasedInCountry: userLocation[AppConstants.basedInCountry] ?? '', 
          userPhoneNumber: userLocation[AppConstants.phoneNumber] ?? '', 
          authorBasedInCountry: programAuthorLocation[AppConstants.basedInCountry] ?? '', 
          authorPhoneNumber: programAuthorLocation[AppConstants.phoneNumber] ?? '', 
        );
    
        return BaseButton(
          height: MediaQuery.sizeOf(context).height * (widget.isAgenda ? .05 : .028),
          color: _buttonColor(isMatch, tappedOnce),
          shadow: [
            BoxShadow(spreadRadius: 1, blurRadius: 5, color: AppColors.black.withOpacity(0.4))
          ],
          rounding: BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING)),
          onTap: () async {
            if(!tappedOnce && !isMatch && !(_programDisabled || widget.program.isDraft) && !(!widget.isAgenda && widget.program.userIsParticipantAuthor(_userModel.userId))) {
              setState(() => isLoading = true);

              final currency = await getClientPrice(
                userLocation[AppConstants.basedInCountry] ?? '', 
                userLocation[AppConstants.phoneNumber] ?? '',
                programService
              );
              
              if (currency.trim().isEmpty) {
                // this handles instance when exchange currency api reaches montly limit
                setState(() {
                  tappedOnce = true;
                  isLoading = false;
                  showUserPrice = false;  

                  if(mounted) {
                    Future.delayed(AppConstants.longReverseAction, () {
                      setState(() {
                        tappedOnce = false;
                      });
                    });
                  }
                });
                return;
              } else {
                setState(() {
                  isLoading = false;
                  tappedOnce = true;
                  showUserPrice = true;
                  userPrice = currency;
                });
                widget.onUpdatePrice!(userPrice);
              }
              if(mounted) {
                  await Future.delayed(AppConstants.longReverseAction, () {
                    setState(() {
                      tappedOnce = false;
                      showUserPrice = false;
                    });
                  });
                }
            } else {
              _handleOnTap(database, programAuthorLocation, isMatch);
            }
          },
          child: widget.isLoading || isLoading
              ? Padding(
                  padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
                  child: AspectRatio(
                      aspectRatio: 1,
                      child: LoadingIndicator(
                        color: AppColors.white,
                      )),
                )
              : TextDisplay(
                  text: showUserPrice ? userPrice : _buttonText,
                  fontFamily: FontFamily.price,
                  fontWeight: FontWeight.w900,
                  fontColor: _getFontColor(
                    isMatch, 
                    tappedOnce, 
                    _buttonColor(isMatch, tappedOnce)
                  ),
                  fontSize: widget.isAgenda ? FontSize.xlarge : FontSize.normalPlus),
        );
      },
    );
  }

  Future<Map<String, dynamic>> databaseCalls(Database database, UserModel userModel) async {
    final fetchResults = await Future.wait([
      widget.currentUserInfo.alreadyHaveMaxGoals(userModel.userId),
      database.getUserProgramLocation(authorID: widget.program.author),
      database.downloadUserInfo(userId: userModel.userId),
    ])  ;
    
    return {
      AppLanguage.fetchMaxGoals: fetchResults[0] as bool,
      AppLanguage.programAuthorLocation: fetchResults[1] as Map<String, dynamic>,
      AppLanguage.userLocation: fetchResults[2] as DocumentSnapshot
    };
  }

  void _handleOnTap (Database database, Map<String, dynamic> programAuthorLocation, bool isMatch) {
    priceButtonOnTap(
      context,
      currentPosition: widget.currentPosition,
      userInfo: widget.currentUserInfo,
      programDisabled: _programDisabled,
      errorMessage: _errorMessage,
      program: widget.program,
      database: database,
      reloadPage: widget.reloadPage,
      userModel: _userModel,
      programScreens: widget.isProgramScreens,
      userAlreadyParticipant: widget.program.userIsParticipantAuthor(_userModel.userId),
      programAuthorLocation: programAuthorLocation,
      isMatch: isMatch,
      buttonText: showUserPrice ? userPrice : _buttonText
    );
  }

  FontColor _getFontColor(
    bool isMatch,
    bool tappedOnce,
    Color activeBackgroundColor
  ) {
    if(tappedOnce) return FontColor.white;
    if(activeBackgroundColor == AppColors.programDenied || activeBackgroundColor == AppColors.mainAccent){
      return FontColor.white;
    }
    if(!isMatch) return FontColor.tertiaryAccent;
    return FontColor.white;
  }

  String get _buttonText {
    if (widget.program.isDraft) {
      return AppLanguage.draft;
    } else if (!widget.isAgenda && widget.program.userIsParticipantAuthor(_userModel.userId)) {
      return AppLanguage.enter;
    } else {
      return getRateString(context, widget.program);
    }
  }

  Color _buttonColor(bool isMatch, bool tappedOnce) {
    if (_programDisabled || widget.program.isDraft) {
      return AppColors.programDenied;
    } else if (widget.program.userIsParticipantAuthor(_userModel.userId)) {
      return AppColors.mainAccent;
    } else if(!isMatch && !tappedOnce) {
      return AppColors.primaryAccent;
    } else {
      return AppColors.tertiaryAccent;
    }
  }

  bool get _programDisabled =>
      programDisabled(widget.program, _userModel, widget.currentUserInfo, widget.checklist,
          setErrorMessage: (String error) => _errorMessage = error,
          userAlreadyHaveMaxGoals: userAlreadyHaveMaxGoals);
}

class JoinButton extends StatelessWidget {
  const JoinButton(
      {super.key, this.onTap,
        this.disabled = false,
        this.width,
        this.height,
        this.isLoading = false,
        this.color});
  final VoidCallback? onTap;
  final bool disabled;
  final bool isLoading;
  final double? width;
  final double? height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return UnconstrainedBox(
        child: Container(
            alignment: Alignment.center,
            padding: EdgeInsets.all(1),
            decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING))),
            child: BaseButton(
              text: isLoading ? "" : AppLanguage.join.toUpperCase(),
              height: height ?? 23,
              width: width ?? Dimensions.JOIN_ENTER_BUTTON_DEFAULT_WIDTH,
              textType: FontSize.large,
              color: disabled ? AppColors.feinterDark : AppColors.tertiaryAccent,
              rounding: BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING)),
              onTap: () => onTap != null ? onTap!() : null,
              child: isLoading
                  ? SizedBox(
                  height: (height ?? 23) - 5,
                  width: (height ?? 23) - 5,
                  child: LoadingIndicator(
                    color: AppColors.white,
                  ))
                  : null,
            )));
  }
}

class EnterButton extends StatelessWidget {
  const EnterButton({super.key, this.onTap, this.width, this.height, this.color, this.isFave = false});
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final Color? color;
  final bool isFave;

  @override
  Widget build(BuildContext context) {
    return UnconstrainedBox(
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.all(1),
        decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING))),
        child: BaseButton(
          text: AppLanguage.enter.toUpperCase(),
          height: height ?? 23,
          width: width ?? Dimensions.JOIN_ENTER_BUTTON_DEFAULT_WIDTH,
          textType: isFave ? FontSize.normal : FontSize.large,
          color: color ?? AppColors.mainAccent,
          rounding: BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING)),
          onTap: () => onTap != null ? onTap!() : null,
        ),
      ),
    );
  }
}

class ProgramButton extends StatelessWidget {
  const ProgramButton({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return BaseButton(
      text: AppLanguage.seePrograms,
      textType: FontSize.smaller,
      height: 20,
      width: 80,
    );
  }
}

class CustomDropDown extends StatefulWidget {
  const CustomDropDown(
      {super.key,
        this.hint,
        this.options,
        this.disabledValues,
        this.height = 30,
        this.values,
        this.customSelectedValue,
        this.width,
        this.onChanged,
        this.color = AppColors.mainAccent,
        this.iconColor = AppColors.buttonText,
        this.hintColor = FontColor.white,
        this.initialValue,
        this.defaultValue,
        this.customOptions,
        this.showborder = true,
        this.disableSelect = false,
        this.overrideValue,
        this.dropDownIcon,
        this.textColor = FontColor.primary,
        this.padding,
        this.borderColor = AppColors.feintDark,
        this.borderWidth = 1.0,
        this.borderRadius,
        this.selectedItemColor = FontColor.primary});

  final List<String>? options;
  final List<String>? values;
  final List<String>? disabledValues;
  final String? initialValue;
  final String? defaultValue;
  final String? hint;
  final Function(String? value)? customSelectedValue;
  final Function? onChanged;
  final bool showborder;
  final Color color;
  final Color iconColor;
  final FontColor hintColor;
  final double height;
  final double? width;
  final List<DropdownMenuItem>? customOptions;
  final bool disableSelect;
  final String? overrideValue;
  final Widget? dropDownIcon;
  final FontColor textColor;
  final EdgeInsetsGeometry? padding;
  final Color borderColor;
  final double borderWidth;
  final double? borderRadius;
  final FontColor selectedItemColor;

  @override
  State<CustomDropDown> createState() => _CustomDropDownState();
}

class _CustomDropDownState extends State<CustomDropDown> {
  String? selectedValue;

  @override
  void initState() {
    selectedValue = widget.initialValue;
    super.initState();
  }

  @override
  void didUpdateWidget(covariant oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.options?.length != widget.options?.length) {
      selectedValue = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if ((selectedValue?.isBlank ?? true) && widget.defaultValue != null) {
      Future.microtask(() => setState(() => selectedValue = widget.defaultValue));
    }
    return Container(
      height: widget.height,
      width: widget.width ?? (MediaQuery.of(context).size.width / 2) - 15,
      padding: widget.padding ?? EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius ?? Dimensions.CARD_ROUNDING),
          color: widget.color,
          border: (widget.showborder) ? Border.all(color: widget.borderColor, width: widget.borderWidth) : null),
      child: DropdownButtonHideUnderline(
          child: DropdownButton<dynamic>(
        selectedItemBuilder: (_) {
          return widget.options!
              .map((option) => Container(
                    alignment: Alignment.centerLeft,
                    child: TextDisplay(
                      text: widget.customSelectedValue != null ? widget.customSelectedValue!(option): option,
                      fontColor: widget.selectedItemColor,
                    ),
                  ))
              .toList();
        },
        icon: widget.dropDownIcon,
        isExpanded: true,
        value: selectedValue,
        items: dropdownItems,
        style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: FontSize.large.fontSize,
            color: FontColor.button.color),
        iconEnabledColor: widget.iconColor,
        iconDisabledColor: widget.iconColor,
        hint: widget.hint == null
            ? null
            : FittedBox(
                child: TextDisplay(
                  text: widget.hint!,
                  fontColor: widget.hintColor, fontSize: FontSize.large,
                )),
            disabledHint: widget.overrideValue != null
                ? TextDisplay(
              text: widget.overrideValue!,
              fontColor: widget.textColor,
              fontWeight: FontWeight.bold,
              fontSize: FontSize.large,
            )
                : null,
            onChanged: (value) {
              setState(() {
                if (!widget.disableSelect) {
                  selectedValue = value.toString();
                }
              });
              widget.onChanged?.call(value);
            },
          )),
    );
  }

  List<DropdownMenuItem<dynamic>> get dropdownItems {
    if (widget.customOptions != null) {
      return widget.customOptions!;
    } else {
      return widget.options?.map((option) {
        String value = option.toLowerCase();
        if (widget.values != null) {
          value = widget.values![widget.options!.indexOf(option)];
        }

        return DropdownMenuItem(
          enabled:
          widget.disabledValues == null ? true : !widget.disabledValues!.contains(value),
          value: value,
          child: TextDisplay(
            text: option,
            fontColor: widget.disabledValues?.contains(value) ?? false
                ? FontColor.opacityFeintText
                : FontColor.primary,
          ),
        );
      }).toList() ??
          [];
    }
  }
}

class SelectPhoto extends StatelessWidget {
  final String textLabel;
  final IconData icon;

  final void Function()? onTap;

  const SelectPhoto({
    super.key,
    required this.textLabel,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        elevation: 10,
        backgroundColor: Colors.white,
        shape: StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 6,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          // crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              icon,
              color: Colors.black,
            ),
            const SizedBox(
              width: 14,
            ),
            Text(
              textLabel,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.black,
              ),
            )
          ],
        ),
      ),
    );
  }
}

class VillageMediaSelectionButton extends StatelessWidget {
  final String textLabel;
  final IconData icon;
  final Color iconcolor;
  final void Function()? onTap;

  const VillageMediaSelectionButton({
    super.key,
    required this.textLabel,
    required this.icon,
    required this.onTap,
    required this.iconcolor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            textLabel,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.black,
            ),
          ),
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: Colors.amberAccent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: iconcolor,
            ),
          ),
        ],
      ),
    );
  }
}

class VillageCommonButton extends StatelessWidget {
  const VillageCommonButton({
    super.key,
    required this.textLabel,
    required this.textColor,
    required this.backgroundColor,
    required this.onTap,
  });

  final String textLabel;
  final Color textColor;
  final Color backgroundColor;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return BaseButton(
      width: MediaQuery.of(context).size.width * .3,
      onTap: onTap,
      color: backgroundColor,
      child: Text(
        textLabel,
        style: TextStyle(color: textColor, fontSize: 18),
      ),
    );
  }
}

class LeaveSeshProgramButton extends StatefulWidget {
  const LeaveSeshProgramButton({
    super.key,
    required this.onTap,
    required this.sure,
    required this.currentUserIsChatCreator,
    required this.isFilter,
  });

  final bool isFilter;
  final Function() onTap;
  final bool currentUserIsChatCreator;
  final bool sure;

  @override
  State<LeaveSeshProgramButton> createState() => _LeaveSeshProgramButtonState();
}

class _LeaveSeshProgramButtonState extends State<LeaveSeshProgramButton> {
  bool _expandDeleteButton = false;
  bool _showDeleteText = false;
  bool _isLeaveIntent = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: _expandDeleteButton ? Dimensions.LARGE_ICON_SIZE + 10 : Dimensions.NORMAL_ICON_SIZE,
      height: Dimensions.LARGE_ICON_SIZE,
      decoration: BoxDecoration(
        color: AppColors.redAccent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: () {
          if (!_expandDeleteButton) {
            setState(() {
              _expandDeleteButton = true;
              _isLeaveIntent = !widget.currentUserIsChatCreator;
            });

            Future.delayed(const Duration(milliseconds: 100), () {
              if (mounted) {
                setState(() {
                  _showDeleteText = true;
                });
              }
            });

            Future.delayed(const Duration(seconds: 2), () {
              if (mounted) {
                setState(() {
                  _expandDeleteButton = false;
                  _showDeleteText = false;
                });
              }
            });
          } else {
            if (_isLeaveIntent) {
              widget.onTap();
              setState(() {
                _expandDeleteButton = false;
                _showDeleteText = false;
              });
            } else {
              AppDialog.loadingDialog(context);
              widget.onTap();
            }
          }
        },
        child: Center(
          child: _showDeleteText
              ? Text(
                  _isLeaveIntent ? AppLanguage.leaveQuestion : AppLanguage.endQuestion,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : Icon(
                  widget.isFilter ? Icons.clear : widget.sure ? Icons.clear : widget.currentUserIsChatCreator ? Icons.delete : Icons.exit_to_app_outlined,
                  color: AppColors.white,
                ),
        ),
      ),
    );
  }
}

class ExpelButton extends StatelessWidget {
  const ExpelButton({super.key, required this.onTap});

  final Function() onTap;
  @override
  Widget build(BuildContext context) {
    return TappableContainer(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING))),
        width: MediaQuery.of(context).size.width * .25,
        onTap: onTap,
        child: GlassContainer(
          padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
          alternateColor: AppColors.feinterDark,
          noGradient: true,
          child: Row(
            children: const [
              Expanded(child: Icon(Icons.cancel, color: AppColors.stopAccent)),
              Expanded(
                flex: 2,
                child: TextDisplay(
                    fontColor: FontColor.error,
                    text: AppLanguage.expel,
                    fontSize: FontSize.large,
                    fontWeight: FontWeight.bold))
          ]),
        ));
  }
}

class InviteButton extends StatelessWidget {
  const InviteButton({super.key, this.onTap, this.width, this.height});
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return BaseButton(
        text: AppLanguage.invite,
        color: AppColors.glassColor,
        fontColor: FontColor.darkest,
        width: width,
        height: height ?? 40,
        onTap: onTap);
  }
}

class BcastButton extends StatelessWidget {
  const BcastButton({super.key, this.onTap, this.width, this.height});
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return BaseButton(
        text: AppLanguage.bcast,
        color: AppColors.glassColor,
        fontColor: FontColor.darkest,
        width: width,
        height: height ?? 40,
        onTap: onTap);
  }
}

class EndButton extends StatelessWidget {
  const EndButton({super.key, required this.onTap, this.height});

  final Function() onTap;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return BaseButton(
      rounding: BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING)),
      height: height ?? MediaQuery.of(context).size.height * .035,
      color: AppColors.stopAccent,
      fontColor: FontColor.white,
      onTap: () => onTap(),
      text: AppLanguage.end,
    );
  }
}