import 'package:flutter/material.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/credentials.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/program_screens/pages/program_agenda/widgets/main_view_content/widgets/description.dart';
import 'package:mura/screens/program_screens/pages/program_agenda/widgets/main_view_content/widgets/disclaimer.dart';
import 'package:mura/screens/program_screens/pages/program_agenda/widgets/main_view_content/widgets/program_main_view.dart';
import 'package:mura/screens/program_screens/pages/program_agenda/widgets/main_view_content/widgets/specialists_deets.dart';
import 'package:mura/screens/program_screens/pages/program_agenda/widgets/main_view_content/widgets/wrapped_bubble_tags.dart';
import 'package:mura/widgets/program/widgets/main_view_content/widgets/info_row.dart';
import 'package:mura/widgets/space.dart';

class ProgramAgendaMainViewContent extends StatelessWidget {
  ProgramAgendaMainViewContent({
    super.key,
    required this.program,
    required this.currentUserInfo,
    required this.programCreatorUserInfo,
    required this.creatorCertLicensure,
    required this.creatorBachDegree,
    required this.creatorMasterDegree,
    required this.creatorPhdDegree,
    required this.creatorFellowships,
    required this.creatorResidency,
    required this.isProgramScreens,
    this.onChangeProgram,
    this.mainViewContentKey,
   
    required this.creatorSpeciality, 
    required this.creatorAssociationDegree
  });
  
  final Program program;
  final UserInfo currentUserInfo;
  final UserInfo? programCreatorUserInfo;
  final List<Certification> creatorCertLicensure;
  final List<Fellowship> creatorFellowships;
  final List<Residency> creatorResidency;
  final List<Degree> creatorBachDegree;
  final List<Degree> creatorAssociationDegree;
  final List<Degree> creatorMasterDegree;
  final List<Degree> creatorPhdDegree;
  final List<Specialty> creatorSpeciality;
  final bool isProgramScreens;
  final VoidCallback? onChangeProgram;
  final GlobalKey? mainViewContentKey;
  final List<String> pluses = [];

  @override
  Widget build(BuildContext context) {
    Widget space = Space(spacing: Spacing.xsmall,);
    if (program.userHasAvailableFirstExperience(currentUserInfo.userId)){
      pluses.add(AppLanguage.firstExperience);
    }
    pluses.addAll(program.pluses);
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ProgramAgendaMainView(
                  mainViewContentKey: mainViewContentKey,
                  program: program,
                  userInfo: currentUserInfo,
                  isProgramScreens: isProgramScreens,
                  onChangeProgram: onChangeProgram,
                  checklist: currentUserInfo.checklist!,
                ),
                space,
                space,
                space,
                space,
                _goalRow,
                space,
                space,
                space,
                _description,
                if(program.hasDisclaimer) _disclaimer,
                space,
                space,
                space,
                _focus,
                space,
                space,
                space,
                _pluses,
                space,
                space,
                space,
                _specialistsDeets,
              ]
            )
          )
        ]
      )
    );
  }

  Widget bgContainer({required Widget child, double? width, BorderRadiusGeometry? borderRadius}){
    return Container(
      padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
      width: width,
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColors.thickWhiteBorder,
          width: AppConstants.thickWhiteBorderWidth,
        ),
        color: AppColors.thickWhiteBorder,
        borderRadius: borderRadius ?? BorderRadiusExtension.thickBorderRadius
      ),
      child: child
    );
  }

  Widget get _goalRow{
    return bgContainer(
      child: InfoRow(
        textKey: AppLanguage.goal, 
        textValue: [_goalText], 
        isAgenda: true, 
        largeText: true
      ),
    );
  }

  Widget get _description{
    return bgContainer(
      borderRadius: BorderRadius.only(
          topLeft: BorderRadiusExtension.thickBorderRadius.topLeft,
          bottomLeft: BorderRadiusExtension.thickBorderRadius.topLeft,
          bottomRight: program.hasDisclaimer ? Radius.zero : BorderRadiusExtension.thickBorderRadius.bottomRight,
          topRight: BorderRadiusExtension.thickBorderRadius.topLeft,
        ),
      child: Description(program: program
      )
    );
  }

  Widget get _disclaimer{
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        bgContainer(
          borderRadius: BorderRadius.only(
            topLeft: Radius.zero,
            bottomLeft: BorderRadiusExtension.thickBorderRadius.topLeft,
            bottomRight: BorderRadiusExtension.thickBorderRadius.topLeft,
            topRight: Radius.zero
          ),
          child: Disclaimer(program: program)
        ),
      ]
    );
  }
  

  Widget get _focus{
    return bgContainer(child: WrappedBubbleTags(list: program.focus, isFocus: true, isAgenda: true,),);
  }

  
  Widget get _pluses{
    return bgContainer(child: WrappedBubbleTags(list: pluses, isFocus: false, isAgenda: true,),);
  }

  Widget get _specialistsDeets{
    return bgContainer(child: SpecialistsDeets(
      creatorAssociationDegree: creatorAssociationDegree,
      programCreatorUserInfo: programCreatorUserInfo,
      creatorCertLicensure: creatorCertLicensure,
      creatorBachDegree: creatorBachDegree,
      creatorMasterDegree: creatorMasterDegree,
      creatorPhdDegree: creatorPhdDegree,
      creatorResidency:creatorResidency,
      creatorFellowships:creatorFellowships,
      isAgenda: true, creatorSpeciality: creatorSpeciality,
    ));
  }

 


  String get _goalText {
    if (program.hasNewClient) {
      return AppLanguage.awaitingSpecialistUpdate;
    } else if (program.hasNoClient) {
      return AppLanguage.addClientsGoalAfterDiscussion;
    } else {
      return program.goal?.title ?? AppLanguage.goalNotSet;
    }
  }
}