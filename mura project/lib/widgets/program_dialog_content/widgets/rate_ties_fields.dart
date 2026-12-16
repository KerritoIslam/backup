import 'package:flutter/material.dart';
import 'package:mura/extensions/formatters/currency_string_formatter.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/widgets/program_dialog_content/functions/check_if_active.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/input_fields/dialog_dropdown.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/screens/seek/functions/currency.dart';
import 'package:mura/screens/seek/widgets/info_key.dart';
import 'package:mura/widgets/program_dialog_content/widgets/rate_field.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/miscellaneous/AppMethods.dart';

class RateTiesFields extends StatefulWidget {
  const RateTiesFields({
    super.key,
    required this.program,
    required this.onProgramChange,
    required this.tieOnChange,
  });

  final Program program;
  final Function(Program) onProgramChange;
  final Function(String) tieOnChange;

  @override
  State<RateTiesFields> createState() => _RateTiesFieldsState();
}

class _RateTiesFieldsState extends State<RateTiesFields> {
  CurrencyFormatter formatter = CurrencyFormatter(locale: Currency.locale);
  String? accessDDValue;

  @override
  initState() {
    super.initState();
    accessDDValue = widget.program.isOpen == null ? null : widget.program.isOpen!
        ? AppConstants.isOpen
        : AppConstants.inviteOnly;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(  
      padding: EdgeInsets.symmetric(
        vertical: Dimensions.NORMAL_SPACE,
        horizontal: Dimensions.NORMAL_SPACE
      ),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: ProgramRateField(
                  program: widget.program,
                  onProgramChange: widget.onProgramChange,
                  isProgramCreate: true,
                ) 
              ),
              sp.Space(spacing: sp.Spacing.normal,),
              Expanded(
                child: GestureDetector(
                  onTap: () => checkIfProgramActive(context, widget.program),
                  child: DialogDropdown(
                      disabled: widget.program.isActive,
                      contentOpacity: widget.program.isActive ? AppConstants.disabledOpacity : 1,
                      value: accessDDValue,
                      leadingIconColor: FontColor.deepBlue,
                      labels: const [AppLanguage.open,AppLanguage.inviteOnly],
                      values: [AppConstants.isOpen, AppConstants.inviteOnly],
                      hint: AppLanguage.access,
                      onChanged: (String? value){
                        setState(() {
                          accessDDValue = value;
                        });
                        widget.program.isOpen = value == AppConstants.isOpen;
                        widget.onProgramChange(widget.program);
                      },
                    ),
                ),
              )
            ]
          ),
          sp.Space(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              InfoKey(AppLanguage.ties),
              sp.Space(spacing: sp.Spacing.large),
              Expanded(
                child: GestureDetector(
                  onTap: () => AppMethods.showToast(context, message: AppLanguage.unavailable),
                  child: DialogDropdown(
                    contentOpacity: 0.4,
                    leadingIconColor: FontColor.deepBlue,
                    disabled: true,
                    value: null,
                    values: const [],
                    hint: AppLanguage.noneTitle,
                    onChanged: (_){},
                  ),
                )
              ),
            ]
          ),
          sp.Space(spacing: sp.Spacing.xxxlarge),
          sp.Space(spacing: sp.Spacing.xxxlarge),
        ]
      )
    );
  }
}