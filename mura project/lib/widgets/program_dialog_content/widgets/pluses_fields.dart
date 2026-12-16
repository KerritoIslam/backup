import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/input_fields/tags_input_field.dart';
import 'package:mura/widgets/program_dialog_content/functions/comma_delimited_validate.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';

class PlusesFields extends StatefulWidget {
  const PlusesFields({super.key, required this.program, required this.plusesOnChange});

  final Program program;
  final Function(String) plusesOnChange;

  @override
  State<PlusesFields> createState() => _PlusesFieldsState();
}

class _PlusesFieldsState extends State<PlusesFields> {
  final TextEditingController _plusesController = TextEditingController();

  @override
  initState() {
    _plusesController.text = widget.program.pluses.join(", ");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(  
      padding: EdgeInsets.all(Dimensions.NORMAL_SPACE),
      child : TagsInputField(
                controller: _plusesController, 
                title: AppLanguage.focusPromptSesh,
                multiline: true,
                type: DialogInputType.string,
                onChanged: (String value) => widget.plusesOnChange(value), 
                validator: (String? value) => commaDelimitedValidate(value, AppLanguage.pluses), 
                disabled: false, 
                noBorder: false,
              ),
    );
  }
}