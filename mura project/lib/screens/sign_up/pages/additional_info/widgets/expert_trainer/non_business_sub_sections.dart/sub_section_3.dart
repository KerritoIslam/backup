import 'package:flutter/material.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/objects/credentials.dart';
import 'package:mura/screens/sign_up/pages/additional_info/widgets/dynamic_text_fields.dart';
import 'package:mura/screens/sign_up/pages/additional_info/widgets/header.dart';
import 'package:mura/screens/sign_up/widgets/inactive_input_box.dart';
import 'package:mura/screens/sign_up/widgets/signup_input.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/date_chooser.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class SubSection3 extends StatefulWidget {
  const SubSection3({
    Key? key,
  }) : super(key: key);

  @override
  State<SubSection3> createState() => _SubSection3State();
}

class _SubSection3State extends State<SubSection3> {
  SignupModel? signupModel;
  final ScrollController scrollController = ScrollController();
  Color buttonColor = AppColors.mainAccent;
  FontColor buttonTextColor = FontColor.white;
  Color borderColor = AppColors.mainAccent;
  bool isEnabled = false;
  List<Residency> residency = [];
  List<Fellowship> fellowship = [];
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        signupModel?.visibleTextFieldsLength = 1;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);
    signupModel?.mainInputFlex = SignupFlex.large;
    return SingleChildScrollView(
      controller: scrollController,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Header(
            text: AppLanguage.areasOfSpecialty,
            topPadding: false,
            bottomSpace: false),
        Space(
          customHeight: Dimensions.SLIM_MARGIN,
        ),
        DynamicTextFields(
          buildGridView: true,
          increaseVisibility: true,
          dropDownButtonEnabled: false,
          maxTextFieldsLength: 15,
          scrollController: scrollController,
          hintText: AppLanguage.areaOfSpecialty,
          hintList: signupModel?.accountType == AppConstants.trainer
              ? (AppLanguage.trainerAreasOfSpecialty)
              : (AppLanguage.expertAreasOfSpecialty),
          onChanged: (List<TextEditingController> controllerList, int index) {
            if (signupModel!.areaOfSpecialty.isEmpty) {
              signupModel?.areaOfSpecialty.add(controllerList[index - 1].text);
            } else if (index > signupModel!.areaOfSpecialty.length) {
              signupModel?.areaOfSpecialty.add(controllerList[index - 1].text);
            } else {
              signupModel?.areaOfSpecialty[index - 1] =
                  controllerList[index - 1].text;
            }
          },
          onTap: (int index) {},
        ),
        Space(spacing: Spacing.small),
        Row(
          children: [
            Expanded(
              child: signupModel?.visibleTextFieldsLength != 3
                  ? _title(context)
                  : _responsibleTitle(context),
            ),
            Space(
              customWidth: Dimensions.SLIM_MARGIN,
            ),
            Expanded(
              child: signupModel?.visibleTextFieldsLength != 3
                  ? _expertTrainerSince
                  : _expertTrainerSinceInfo,
            ),
          ],
        ),
        Space(
          customHeight: 5,
        ),
        isEnabled == true
            ? DynamicTextFields(
                additionalHint: AppLanguage.medicalEducation,
                maxTextFieldsLength: 3,
                scrollController: scrollController,
                hintText: AppLanguage.residencyAt,
                onChangedYear: ((index, value) {
                  final oldResidency = residency[index];
                  final newResidency = Residency(
                      fullText: oldResidency.fullText,
                      year: value,
                      isVerified: oldResidency.isVerified);
                  residency[index] = newResidency;
                  signupModel?.setResidency(residency);
                }),
                onChanged:
                    (List<TextEditingController> controllerList, int index) {
                  List<Residency> currentResidency = [];
                  for (var element in controllerList) {
                    if (element.text.trim() != AppLanguage.residencyAt &&
                        element.text.isNotEmpty) {
                      Residency existingResidency = residency.firstWhere(
                        (residency) => residency.fullText == element.text,
                        orElse: () => Residency(
                            fullText: "",
                            isVerified: false,
                            year: DateTime.now().year),
                      );
                      int year = existingResidency.year;
                      currentResidency.add(Residency(
                          fullText: element.text,
                          year: year,
                          isVerified: false));
                    }
                  }
                  residency = currentResidency;
                  signupModel?.setResidency(currentResidency);
                },
                onTap: (int index) {},
              )
            : _inactiveInputBoxRow(AppLanguage.residencyAt),
        isEnabled == true
            ? Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: DynamicTextFields(
                  isFellowShip: true,
                  additionalHint: AppLanguage.midwestOrt,
                  maxTextFieldsLength: 3,
                  scrollController: scrollController,
                  hintText: AppLanguage.fellowshipAt,
                  onChanged:
                      (List<TextEditingController> controllerList, int index) {
                    List<Fellowship> currentFellowship = [];
                    for (var element in controllerList) {
                      if (element.text.trim() != AppLanguage.fellowshipAt &&
                          element.text.isNotEmpty) {
                        Fellowship existingFellowShip =
                            fellowship.firstWhere(
                          (residency) => residency.fullText == element.text,
                          orElse: () => Fellowship(
                              fullText: "",
                              isVerified: false,
                              year: DateTime.now().year),
                        );
                        int year = existingFellowShip.year;
                        currentFellowship.add(Fellowship(
                            fullText: element.text,
                            year: year,
                            isVerified: false));
                      }
                    }
                    fellowship = currentFellowship;
                    signupModel?.setFellowship(fellowship);
                  },
                  onChangedYear: ((index, value) {
                    final oldFellowship = fellowship[index];
                    final newFellowship = Fellowship(
                        fullText: oldFellowship.fullText,
                        year: value,
                        isVerified: oldFellowship.isVerified);
                    fellowship[index] = newFellowship;
                    signupModel?.setFellowship(fellowship);
                  }),
                  onTap: (int index) {},
                ),
              )
            : _inactiveInputBoxRow(AppLanguage.fellowshipAt),
        if (!isEnabled) Space(spacing: Spacing.small),
        _notApplicableButton,
      ]),
    );
  }

  // Widget get _areaOfExpertise {
  //   return SignupInput(
  //     onChanged: (value) => signupModel?.areaOfExpertise = value,
  //     hintText: AppLanguage.areaOfExpertise,
  //     hintList: signupModel?.accountType == AppConstants.trainer
  //         ? AppLanguage.trainerAreasOfExpertise
  //         : AppLanguage.expertAreasOfExpertise,
  //     initText: signupModel!.areaOfExpertise,
  //     fontSize: FontSize.normal.fontSize,
  //   );
  // }

  _title(BuildContext context) {
    return CustomDropDown(
        customSelectedValue: (value) =>
            signupModel!.getAbbreviatedTitle(value!),
        selectedItemColor: FontColor.white,
        borderColor: AppColors.mainAccent,
        options: AppLanguage.titles,
        values: signupModel!.getSub3Titles,
        initialValue: signupModel!.title.isNotBlank ? signupModel!.title : null,
        defaultValue: AppConstants.noneTitle,
        height: 34,
        width: double.infinity,
        disabledValues: signupModel?.getDisabledSubTitles ?? [],
        color: AppColors.mainAccent,
        iconColor: AppColors.white,
        onChanged: (value) {
          signupModel!.title = value;
        });
  }

  _responsibleTitle(BuildContext context) {
    return Column(
      children: [
        _title(context),
        SizedBox(
          height: 20,
        )
      ],
    );
  }

  Widget get _notApplicableButton {
    return InkWell(
      onTap: () {
        setState(() {
          buttonColor = buttonColor == AppColors.textField
              ? AppColors.mainAccent
              : AppColors.textField;
          buttonTextColor = buttonTextColor == FontColor.primary
              ? FontColor.white
              : FontColor.primary;
          borderColor = borderColor == AppColors.mainAccent
              ? AppColors.white
              : AppColors.mainAccent;
          isEnabled = !isEnabled;
        });
      },
      child: Container(
          height: 34,
          child: Center(
              child: TextDisplay(
            text: AppLanguage.notApplicable,
            fontColor: buttonTextColor,
          )),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
            color: buttonColor,
          )),
    );
  }

  Widget get _expertTrainerSince {
    return InputDateChooser(
      fontSize: FontSize.normal,
      borderColor: AppColors.white,
      height: 34,
      initialValue: signupModel!.expertTrainerSince,
      promptText: AppLanguage.experienceSince,
      yearsAfter: 0,
      yearsBefore: 30,
      onSelected: (value) => signupModel!.expertTrainerSince = value,
    );
  }

  Widget get _expertTrainerSinceInfo {
    return Column(
      children: [
        _expertTrainerSince,
        SizedBox(
          height: 20,
          child: Text(
            AppLanguage.useEarliestDate,
            style: TextStyle(
              fontSize: FontSize.small.fontSize,
              color: FontColor.primary.color,
            ),
          ),
        )
      ],
    );
  }

  Widget _inactiveInputBoxRow(String text) {
    final currentYear = DateTime.now().year;

    return Column(
      children: [
        Space(spacing: Spacing.small),
        Row(
          children: [
            Expanded(
              flex: 4,
              child: Opacity(
                opacity: 0.6,
                child: InactiveInputBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(
                        Radius.circular(Dimensions.CARD_ROUNDING)),
                    color: AppColors.white,
                  ),
                  text: text,
                ),
              ),
            ),
            Space(customWidth: Dimensions.SLIM_MARGIN),
            Expanded(
              child: Opacity(
                opacity: 0.6,
                child: Container(
                  height: 34,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(
                        Radius.circular(Dimensions.CARD_ROUNDING)),
                    color: AppColors.mainAccent,
                  ),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 10.0, top: 0.5),
                        child: TextDisplay(
                          text: currentYear.toString(),
                          fontColor: FontColor.white,
                        ),
                      ),
                      Expanded(
                        child: Container(),
                      ),
                      Icon(
                        Icons.arrow_drop_down,
                        color: AppColors.white,
                      )
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
      ],
    );
  }
}
