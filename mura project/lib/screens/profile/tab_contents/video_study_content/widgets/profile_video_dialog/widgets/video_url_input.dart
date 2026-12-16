import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';

class ProfileVideoUploadVideoLinkInput extends StatefulWidget {
  const ProfileVideoUploadVideoLinkInput(
      {super.key, required this.initialText, required this.onChanged});

  final String initialText;
  final Function(String) onChanged;

  @override
  State<ProfileVideoUploadVideoLinkInput> createState() => _ProfileVideoUploadVideoLinkInputState();
}

class _ProfileVideoUploadVideoLinkInputState extends State<ProfileVideoUploadVideoLinkInput> {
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
      title: AppLanguage.youtubeHint,
      textAlign: TextAlign.start,
      onChanged: (string) => widget.onChanged(_controller.text),
    );
  }
}
