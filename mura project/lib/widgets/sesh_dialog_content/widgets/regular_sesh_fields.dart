import 'package:flutter/material.dart';
import 'package:mura/widgets/input_fields/tags_input_field.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/input_fields/dialog_dropdown.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/program_dialog_content/widgets/deet_fields/widgets/border_labelled_box.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';

class RegularSeshFields extends StatefulWidget {
  const RegularSeshFields({
    super.key,
    this.isDisabled = false,
    required this.sesh,
    required this.recurrenceWidget,
    required this.onChangedSesh,
  });
  final bool isDisabled;
  final Sesh sesh;
  final Widget recurrenceWidget;
  final Function(Sesh) onChangedSesh;

  @override
  State<RegularSeshFields> createState() => _RegularSeshFieldsState();
}

class _RegularSeshFieldsState extends State<RegularSeshFields> {
  TextEditingController focusController = TextEditingController();
  FocusNode focusFocus = FocusNode();
  String? accessDDValue;

  @override
  void initState() {
    super.initState();
    focusController.text = widget.sesh.focus ?? "";
    accessDDValue = widget.sesh.isOpen == null ? null : widget.sesh.isOpen!
        ? AppConstants.open
        : AppConstants.inviteOnly;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        widget.recurrenceWidget,
        Opacity(
          opacity: widget.isDisabled ? AppConstants.disabledOpacity : 1,
          child: BorderLabelledBox(
            noPadding: true,
            title: AppLanguage.focus,
            child: Padding(
              padding: EdgeInsets.only(top: Dimensions.SLIM_MARGIN),
              child: TagsInputField(
                disabled: widget.isDisabled,
                noBorder: true,
                height: MediaQuery.of(context).size.height * .14, 
                controller: focusController, 
                focus: focusFocus, 
                title: AppLanguage.focusPromptSesh,
                multiline: true,
                type: DialogInputType.string,
                onChanged: (String value){
                  widget.sesh.focus = value;
                  widget.onChangedSesh(widget.sesh);
                }
              ),
            ),
          ),
        ),
        sp.Space(),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width*0.4,
              child: DialogDropdown(
                leadingIconColor: FontColor.deepBlue,
                value: accessDDValue,
                labels: const [AppLanguage.open,AppLanguage.inviteOnly],
                values: !widget.isDisabled ? [AppConstants.open, AppConstants.inviteOnly] : [],
                hint: widget.isDisabled ? accessDDValue : AppLanguage.access,
                onChanged: (String? value){
                  if(!widget.isDisabled){
                    setState(() {
                    accessDDValue = value;
                    widget.sesh.isOpen = value == AppConstants.open;
                  });
                  widget.onChangedSesh(widget.sesh); 
                  }
                                 },
              ),
            ),
          ],
        ),
      ]
    );
  }
}