import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';
import '../../../screens/seek/widgets/info_key.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';

class WelcomeMessageInput extends StatefulWidget {
  const WelcomeMessageInput({
    super.key,
    required this.sesh,
    required this.welcomeMessageOnChange
  });

  final Sesh sesh;
  final Function(String) welcomeMessageOnChange;

  @override
  State<WelcomeMessageInput> createState() => _WelcomeMessageInputState();
}

class _WelcomeMessageInputState extends State<WelcomeMessageInput> {
  TextEditingController welcomeMessageController = TextEditingController();
  FocusNode welcomeMessageFocus = FocusNode();
  
  @override
  void initState() {
    super.initState();
    welcomeMessageController.text = widget.sesh.welcomeMessage ?? "";
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: const [
            InfoKey(AppLanguage.welcomeMessage),
          ]
        ),
        DialogInputField(
          height: MediaQuery.of(context).size.height * .18, 
          controller: welcomeMessageController, 
          focus: welcomeMessageFocus, 
          multiline: true,
          title: AppLanguage.enterWelcomeMessage,
          type: DialogInputType.string,
          onChanged: (String value) => widget.welcomeMessageOnChange(welcomeMessageController.text)
        ),
      ],
    );
  }
}