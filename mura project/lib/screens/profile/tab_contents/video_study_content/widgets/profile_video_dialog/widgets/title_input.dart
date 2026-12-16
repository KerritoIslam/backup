import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';

class ProfileVideoUploadTitleInput extends StatefulWidget {
  const ProfileVideoUploadTitleInput({super.key, required this.initialText, required this.onChanged});

  final String initialText;
  final Function(String) onChanged;

  @override
  State<ProfileVideoUploadTitleInput> createState() => _ProfileVideoUploadTitleInputState();
}

class _ProfileVideoUploadTitleInputState extends State<ProfileVideoUploadTitleInput> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    _controller.text = widget.initialText;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return DialogInputField(
      controller: _controller,
      type: DialogInputType.string,
      title: AppLanguage.videoTitle,
      onChanged: (string) => widget.onChanged(_controller.text),
    );
  }
}
