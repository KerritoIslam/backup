import 'package:flutter/material.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/program_dialog_content/functions/program_virtual_password_validator.dart';

class SeshProgramVirtualPassword extends StatefulWidget {
  const SeshProgramVirtualPassword({
    super.key,
    required this.program,
    required this.onChangedProgram,
    required this.formKey, 
    required this.autovalidateMode,
  });

  final Program program;
  final Function(Program) onChangedProgram;
  final GlobalKey<FormState> formKey;
  final AutovalidateMode autovalidateMode;

  @override
  State<SeshProgramVirtualPassword> createState() =>
      _SeshProgramVirtualPasswordState();
}

class _SeshProgramVirtualPasswordState
    extends State<SeshProgramVirtualPassword> {
  bool _isValid = false;

  @override
  Widget build(BuildContext context) {
    return Form(
      autovalidateMode: widget.autovalidateMode,
      key: widget.formKey,
      child: SizedBox(
        width: 180,
        height: widget.autovalidateMode == AutovalidateMode.always && !_isValid ? 60 : 40,
        child: TextFormField(
          validator: (value) {
            return virtualPasswordValidator(value);
          },
          obscureText: true,
          onChanged: (value) {
            widget.program.password = value;
            widget.onChangedProgram(widget.program);
            setState(() {
              _isValid = value.length > 3;
            });
          },
          decoration: InputDecoration(
            contentPadding: EdgeInsets.only(
                left: Dimensions.THIN_MARGIN, bottom: 9),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadiusExtension.thickBorderRadius,
              borderSide: BorderSide(
                color: AppColors.thickWhiteBorder,
                width: AppConstants.thickWhiteBorderWidth,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadiusExtension.thickBorderRadius,
              borderSide: BorderSide(
                color: AppColors.thickWhiteBorder,
                width: AppConstants.thickWhiteBorderWidth,
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadiusExtension.thickBorderRadius,
              borderSide: BorderSide(
                color: AppColors.thickWhiteBorder,
                width: AppConstants.thickWhiteBorderWidth,
              ),
            ),
            hintText: AppLanguage.pass,
            hintStyle: TextStyle(color: AppColors.white),
            prefixIcon: Icon(Icons.lock,
                color: _isValid ? AppColors.white : AppColors.feintDark),
          ),
        ),
      ),
    );
  }
}
