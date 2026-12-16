import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/unit.dart';
import 'package:mura/widgets/health_card/widgets/top_input_row/widgets/num_input_header.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';
import 'package:mura/widgets/text_display.dart';

class HealthCardWeightInput extends StatefulWidget {
  const HealthCardWeightInput({
    super.key,
    required this.basedInUs,
    required this.controller,
    required this.currentUserIsHealthCardOwner
  });

  final bool basedInUs;
  final TextEditingController controller;
  final bool currentUserIsHealthCardOwner;

  @override
  State<HealthCardWeightInput> createState() => _HealthCardWeightInputState();
}

class _HealthCardWeightInputState extends State<HealthCardWeightInput> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller;
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
      child: Column(
        children: [
          HealthCardNumberInputHeader(
            title: AppLanguage.weight,
            text: widget.controller.text
          ),
          Opacity(
            opacity: !widget.currentUserIsHealthCardOwner ? AppConstants.disabledOpacity :1,
            child: DialogInputField(
              type: DialogInputType.int,
              controller: widget.controller,
              suffix: widget.basedInUs ? Unit(unit: UnitType.lb).unitShort : Unit(unit: UnitType.kg).unitShort,
              suffixColor: widget.controller.text.isNotEmpty ? FontColor.deepBlue : FontColor.white,
              intDigitLimit: 3,
              disabled: !widget.currentUserIsHealthCardOwner,
            ),
          ),
        ]
      )
    );
  }
}