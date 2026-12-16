import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';

class ProfileVideoUploadDescriptionInput extends StatefulWidget {
  const ProfileVideoUploadDescriptionInput(
      {super.key, required this.initialText, required this.onChanged});

  final Function(String) onChanged;
  final String initialText;

  @override
  State<ProfileVideoUploadDescriptionInput> createState() =>
      _ProfileVideoUploadDescriptionInputState();
}

class _ProfileVideoUploadDescriptionInputState extends State<ProfileVideoUploadDescriptionInput> {
  final TextEditingController controller = TextEditingController();

  @override
  void initState() {
    controller.text = widget.initialText;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.thickWhiteBorder,
            width: AppConstants.thickWhiteBorderWidth,
          ),
          borderRadius: BorderRadiusExtension.thickBorderRadius),
      child: Padding(
        padding: EdgeInsets.only(top: Dimensions.SLIM_MARGIN),
        child: DialogInputField(
            inputFormatters: [
              LengthLimitingTextInputFormatter(AppConstants.maxVideoDescriptionLength)
            ],
            title: AppLanguage.description,
            multiline: true,
            noBorder: true,
            isDense: true,
            padding: EdgeInsets.fromLTRB(Dimensions.NORMAL_MARGIN, 0, 0, 0),
            type: DialogInputType.string,
            controller: controller,
            onChanged: (String value) => widget.onChanged(value)),
      ),
    );
  }
}
