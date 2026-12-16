import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/objects/credentials.dart';
import 'package:mura/screens/sign_up/pages/additional_info/widgets/dynamic_text_fields.dart';
import 'package:mura/screens/sign_up/widgets/inactive_input_box.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class Degrees extends StatefulWidget {
  Degrees({Key? key}) : super(key: key);

  @override
  State<Degrees> createState() => _DegreesState();
}

class _DegreesState extends State<Degrees> {
  late SignupModel signupModel;
  final ScrollController scrollController = ScrollController();
  FontColor textColor = FontColor.primary;
  Color borderColor = AppColors.white;
  Color buttonColor = AppColors.white;
  bool associateInFocus = false;
  bool degreesEnabled = false;
  bool bachelorsIsFocus = false;
  bool mastersIsFocus = false;
  bool doctorateIsFocus = false;

  List<Degree> associateDegrees = [];
  List<Degree> bachelorDegrees = [];
  List<Degree> masterDegrees = [];
  List<Degree> doctorateDegrees = [];
  @override
  void initState() {
    super.initState();
    textColor = FontColor.white;
    borderColor = AppColors.mainAccent;
    buttonColor = AppColors.mainAccent;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      signupModel.canAdvance = true;
      signupModel.setDegreeEnabled = degreesEnabled;
      signupModel.setDegree(0, []);
    });
  }
  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
      degreesEnabled == true
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DynamicTextFields(
                multIndex: 1,
                scrollController: scrollController,
                maxTextFieldsLength: 3,
                additionalHint: AppLanguage.addictionStudies,
                hintText: AppLanguage.associateIn,
                onChanged: (List<TextEditingController> controllerList, int index) {
                    signupModel.inputIndex = index;
                    signupModel.validationError = "";
                  
                    List<Degree> currentDegrees = controllerList
                        .where((controller) => controller.text.trim().isNotEmpty)
                        .map((controller) {
        
                            return associateDegrees.firstWhere(
                                (degree) => degree.fullText == controller.text.trim(),
                                orElse: () => Degree(
                                    degreeImage: "",
                                    fullText: controller.text.trim(),
                                    isVerified: false,
                                    year: DateTime.now().year,
                                ),
                            );
                        }).toList();
                    
                    setState(() {
                        associateDegrees = currentDegrees;
                    });
                    
                    // Update the signup model with all degrees
                    signupModel.setDegree(0, [
                        ...associateDegrees,
                        ...bachelorDegrees,
                        ...masterDegrees,
                        ...doctorateDegrees
                    ]);
                    if (controllerList.any((c) => c.text.isEmpty) && 
                        controllerList.length > 1) {
                    }
                },
                onChangedYear: (index, value) {
                    if (index < associateDegrees.length) {
                        setState(() {
                            associateDegrees[index] = Degree(
                                fullText: associateDegrees[index].fullText,
                                year: value,
                                isVerified: associateDegrees[index].isVerified,
                                degreeImage: associateDegrees[index].degreeImage,
                            );
                        });
                        signupModel.setDegree(0, [
                            ...associateDegrees,
                            ...bachelorDegrees,
                            ...masterDegrees,
                            ...doctorateDegrees
                        ]);
                    }
                },
                onTap: (int index) {
                    signupModel.inputIndex = index;
                    signupModel.validationError = "";
                    setState(() {
                        associateInFocus = true;
                        bachelorsIsFocus = false;
                        mastersIsFocus = false;
                        doctorateIsFocus = false;
                    });
                },
                validation: (value) {
                    if (associateDegrees.isNotEmpty) {
                        signupModel.canAdvance = true;
                    } else {
                        signupModel.canAdvance = false;
                    }
                    return null;
                },
            ),
                associateInFocus == true ? _degreesInfo() : SizedBox(),
              ],
            )
          : Column(
            children: [
              Space(spacing: Spacing.small),
              _inactiveInputBoxRow(AppLanguage.associateIn),
            ],
          ),
      if (!degreesEnabled) Space(spacing: Spacing.small),
      degreesEnabled == true
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DynamicTextFields(
                  multIndex: 1,
                  scrollController: scrollController,
                  maxTextFieldsLength: 3,
                  additionalHint: AppLanguage.biologicalSciences,
                  hintText: AppLanguage.bachelorsIn,
                  onChanged: (List<TextEditingController> controllerList,int index) {
                    signupModel.inputIndex = index;
                    signupModel.validationError = "";
                    String listOfText = "";
                    List<Degree> currentBachelorDegrees = [];
                    for (var element in controllerList) {
                      Degree existingDegree =
                            bachelorDegrees.firstWhere(
                          (residency) => residency.fullText == element.text,
                          orElse: () => Degree(
                              degreeImage: "",
                              fullText: "",
                              isVerified: false,
                              year: DateTime.now().year),
                        );
                      int year = existingDegree.year;
                      listOfText = listOfText + element.text + ",";
                      if(element.text.trim() != AppLanguage.bachelorsIn && element.text.isNotEmpty){
                        currentBachelorDegrees.add(Degree(fullText: element.text, year: year, isVerified: false, degreeImage: ""));
                      }
                    }
                    bachelorDegrees = currentBachelorDegrees;
                    signupModel.setDegree(0, [...associateDegrees,...bachelorDegrees,...masterDegrees,...doctorateDegrees]);
                  },
                  onChangedYear: (index, value) {
                    final oldDegree = bachelorDegrees[index];
                    final newDegree = Degree(fullText: oldDegree.fullText, year: value, isVerified: oldDegree.isVerified, degreeImage: oldDegree.degreeImage);
                    bachelorDegrees[index] = newDegree;
                    signupModel.setDegree(0, [...associateDegrees,...bachelorDegrees,...masterDegrees,...doctorateDegrees]);
                  },
                  onTap: (int index) {
                    signupModel.inputIndex = index;
                    signupModel.validationError = "";
                    setState(() {
                      associateInFocus = false;
                      bachelorsIsFocus = true;
                      mastersIsFocus = false;
                      doctorateIsFocus = false;
                    });
                  },
                  validation: (value) {
                    if (value?.length != 0) {
                      signupModel.canAdvance = true;
                    } else {
                      if (signupModel.visibleTextFieldsLength == 1) {
                        signupModel.canAdvance = false;
                      }
                    }
                  },
                ),
                bachelorsIsFocus == true ? _degreesInfo() : SizedBox(),
              ],
            )
          : Column(
            children: [
              _inactiveInputBoxRow(AppLanguage.bachelorsIn),
            ],
          ),
      if (!degreesEnabled) Space(spacing: Spacing.small),
      degreesEnabled == true
          ? Column(
              children: [
                DynamicTextFields(
                  additionalHint: AppLanguage.humanNutrition,
                  multIndex: 2,
                  isMaster:true,
                  isEnabled: degreesEnabled,
                  scrollController: scrollController,
                  maxTextFieldsLength: 3,
                  hintText: AppLanguage.mastersIn,
                  onChanged: (List<TextEditingController> controllerList,int index) {
                    signupModel.inputIndex = index * 2;
                    signupModel.validationError = "";
                    String? error = signupModel.validateIsBachelorsDegree(context);
                    signupModel.validationError = error ?? "";
                    signupModel.signupIssueAlertbox(
                        context, error);
                    String listOfText = "";
                    List<Degree> currentMasterDegrees = [];
                    for (var element in controllerList) {
                      Degree existingDegree =
                            masterDegrees.firstWhere(
                          (residency) => residency.fullText == element.text,
                          orElse: () => Degree(
                              degreeImage: "",
                              fullText: "",
                              isVerified: false,
                              year: DateTime.now().year),
                        );
                      int year = existingDegree.year;
                      listOfText = listOfText + element.text + ",";
                      if(element.text.trim() != AppLanguage.mastersIn && element.text.isNotEmpty){
                        currentMasterDegrees.add(Degree(fullText: element.text, year: year, isVerified: false, degreeImage: ""));
                      }
                    }
                    masterDegrees = currentMasterDegrees;
                    signupModel.setDegree(0, [...associateDegrees,...bachelorDegrees,...masterDegrees,...doctorateDegrees]);
                  },
                  onChangedYear: (index, value) {
                    final oldDegree = masterDegrees[index];
                    final newDegree = Degree(fullText: oldDegree.fullText, year: value, isVerified: oldDegree.isVerified, degreeImage: oldDegree.degreeImage);
                    masterDegrees[index] = newDegree;
                    signupModel.setDegree(0, [...associateDegrees,...bachelorDegrees,...masterDegrees,...doctorateDegrees]);
                  },
                  onTap: (int index) {
                    signupModel.inputIndex = index * 2;
                    signupModel.validationError = "";
                    setState(() {
                      associateInFocus = false;
                      mastersIsFocus = true;
                      bachelorsIsFocus = false;
                      doctorateIsFocus = false;
                    });
                    String? error = signupModel.validateIsBachelorsDegree(context);
                    signupModel.validationError = error ?? "";
                    signupModel.signupIssueAlertbox(
                        context,error );
                  },
                  validation: (value) {
                    if (value?.length != 0) {
                      signupModel.canAdvance = true;
                    } else {
                      if (signupModel.visibleTextFieldsLength == 1) {
                        signupModel.canAdvance = false;
                      }
                    }
                  },
                ),
                mastersIsFocus == true ? _degreesInfo() : SizedBox(),
              ],
            )
          : _inactiveInputBoxRow(AppLanguage.mastersIn),
      if (!degreesEnabled) Space(spacing: Spacing.small),
      degreesEnabled == true
          ? Column(
              children: [
                DynamicTextFields(
                  additionalHint: AppLanguage.epidemiologicalScience,
                  multIndex: 3,
                  isEnabled: degreesEnabled,
                  scrollController: scrollController,
                  maxTextFieldsLength: 3,
                  hintText: AppLanguage.doctorateIn,
                  onChanged: (List<TextEditingController> controllerList,int index) {
                    signupModel.inputIndex = index * 3;
                    signupModel.validationError = "";
                    String? error = signupModel.validateIsBachelorsDegree(context);
                    signupModel.validationError = error ?? "";
                    signupModel.signupIssueAlertbox(
                        context, error);
                    String listOfText = "";
                    List<Degree> currentDoctorateDegrees = [];
                    for (var element in controllerList) {
                      Degree existingDegree =
                            doctorateDegrees.firstWhere(
                          (residency) => residency.fullText == element.text,
                          orElse: () => Degree(
                              degreeImage: "",
                              fullText: "",
                              isVerified: false,
                              year: DateTime.now().year),
                        );
                      int year = existingDegree.year;
                      listOfText = listOfText + element.text + ",";
                      if(element.text.trim() != AppLanguage.doctorateIn && element.text.isNotEmpty){
                       currentDoctorateDegrees.add(Degree(fullText: element.text, year: year, isVerified: false, degreeImage: ""));
                      }
                    }
                    doctorateDegrees = currentDoctorateDegrees;
                    signupModel.setDegree(0, [...associateDegrees,...bachelorDegrees,...masterDegrees,...doctorateDegrees]);
                  },
                  onChangedYear: (index, value) {
                    final oldDegree = doctorateDegrees[index];
                    final newDegree = Degree(fullText: oldDegree.fullText, year: value, isVerified: oldDegree.isVerified, degreeImage: oldDegree.degreeImage);
                    doctorateDegrees[index] = newDegree;
                    signupModel.setDegree(0, [...associateDegrees,...bachelorDegrees,...masterDegrees,...doctorateDegrees]);
                  },
                  onTap: (int index) {
                    setState(() {
                      associateInFocus = false;
                      doctorateIsFocus = true;
                      bachelorsIsFocus = false;
                      mastersIsFocus = false;
                    });
                    signupModel.inputIndex = index * 3;
                    signupModel.validationError = "";
                    String? error = signupModel.validateIsBachelorsDegree(context);
                    signupModel.validationError = error ?? "";
                    signupModel.signupIssueAlertbox(
                        context, error);
                  },
                  validation: (value) {
                    if (value?.length != 0) {
                      signupModel.canAdvance = true;
                    } else {
                      if (signupModel.visibleTextFieldsLength == 1) {
                        signupModel.canAdvance = false;
                      }
                    }
                  },
                ),
                doctorateIsFocus == true ? _degreesInfo() : SizedBox(),
                Space(spacing: Spacing.small),
              ],
            )
          : _inactiveInputBoxRow(AppLanguage.doctorateIn),
      if (!degreesEnabled) Space(spacing: Spacing.small),
      _noneYetButton
    ]);
  }

  Widget get _noneYetButton {
    return InkWell(
      onTap: () {
        setState(() {
          textColor = textColor == FontColor.primary ? FontColor.white : FontColor.primary;
          borderColor = borderColor == AppColors.white ? AppColors.mainAccent : AppColors.white;
          buttonColor = buttonColor == AppColors.white ? AppColors.mainAccent : AppColors.white;
          degreesEnabled = !degreesEnabled;
          signupModel.canAdvance = true;
          signupModel.setDegreeEnabled = degreesEnabled;
           if (!degreesEnabled) {
            signupModel.setDegree(0, []);
          }
          bachelorsIsFocus = false;
          mastersIsFocus = false;
          doctorateIsFocus = false;
        });
      },
      child: Container(
          height: 34,
          child: Center(child: TextDisplay(text: AppLanguage.noneYet, fontColor: textColor)),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
            color: buttonColor,
          )),
    );
  }

  Widget _degreesInfo() {
    return SizedBox(
      height: 20,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Space(customWidth: 2,),
          InkWell(
            onTap: () {
              AppDialog.messageDialog(context,
                  message: AppLanguage.popUpDegreeInfo);
            },
            child: Icon(
              Icons.info_outline,
              size: 12,
              color: AppColors.black,
            ),
          ),
          Space(
            customWidth: 12,
          ),
          Text(
            AppLanguage.labelInfoDegree,
            style: TextStyle(
              fontSize: FontSize.small.fontSize,
              color: FontColor.primary.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _inactiveInputBoxRow(String text) {
    final currentYear = DateTime.now().year;

    return Row(
      children: [
        Expanded(
          flex: 4,
          child: InactiveInputBox(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
                border: Border.all(color: AppColors.transparent),
                color: AppColors.white.withOpacity(AppConstants.disabledOpacity)),
            text: text,
          ),
        ),
        Space(customWidth: Dimensions.SLIM_MARGIN),
        Expanded(
          child: Opacity(
            opacity: 0.6,
            child: Container(
              height: 34,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
                  border: Border.all(color: AppColors.transparent),
                  color: AppColors.mainAccent),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 10.0, top: 0.5),
                    child: TextDisplay(
                      fontSize: FontSize.normal,
                      text: currentYear.toString(),
                      fontColor: FontColor.opacityWhiteText,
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
    );
  }
}
