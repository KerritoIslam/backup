import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/checkbox.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/text_display.dart';

class ProfileVideoUploadDropdownListItem extends StatelessWidget {
  const ProfileVideoUploadDropdownListItem({
    super.key,
    this.checked = false,
    required this.onCheckChanged,
    this.type = CheckboxType.circle,
    required this.title,
    this.mainPageSort = false,
    required this.height,
    required this.border,
    required this.editEnabled,
    this.builtIn = false,
    this.folderId,
    this.onDelete,
    this.controller,
    this.onTitleChanged,
    this.disabled = false
  });

  final bool checked;
  final VoidCallback onCheckChanged;
  final CheckboxType type;
  final String title;
  final bool mainPageSort;
  final double height;
  final Border border;
  final bool editEnabled;
  final bool builtIn;
  final String? folderId;
  final Function(String)? onDelete;
  final TextEditingController? controller;
  final Function(String)? onTitleChanged;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return TappableContainer(
      height: height,
      onTap: () => mainPageSort && !editEnabled && !disabled ? onCheckChanged() : null,
      padding: EdgeInsets.symmetric(vertical: Dimensions.SLIM_MARGIN),
      decoration: BoxDecoration(
        border: border
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          sp.Space(),
          if (!mainPageSort)
            ...[
              MuraCheckbox(
                checked: checked,
                onChanged: () => onCheckChanged(),
                type: type,
                uncheckedOutlineColor: AppColors.black, 
              ),
              sp.Space(),
            ],
          if (mainPageSort)
            ...[
              Icon(
                Icons.folder,
                color: AppColors.feintDark.withOpacity(disabled ? .5 : 1)
              ),
              sp.Space(spacing: sp.Spacing.small)
            ],
          Expanded(
            child: !editEnabled || builtIn || disabled
              ? SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: TextDisplay(
                  text: title,
                  fontSize: FontSize.large,
                  fontColor: disabled ? FontColor.hintText : FontColor.primary,
                )
              )
              : TextFormField(
                controller: controller,
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.only(bottom: Dimensions.LARGE_MARGIN),
                  border: InputBorder.none,  
                ),
                onChanged: (String updatedFolderName) => 
                  onTitleChanged != null ? onTitleChanged!(updatedFolderName) : null,
              )
          ),
          if (editEnabled && !builtIn)
            TappableIcon(
              Icons.cancel,
              color: AppColors.stopAccent,
              onTap: () {
                AppDialog.twoButtonDialog(
                  context,
                  message: AppLanguage.deleteFolderConfirmation,
                  leftButtonColor: AppColors.mainAccent,
                  leftButtonMessage: AppLanguage.delete,
                  onLeftClick: () => onDelete != null && folderId != null
                    ? onDelete!(folderId!) : null,
                  rightButtonColor: AppColors.stopAccent,
                  rightButtonMessage: AppLanguage.cancel,
                  onRightClick: () {}
                );
              },
            )
        ]
      )
    );
  }
}