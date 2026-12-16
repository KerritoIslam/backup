import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/unit.dart';
import 'package:mura/widgets/health_card/widgets/top_input_row/widgets/num_input_header.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';
import 'package:mura/widgets/text_display.dart';

class HealthCardHeightInput extends StatefulWidget {
  const HealthCardHeightInput({
    super.key,
    required this.basedInUs,
    required this.firstController,
    required this.secondController,
    required this.validateSecondHeight,
    required this.currentUserIsHealthCardOwner
  });

  final bool basedInUs;
  final TextEditingController firstController;
  final TextEditingController secondController;
  final Function(TextEditingController, bool) validateSecondHeight;
  final bool currentUserIsHealthCardOwner;

  @override
  State<HealthCardHeightInput> createState() => _HealthCardHeightInputState();
}

class _HealthCardHeightInputState extends State<HealthCardHeightInput> {
  late TextEditingController _firstController;
  late TextEditingController _secondController;

  @override
  void initState() {
    super.initState();
    _firstController = widget.firstController;
    _firstController.addListener(_onTextChanged);
    _secondController = widget.secondController;
    _secondController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _secondController.removeListener(_onTextChanged);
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
              title: AppLanguage.height,
              text: widget.firstController.text + widget.secondController.text
            ),
          Row(
            children: [
              if(widget.basedInUs) Expanded(
                child: _inputField(widget.firstController, isFirst: true)
              ),
              Expanded(
                child: _inputField(widget.secondController)
              )
            ]
          ),
          Visibility(
            visible: widget.validateSecondHeight(_secondController, widget.basedInUs) != null,
            child: TextDisplay(
              text: widget.validateSecondHeight(_secondController, widget.basedInUs) ?? "",
              fontSize: FontSize.small,
              fontColor: FontColor.error,
              textAlign: TextAlign.center,
            )
          )
        ]
      ),
    );
  }

  Widget _inputField(TextEditingController controller, {bool isFirst = false}) {
    return Opacity(
      opacity: !widget.currentUserIsHealthCardOwner ? AppConstants.disabledOpacity :1,
      child: DialogInputField(
        type: DialogInputType.int,
        controller: controller,
        suffix: widget.basedInUs 
          ? Unit(unit: isFirst ? UnitType.ft : UnitType.inch).unitShort 
          : Unit(unit: isFirst ? UnitType.m : UnitType.cm).unitShort,
        suffixColor: controller.text.isNotEmpty ? FontColor.deepBlue : FontColor.white,
        intDigitLimit: !widget.basedInUs ? 3 : (isFirst ? 1 : 2),
        disabled: !widget.currentUserIsHealthCardOwner,
      ),
    );
  }
}
