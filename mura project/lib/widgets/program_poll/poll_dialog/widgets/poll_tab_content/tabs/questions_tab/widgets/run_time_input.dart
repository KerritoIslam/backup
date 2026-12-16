import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/widgets/program_poll/poll_dialog/widgets/poll_tab_content/tabs/questions_tab/widgets/stylings.dart';
import 'package:mura/widgets/text_display.dart';

class ProgramPollRunTimeInput extends StatefulWidget {
  const ProgramPollRunTimeInput({
    super.key,
    required this.poll,
    required this.onPollChange
  });

  final ProgramPoll poll;
  final Function(ProgramPoll) onPollChange;

  @override
  State<ProgramPollRunTimeInput> createState() => _ProgramPollRunTimeInputState();
}

class _ProgramPollRunTimeInputState extends State<ProgramPollRunTimeInput> {
  final TextEditingController _controller = TextEditingController();
  RunTimeUnit _runTimeUnitState = RunTimeUnit.min;
  final List<RunTimeUnit> _unitOptions = [RunTimeUnit.min, RunTimeUnit.hr, RunTimeUnit.day];

  @override
  void initState() {
    _controller.text = widget.poll.runTimeConvertedValue?.toString() ?? "";
    _runTimeUnitState = widget.poll.runTimeUnit;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    String runTimeValueString = widget.poll.runTimeConvertedValue?.toString() ?? "";
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                border: OutlineInputBorderExtension.thickWhiteOutlineBorder,
                enabledBorder: OutlineInputBorderExtension.thickWhiteOutlineBorder,
                focusedBorder: OutlineInputBorderExtension.thickWhiteOutlineBorder,
                contentPadding: EdgeInsets.only(
                  left: Dimensions.NORMAL_MARGIN,
                  top: 7,
                  bottom: 7,
                ),
                suffixIcon: GestureDetector(
                  onTap: () => _unitOnTap(),
                  child: Align(
                    alignment: Alignment.center,
                    widthFactor: 1.0,
                    heightFactor: 1.0,
                    child: Padding(
                      padding: EdgeInsets.only(right: Dimensions.SLIM_MARGIN),
                      child: TextDisplay(
                        text: widget.poll.runTimeUnitDisplayString(_runTimeUnitState),
                        fontColor: ProgramPollStylings.programPollContentColor(runTimeValueString),
                        fontWeight: ProgramPollStylings.programPollContentWeight,
                        fontSize: ProgramPollStylings.programPollCOContentSize,
                      ),
                    )
                  )
                ),
              ),
              style: TextStyle(
                color: ProgramPollStylings.programPollContentColor(runTimeValueString).color,
                fontWeight: ProgramPollStylings.programPollContentWeight,
                fontSize: ProgramPollStylings.programPollCOContentSize.fontSize, 
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly
              ],
              keyboardType: TextInputType.number,
              onChanged: (String newRunTimeString) =>_onValueChange(newRunTimeString)
            )
          )
        )
      ],
    );
  }

  void _unitOnTap() {
    int currIndex = _unitOptions.indexOf(_runTimeUnitState);
    if (currIndex == 2) {
      currIndex = -1;
    }
    setState(() => _runTimeUnitState = _unitOptions[currIndex + 1]);
    _onValueChange(_controller.text);
  }

  void _onValueChange(String newRunTimeString) {
    widget.poll.runTime = ProgramPoll.runTimeStringToDuration(newRunTimeString, _runTimeUnitState);
    widget.onPollChange(widget.poll);
  }
}