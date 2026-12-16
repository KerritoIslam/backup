import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/credentials.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/settings/pages/widgets/account/widgets/area_of_specialty.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

import 'dynamic_text_fields.dart';
import 'dynamic_text_fields_cert.dart';

class AdditionalInformation extends StatelessWidget {
  const AdditionalInformation(
      {super.key, required this.onDegreesUpdated, required this.userInfo});
  final UserInfo userInfo;

  final Function(List<Degree>) onDegreesUpdated;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ..._buildInfoFields(
          ( userInfo.credentials == null ||
                  userInfo.credentials?.certifications == null
              ? []
              : userInfo.credentials!.certifications!
                      .where((cert) => cert.isVerified)
                      .toList() +
                  userInfo.credentials!.certifications!
                      .where((cert) => !cert.isVerified)
                      .toList()),
          true,
          AppLanguage.certificationsSubtitle,
          "National Academy of Sport Medicine",
          AppLanguage.certLicensingBody,
          acronymList: AppLanguage.acronymCertLicensing,
          additionalHint: "NASM",
        ),
        Space(spacing: Spacing.normal),
        ..._buildInfoFields(
           userInfo.credentials == null || userInfo.credentials?.degrees == null
              ? []
              : userInfo.credentials!.degrees!
                      .where((degree) =>
                          degree.fullText.startsWith(AppLanguage.associateIn) &&
                          degree.isVerified)
                      .toList() +
                  userInfo.credentials!.degrees!
                      .where((degree) =>
                          degree.fullText.startsWith(AppLanguage.associateIn) &&
                          !degree.isVerified)
                      .toList(),
          false,
          AppLanguage.degreesSubtitle,
          AppLanguage.associateIn,
          [],
          additionalHint: AppLanguage.addictionStudies,
        ),
        ..._buildInfoFields(
           userInfo.credentials == null || userInfo.credentials?.degrees == null
              ? []
              : userInfo.credentials!.degrees!
                      .where((degree) =>
                          degree.fullText.startsWith(AppLanguage.bachelorsIn) &&
                          degree.isVerified)
                      .toList() +
                  userInfo.credentials!.degrees!
                      .where((degree) =>
                          degree.fullText.startsWith(AppLanguage.bachelorsIn) &&
                          !degree.isVerified)
                      .toList(),
          false,
          "",
          AppLanguage.bachelorsIn,
          [],
          additionalHint: AppLanguage.biologicalSciences,
        ),
        ..._buildInfoFields(
          isMaster: true,
           userInfo.credentials == null || userInfo.credentials?.degrees == null
              ? []
              : userInfo.credentials!.degrees!
                      .where((degree) =>
                          degree.fullText.startsWith(AppLanguage.mastersIn) &&
                          degree.isVerified)
                      .toList() +
                  userInfo.credentials!.degrees!
                      .where((degree) =>
                          degree.fullText.startsWith(AppLanguage.mastersIn) &&
                          !degree.isVerified)
                      .toList(),
          false,
          "",
          AppLanguage.mastersIn,
          [],
          additionalHint: AppLanguage.humanNutrition,
        ),
        ..._buildInfoFields(
          userInfo.credentials == null || userInfo.credentials?.degrees == null
              ? []
              : userInfo.credentials!.degrees!
                      .where((degree) =>
                          degree.fullText.startsWith(AppLanguage.doctorateIn) &&
                          degree.isVerified)
                      .toList() +
                  userInfo.credentials!.degrees!
                      .where((degree) =>
                          degree.fullText.startsWith(AppLanguage.doctorateIn) &&
                          !degree.isVerified)
                      .toList(),
          false,
          "",
          AppLanguage.doctorateIn,
          [],
          additionalHint: AppLanguage.epidemiologicalScience,
        ),
        Space(spacing: Spacing.normal),
        AreaOfSpecialtyProfile(
          userInfo: userInfo,
        ),
        Space(spacing: Spacing.small),
        ..._buildInfoFields(
           userInfo.credentials == null ||
                  userInfo.credentials?.residency == null
              ? []
              : userInfo.credentials!.residency!
                      .where((residency) => residency.isVerified)
                      .toList() +
                  userInfo.credentials!.residency!
                      .where((residency) => !residency.isVerified)
                      .toList(),
          false,
          "",
          AppLanguage.residencyAt,
          [],
          additionalHint: AppLanguage.medicalEducation,
        ),
        ..._buildInfoFields(
          isFellowShip: true,
          userInfo.credentials?.fellowship == null
              ? []
              : userInfo.credentials!.fellowship!
                      .where((fellowship) => fellowship.isVerified)
                      .toList() +
                  userInfo.credentials!.fellowship!
                      .where((fellowship) => !fellowship.isVerified)
                      .toList(),
          false,
          "",
          AppLanguage.fellowshipAt,
          [],
          additionalHint: AppLanguage.midwestOrt,
        ),
      ],
    );
  }

  List<Widget> _buildInfoFields(List<dynamic> degrees, bool isCert,
      String title, String hintText, List<String> hintList,
      {String additionalHint = "",
      List<String>? acronymList,
      isFellowShip = false,
      isMaster = false}) {
    return [
      if (title.isNotEmpty)
        TextDisplay(
          text: title,
          fontWeight: FontWeight.bold,
          fontSize: FontSize.normalPlus,
        ),
      isCert
          ? ProfileDynamicTextFieldCerts(
              certLicensingHints: hintList,
              hintList: acronymList!,
              certifications: degrees.isEmpty? [] : degrees as List<Certification>,
              scrollController: ScrollController(),
              maxTextFieldsLength: 15,
              hintText: hintText,
              onChanged: (List<TextEditingController> values) {
                return;
              },
              onChangedAcronym: (List<TextEditingController> values) {},
              onTap: () {},
              onTapAcronym: () {},
              onYearChanged: (List<int> values) {},
            )
          : DynamicTextFieldsProfile(
              multIndex: 1,
              scrollController: ScrollController(),
              maxTextFieldsLength: 3,
              isMaster: isMaster,
              hintText: hintText,
              isFellowShip: isFellowShip,
              onChanged: (controllers, index) {
                final cleanedDegrees = controllers
                    .map((c) {
                      // Preserve existing degree data if available
                      final existingDegree = degrees.length > index
                          ? degrees[index] as Degree
                          : null;

                      return Degree(
                        fullText: _cleanText(c.text),
                        year: existingDegree?.year ?? DateTime.now().year,
                        isVerified: existingDegree?.isVerified ?? false,
                        degreeImage: existingDegree?.degreeImage ?? '',
                      );
                    })
                    .where((degree) => degree.fullText.isNotEmpty)
                    .toList();

                onDegreesUpdated(cleanedDegrees);
              },
              onTap: (value) {},
              onChangedYear: (value, index) {},
              additionalHint: additionalHint,
              degrees: degrees)
    ];
  }

//Added
  String _cleanText(String input) {
    if (input.isEmpty) return input;
    return input.trim().replaceAll(RegExp(r'\s+'), ' ');
  }
}
