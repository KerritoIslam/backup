

import 'package:flutter/material.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/location_autocomplete_textield.dart';


class SeshProgramLocationChooser extends StatelessWidget {
  const SeshProgramLocationChooser({
    super.key,
    required this.originalLink,
    required this.textEditingController,
    required this.seshProgram,
    required this.onSelected,
    required this.setOriginalLink,
    required this.onChangedSeshProgram,
    });
    final Function(dynamic programSesh) onChangedSeshProgram;
    final Function(String value) setOriginalLink;
    final TextEditingController textEditingController;
    final dynamic seshProgram;
    final String originalLink;
    final Function(Map<String, dynamic> value) onSelected;

  @override
  Widget build(BuildContext context) {
    bool isProgram = seshProgram != null && seshProgram is Program;
    return Container(
      alignment: Alignment.centerLeft,
      padding: EdgeInsets.zero,
      height: MediaQuery.of(context).size.height * 0.067,
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColors.thickWhiteBorder,
          width: AppConstants.thickWhiteBorderWidth,
        ),
        borderRadius: BorderRadiusExtension.thickBorderRadius
      ),
      child: LocationAutocomplete(
        onChangedSeshProgram: onChangedSeshProgram,
        setOriginalLink: setOriginalLink,
        originalLink : originalLink,
        textEditingController: textEditingController,
        seshProgram: seshProgram,
        virtual: seshProgram is Sesh ? (seshProgram as Sesh).isVirtual : (seshProgram as Program).isOnlyVirtual,
        hintText: isProgram 
          ? AppLanguage.programLocationHint : AppLanguage.seshLocationHint,
        onSelect: onSelected,
        initialValue: _getLocationString(seshProgram),
      ),
    );
  }

  _getLocationString(dynamic seshProgram) {
    if(seshProgram == null) return null;
    //
  }
}