// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/cupertino.dart';

import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/credentials.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/program/widgets/main_view_content/widgets/info_row.dart';
import 'package:mura/widgets/text_display.dart';

class SpecialistsDeets extends StatelessWidget {
  const SpecialistsDeets({
    super.key,
    required this.programCreatorUserInfo,
    required this.creatorCertLicensure,
    required this.creatorBachDegree,
    required this.creatorMasterDegree,
    required this.creatorPhdDegree,
    required this.creatorFellowships,
    required this.creatorResidency,
    required this.creatorAssociationDegree,
    required this.creatorSpeciality,
    this.isAgenda = false,
  });
  final UserInfo? programCreatorUserInfo;
  final List<Certification> creatorCertLicensure;
  final List<Degree> creatorBachDegree;
  final List<Degree> creatorMasterDegree;
  final List<Degree> creatorPhdDegree;
  final List<Fellowship> creatorFellowships;
  final List<Residency> creatorResidency;
  final List<Degree> creatorAssociationDegree;
  final List<Specialty> creatorSpeciality;
  final bool isAgenda;

  @override
  Widget build(BuildContext context) {

    final List<String> certificationsText = [
      for (var cert in creatorCertLicensure) cert.acronym
    ];
    final List<String> bachDegreeText = [
      for (var degree in creatorBachDegree)
        degree.fullText.replaceAll("Bachelor's in", "")
    ];

    // final List<String> assotiations = [
    //   for (var degree in creatorBachDegree)
    //     degree.fullText.replaceAll("Associate in", "")
    // ];

    final List<String> mastDegreeText = [
      for (var degree in creatorMasterDegree)
        degree.fullText.replaceAll("Master's in", "")
    ];
    final List<String> phdDegreeText = [
      for (var degree in creatorPhdDegree)
        degree.fullText.replaceAll("Doctrate's in", "")
    ];
    // final List<String> residencyText = [
    //   for (var degree in creatorResidency)
    //     degree.fullText.replaceAll("Residency at", "")
    // ];
    // final List<String> fellowShipText = [
    //   for (var degree in creatorFellowships)
    //     degree.fullText.replaceAll("Fellowship at", "")
    // ];
    final List<String> specialistText = [
      for (var speciality in creatorSpeciality) speciality.fullText
    ];

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Align(
        alignment: Alignment.centerLeft,
        child: TextDisplay(
            text: AppLanguage.specialistDeets,
            fontColor:
                isAgenda ? FontColor.deepBlue : FontColor.programCategory,
            fontWeight: FontWeight.bold,
            fontSize: FontSize.large
          ),
        ),
        InfoRow(isTag: true,showcamera: true, textKey: AppLanguage.areaOfSpecialty, textValue: programCreatorUserInfo?.areaOfSpecialty ?? [] , isAgenda: isAgenda,),
        if (creatorCertLicensure.isNotEmpty)
          InfoRow(isTag: true, textKey: AppLanguage.certificationLicensure, textValue: certificationsText, isAgenda: isAgenda,certifitcations: creatorCertLicensure,),
        if (creatorBachDegree.isNotEmpty)
        Column(
      children: bachDegreeText.asMap().entries.map((entry) {
        int idx = entry.key;
        String textValue = entry.value;

        return Column(
          children: [
            InfoRow(
              isTag: true,
              textKey: AppLanguage.bachelorsIn,
              textValue: [textValue],
              noSemicolon: true,
              isAgenda: isAgenda,
              bachDegrees: creatorBachDegree
            ),
            if (idx != bachDegreeText.length - 1)
              SizedBox(height: 3.0),
          ],
        );
      }).toList(),
    ),
        if (creatorMasterDegree.isNotEmpty)
        Column(
      children: mastDegreeText.asMap().entries.map((entry) {
        int idx = entry.key;
        String textValue = entry.value;

        return Column(
          children: [
            InfoRow(
              isTag: true,
              textKey: AppLanguage.mastersIn,
              textValue: [textValue],
              noSemicolon: true,
              isAgenda: isAgenda,
              mastDegrees: creatorMasterDegree,
            ),
            if (idx != bachDegreeText.length - 1)
              SizedBox(height: 3.0),
          ],
        );
      }).toList(),
    ),
        if (creatorPhdDegree.isNotEmpty)
                  Column(
      children: phdDegreeText.asMap().entries.map((entry) {
        int idx = entry.key;
        String textValue = entry.value;

        return Column(
          children: [
            InfoRow(
              isTag: true,
              textKey: AppLanguage.doctorateIn,
              textValue: [textValue],
              noSemicolon: true,
              isAgenda: isAgenda,
              phdDegrees: creatorPhdDegree,
            ),
            if (idx != bachDegreeText.length - 1)
              SizedBox(height: 3.0),
          ],
        );
      }).toList(),
    ),
    if(creatorSpeciality.isNotEmpty)
    Column(
      children: specialistText.asMap().entries.map((entry) {
        int idx = entry.key;
        String textValue = entry.value;

        return Column(
          children: [
            InfoRow(
              isTag: true,
              textKey: textValue.toLowerCase().contains("Residency") ? AppLanguage.residencyAt : AppLanguage.fellowshipAt,
              textValue: [textValue.replaceAll(AppLanguage.residencyAt, "").replaceAll(AppLanguage.fellowshipAt, "")],
              noSemicolon: isAgenda,
              isAgenda: isAgenda,
              specialties: creatorSpeciality,
            ),
            if (idx != bachDegreeText.length - 1)
              SizedBox(height: 3.0),
          ],
        );
      }).toList(),
    ),
      ]
    );
  }
}