import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/objects/credentials.dart';
import 'package:mura/screens/sign_up/pages/additional_info/widgets/dynamic_test_field_certs.dart';
import 'package:mura/screens/sign_up/pages/additional_info/widgets/header.dart';
import 'package:mura/screens/sign_up/widgets/inactive_input_box.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import '../../../../../../../../../miscellaneous/AppMethods.dart';
import 'certification_input.dart';

class Certifications extends StatefulWidget {
  Certifications(
      {Key? key,
      required this.shownCertPu,
      required this.onChangeShownCertPu,
      this.isCertInboxEnabled,
      required this.isFocus,
      required this.onChangeIsFocus})
      : super(key: key);

  bool shownCertPu;
  VoidCallback onChangeShownCertPu;
  bool? isCertInboxEnabled;
  bool? isFocus;
  VoidCallback onChangeIsFocus;

  @override
  State<Certifications> createState() => _CertificationsState();
}

class _CertificationsState extends State<Certifications> {
  late SignupModel signupModel;
  String listOfAcronym = "";
  final ScrollController scrollController = ScrollController();
  final int maxTextFieldsLength = 10;

  String certifications = "";
  String acronyms = "";
  List<int> certYears = [];
  DateTime now = DateTime.now();

  List<Certification> certificationData = [];
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (signupModel.credentials.certifications!.isNotEmpty) {
        setState(() {
          signupModel.canAdvance = true;
        });
      } else {
        setState(() {
          signupModel.canAdvance = false;
        });
      }
    });
  }

  int _numberOfFilledCertifications(List<String>? certs) {
    int total = 0;
    certs!.forEach((e) {
      if (e != "") total++;
    });
    return total;
  }

  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);
    setState(() {
      // int filledEntries =
      //     _numberOfFilledCertifications(signupModel.credentials.certifications);
      // _visibleTextFields = filledEntries > 0 ? filledEntries : 1;
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Header(
          text: AppLanguage.certificationsSubtitle,
          topPadding: false,
          bottomSpace: false,
        ),
        Space(
          customHeight: Dimensions.SLIM_MARGIN,
        ),
        widget.isCertInboxEnabled == true
            ? Column(
                children: [
                  DynamicTextFieldCerts(
                    certLicensingHints: AppLanguage.certLicensingBody,
                    hintList: AppLanguage.acronymCertLicensing,
                    scrollController: scrollController,
                    maxTextFieldsLength: 10,
                    hintText: "National Academy of Sport Medicine",
                    hintTextAcronym: "NASM",
                    onChanged: (List<TextEditingController> controllerList) {
                      String listOfText = "";
                      for (var element in controllerList) {
                        listOfText = listOfText + element.text + ",";
                      }
                      certifications = listOfText;
                      updateCredentials();
                    },
                    onTap: () {},
                    validation: (value) {
                      if (certificationData.isNotEmpty) {
                        signupModel.canAdvance = true;
                      } else {
                        signupModel.canAdvance = false;
                      }
                    },
                    onChangedAcronym:
                        (List<TextEditingController> controllerList) {
                      String listOfText = "";
                      for (var element in controllerList) {
                        listOfText = listOfText + element.text + ",";
                      }
                      acronyms = listOfText;
                      updateCredentials();
                    },
                    onTapAcronym: () {},
                    onYearChanged: (List<int> certYearsHolder) {
                      certYears = certYearsHolder;
                      updateCredentials();
                    },
                  ),
                  widget.isFocus == true
                      ? SizedBox(
                          height: 20,
                          child: Text(
                            AppLanguage.labelInfoCert,
                            style: TextStyle(
                              fontSize: FontSize.normal.fontSize,
                              color: FontColor.primary.color,
                            ),
                          ),
                        )
                      : SizedBox()
                ],
              )
            : _inactiveInputBoxRow
      ],
    );
  }

  void updateCredentials() {
     certificationData = [];
    List<String> certificationsArray = certifications.split(',');
    List<String> certificationsAcronymArray = acronyms.split(',');
    if (certificationsArray.length == certificationsAcronymArray.length) {
      for (int i = 0; i < certificationsArray.length; i++) {
        if (certificationsArray[i] != "" &&
            certificationsAcronymArray[i] != "") {
          addCertEntry(certificationsAcronymArray[i], certificationsArray[i],
              certYears.isEmpty ? now.year : certYears[i], false, "");
        }
      }
    }
    if (!certificationData.isEmpty) {
      signupModel.setCertificate(0, certificationData);
    }
  }

  void addCertEntry(String acronym, String fullText, int year, bool isVerified,
      String certImage) {
    certificationData.add(Certification(
        acronym: acronym,
        fullText: fullText,
        year: year,
        isVerified: isVerified,
        certImage: certImage));
  }

  void _showCertWarning() {
    AppMethods.showToast(context, message: AppLanguage.oneCertPerBox);
    widget.onChangeShownCertPu();
  }

  Widget get _inactiveInputBoxRow {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
                child: InactiveInputBox(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(Dimensions.CARD_ROUNDING)),
                  border: Border.all(color: AppColors.transparent),
                  color: AppColors.white
                      .withOpacity(AppConstants.disabledOpacity)),
              text: 'NASM',
            )),
            Expanded(
                flex: 3,
                child: InactiveInputBox(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.horizontal(
                          right: Radius.circular(Dimensions.CARD_ROUNDING)),
                      border: Border.all(color: AppColors.transparent),
                      color: AppColors.white
                          .withOpacity(AppConstants.disabledOpacity)),
                  text: 'National Academy of Sport Medicine',
                )),
            Space(
              customWidth: Dimensions.SLIM_MARGIN,
            ),
            Expanded(
                flex: 1,
                child: Opacity(
                    opacity: 0.6,
                    child: Container(
                      height: 34,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(
                              Radius.circular(Dimensions.CARD_ROUNDING)),
                          border: Border.all(color: AppColors.transparent),
                          color: AppColors.mainAccent),
                      child: Row(
                        children: [
                          Padding(
                            padding:
                                const EdgeInsets.only(left: 10.0, top: 0.5),
                            child: TextDisplay(
                              fontSize: FontSize.normal,
                              text: "${DateTime.now().year}",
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
                    ))),
          ],
        ),
        SizedBox(
          height: Dimensions.SMALL_SPACE,
        ),
      ],
    );
  }
}
