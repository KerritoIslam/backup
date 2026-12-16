import 'package:flutter/material.dart';
import 'package:mura/extensions/double.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/screens/seek/functions/currency.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';
import 'package:mura/widgets/program_dialog_content/functions/rate_validate.dart';

class ProgramRateField extends StatefulWidget {
  const ProgramRateField({
    super.key,
    required this.program,
    required this.onProgramChange,
    required this.isProgramCreate
  });

  final Program program; 
  final Function(Program) onProgramChange;
  final bool isProgramCreate;

  @override
  State<ProgramRateField> createState() => _ProgramRateFieldState();
}

class _ProgramRateFieldState extends State<ProgramRateField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    double? rate = widget.program.isGroup! || widget.program.planHasBeenSet 
      ? widget.program.finalRate : widget.program.originalRate;
    if (rate != null) {
      _controller.text = rate.toCurrencyFormat(Currency.locale);
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return DialogInputField(
      type: DialogInputType.double,
      controller: _controller,
      prefix: Currency.currency,
      suffix: widget.program.isGroup! ? AppLanguage.perMonth : AppLanguage.perHour,
      title:  widget.program.isGroup! ? AppLanguage.rateHintGroup : AppLanguage.rateHintPerson,
      digitsBeforeDecimalLimit: 3,
      onChanged: (String newRate) {
        Program updatedProgram = Program.fromMap(widget.program.toMap());
        if (widget.program.isGroup! || !widget.isProgramCreate) {
          updatedProgram.finalRate = double.tryParse(newRate);
        } else {
          updatedProgram.originalRate = double.tryParse(newRate);
        }
        widget.onProgramChange(updatedProgram);
      },
      validator: (String? value) {
        if (widget.program.isGroup! || widget.program.planHasBeenSet) {
          return rateValidate(widget.program.finalRate, isGroup: widget.program.isGroup!);
        } else {
          return rateValidate(widget.program.originalRate, isGroup: widget.program.isGroup!);
        }
      }
    );
  }
}