import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'border_labelled_box.dart';
import 'package:mura/screens/seek/widgets/age_range_slider.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/screens/seek/widgets/intensity_selectors.dart';
import 'package:mura/widgets/program_dialog_content/functions/check_if_active.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';

class IntensityAgeRow extends StatelessWidget {
  const IntensityAgeRow({
    super.key, 
    required this.program,
    required this.iconSize,
    required this.onChangeProgram,
  });

  final Program program;
  final double iconSize;
  final Function(Program) onChangeProgram;


  @override
  Widget build(BuildContext context) {
    double minAge = AppConstants.nonMinorMinAge;
    double maxAge = AppConstants.maximumAge;
    UserModel userModel = UserModel.of(context);
    if (userModel.isCertified) minAge = AppConstants.minimumAge;
    return Row(
      children: [
        _intensitySection(context),
        sp.Space(),
        _ageSection(context, minAge, maxAge)
      ],
    );
  }

  Widget _intensitySection(context) =>
    Expanded(
      flex: 4,
      child: BorderLabelledBox(
        noPadding: true,
        title: AppLanguage.intensity,
        child: _intensitySelectors(context)
      )
    );

  Widget _ageSection(context, double minAge, double maxAge) =>
    Expanded(
      flex: 5,
      child: _ageSlider(context, minAge, maxAge)
    );

  Widget _intensitySelectors(context) =>
    SizedBox(
      height: MediaQuery.of(context).size.height * .08,
      width: MediaQuery.of(context).size.width * .5,
      child: IntensitySelectors(
        iconPaddingReceived: EdgeInsets.symmetric(vertical: Dimensions.LARGE_MARGIN, horizontal: 0),
        onTapLowIntensityFilter: _lowIntensityFilterOnTap,
        lowIntensitySelected: program.lowIntensity,
        onTapMidIntensityFilter: _midIntensityFilterOnTap,
        midIntensitySelected: program.midIntensity,
        onTapHighIntensityFilter: _highIntensityFilterOnTap,
        highIntensitySelected: program.highIntensity,
        iconSize: iconSize*1.2,
      )
    );

  Widget _ageSlider(context, double minAge, double maxAge) =>
    SizedBox(
      height: MediaQuery.of(context).size.height * .115,
      width: MediaQuery.of(context).size.width * .5,
      child: BorderLabelledBox(
        title: AppLanguage.age,
        opacity: program.isActive ? AppConstants.disabledOpacity : 1,
        noPadding: true,
        child: AgeRangeSlider(
          padding: EdgeInsets.symmetric(vertical: Dimensions.NORMAL_MARGIN),
          onRangeChange: (RangeValues values) => _onAgeSliderChange(context, values),
          rangeValues: RangeValues(program.minAge.toDouble(), program.maxAge.toDouble()),
          minRange: minAge,
          maxRange: maxAge,
          textColor: AppColors.darkest
        ),
      )
    );

  void _lowIntensityFilterOnTap() =>
    _programChange((updatedProgram) => 
      updatedProgram.lowIntensity = !updatedProgram.lowIntensity);

  void _midIntensityFilterOnTap() =>
    _programChange((updatedProgram) => 
      updatedProgram.midIntensity = !updatedProgram.midIntensity);

  void _highIntensityFilterOnTap() =>
    _programChange((updatedProgram) => 
      updatedProgram.highIntensity = !updatedProgram.highIntensity);

  void _onAgeSliderChange(context, RangeValues values) => 
    checkIfProgramActive(context, program,
      actionIfInactive: () =>
        _programChange((updatedProgram) {
          updatedProgram.minAge = values.start.toInt();
          updatedProgram.maxAge = values.end.toInt();
        })
    );

  void _programChange(Function(Program) programChange) {
    Program updatedProgram = Program.fromMap(program.toMap());
    programChange(updatedProgram);
    onChangeProgram(updatedProgram);
  }
}