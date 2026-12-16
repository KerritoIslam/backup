import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';

class MuraCheckbox extends StatelessWidget {
  const MuraCheckbox({
    super.key,
    required this.checked,
    required this.onChanged,
    required this.type,
    this.uncheckedOutlineColor = AppColors.white,
    this.checkedOutlineColor = AppColors.mainAccent,
    this.uncheckedFillColor = AppColors.transparent,
    this.checkedFillColor = AppColors.mainAccent,
  });

  final bool checked;
  final Function() onChanged;
  final CheckboxType type;
  final Color uncheckedOutlineColor;
  final Color checkedOutlineColor;
  final Color uncheckedFillColor;
  final Color checkedFillColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>  onChanged(),
      child: Center(
        child: Container(
          height: MediaQuery.of(context).size.width * .05,
          width: MediaQuery.of(context).size.width * .05,
          decoration: BoxDecoration(
            color: checked ? checkedFillColor : uncheckedFillColor,
            border: Border.all(
              color: checked ? checkedOutlineColor : uncheckedOutlineColor,
              width: checked ? 0 : AppConstants.thickWhiteBorderWidth
            ),
            shape: type == CheckboxType.circle ? BoxShape.circle : BoxShape.rectangle
          ),
          child: checked ? Icon(
            _icon,
            color: AppColors.white,
            size: MediaQuery.of(context).size.width * .05,
          ) : null, 
        ),
      )
    );
  }

  IconData get _icon {
    if (type == CheckboxType.circle) {
      return checked ? Icons.done_rounded : Icons.circle;
    } else {
      return checked ? Icons.done_sharp : Icons.square;
    }
  }
}

enum CheckboxType {
  square,
  circle
}