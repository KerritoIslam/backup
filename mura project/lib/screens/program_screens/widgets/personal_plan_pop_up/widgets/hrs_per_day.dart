import 'package:flutter/material.dart';
import 'package:mura/extensions/double.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';

class ProgramHrsPerDayField extends StatefulWidget {
  const ProgramHrsPerDayField(
      {super.key, required this.program, this.onProgramChange, this.isAgenda = false});

  final Program program;
  final Function(Program)? onProgramChange;
  final bool isAgenda;

  @override
  State<ProgramHrsPerDayField> createState() => ProgramHrsPerDayFieldState();
}

class ProgramHrsPerDayFieldState extends State<ProgramHrsPerDayField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    if (widget.program.hrsPerDay != null) {
      _controller.text = widget.program.occurrences!.getHrsPerDay.toStringRemoveTrailingZeros;
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return TappableContainer(
      padding: EdgeInsets.only(top: MediaQuery.of(context).size.height * .006),
      height: double.infinity,
      decoration: widget.isAgenda ? BoxDecoration(
        color: AppColors.transparent,
        borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
        border: Border.all(color: AppColors.thickWhiteBorder,
                width: AppConstants.thickWhiteBorderWidth,)
      ) : null,
      onTap: () {
        AppMethods.showToast(context, message: AppLanguage.autoUpdatesBasedOnTimeInDays);
      },
      width: MediaQuery.of(context).size.width * .5,
      child:Opacity(
        opacity: 0.6,
        child: DialogInputField(
          height: 50,
          noBorder: true,
          isDense: true,
          disabled: widget.isAgenda,
          type: DialogInputType.double,
          controller: _controller,
          prefix: "#",
          suffix: AppLanguage.hoursPerDay,
        ),
      ),
    );
  }

  void resetControllerText(double hrsPerDay) =>
      setState(() => _controller.text = hrsPerDay.toXDecimalPlaces(numDecimals: 2));
}
