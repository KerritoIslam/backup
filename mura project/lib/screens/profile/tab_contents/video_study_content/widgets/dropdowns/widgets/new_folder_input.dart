import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/folder.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';

class ProfileVideoNewFolderInput extends StatefulWidget {
  const ProfileVideoNewFolderInput(
      {super.key,
      required this.onAddFolder,
      required this.height,
      this.mainPageSort = false,
      required this.border,
      required this.existingFolders});

  final Function(String) onAddFolder;
  final double height;
  final bool mainPageSort;
  final Border border;
  final List<Folder> existingFolders;

  @override
  State<ProfileVideoNewFolderInput> createState() => _ProfileVideoNewFolderInputState();
}

class _ProfileVideoNewFolderInputState extends State<ProfileVideoNewFolderInput> {
  final TextEditingController _controller = TextEditingController();
  bool _isEmpty = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(border: widget.mainPageSort ? widget.border : null),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
              child: TextFormField(
            controller: _controller,
            decoration: InputDecoration(
              contentPadding: EdgeInsets.only(bottom: Dimensions.NORMAL_MARGIN),
              hintText: AppLanguage.newFolder,
              border: InputBorder.none,
            ),
            onChanged: (_) => setState(() => _isEmpty = _controller.text.isEmpty),
          )),
          _isEmpty
              ? Icon(
                  Icons.check_circle_outline,
                  color: AppColors.feintText,
                )
              : TappableIcon(
                  Icons.check_circle,
                  color: AppColors.completedActionStep,
                  onTap: () {
                    FocusManager.instance.primaryFocus!.unfocus();
                    if (widget.existingFolders
                        .where((fold) => fold.name.toLowerCase() == _controller.text.toLowerCase())
                        .isNotEmpty) {
                      AppMethods.showToast(context, message: AppLanguage.folderNameAlreadyExists);
                    } else {
                      widget.onAddFolder(_controller.text);
                      _controller.clear();
                      setState(() => _isEmpty = true);
                    }
                  },
                )
        ],
      ),
    );
  }
}
