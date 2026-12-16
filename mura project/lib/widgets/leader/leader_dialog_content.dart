import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/objects/leader.dart';
import 'package:mura/screens/sign_up/widgets/signup_input.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class LeaderDialogContent extends StatefulWidget {
  const LeaderDialogContent({super.key, this.leader, this.onDone, this.onDelete});
  final Leader? leader;
  final Function? onDone;
  final Function? onDelete;

  @override
  State<LeaderDialogContent> createState() => _LeaderDialogContentState();
} 

class _LeaderDialogContentState extends State<LeaderDialogContent> {
  bool isEdit = false;

  @override
  initState(){
    if(widget.leader != null){
      isEdit = true;
      final leader = widget.leader;
      title = leader?.title;
      firstName = leader?.firstName;
      middleInitial = leader?.middleInitial;
      lastName = leader?.lastName;
    }
    super.initState();
  }

  String? title;
  String? firstName;
  String? middleInitial;
  String? lastName;
  late SignupModel signupModel;

  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);
    double buttonWidth = (MediaQuery.of(context).size.width) * .4;
    return Padding(
      padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children:[
                    CustomDropDown(
                      initialValue: title,
                      options: AppLanguage.leaderTypes,
                      values: AppConstants.leaderTypes,
                      height: Dimensions.SIGNUP_INPUT_HEIGHT,
                      width: MediaQuery.of(context).size.width,
                      color: AppColors.white,
                      iconColor: AppColors.feintText,
                      hint: AppLanguage.expertTypeHint,
                      hintColor: FontColor.hintText,
                      onChanged: (value) => {title = value},
                  ),
                  Space(),
                  SignupInput(
                    onChanged: (value) => {firstName = value}, 
                    initText: firstName ?? "",
                    hintText: AppLanguage.firstName,
                  ), 
                  Space(),
                  SignupInput(
                    onChanged: (value) => {middleInitial = value}, 
                    initText: middleInitial ?? "",
                    hintText: AppLanguage.middleInitial,
                    validation: (String value) => signupModel.validateMiddleInitial(value),
                  ), 
                  Space(),
                  SignupInput(
                    onChanged: (value) => {lastName = value},
                    initText: lastName ?? "", 
                    hintText: AppLanguage.lastName,
                  ),
                  Space(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SaveButton(
                        width: buttonWidth,
                        onTap: () {
                          String? errorMessage = _validate();
                          if(errorMessage != null) {
                            AppDialog.messageDialog(context, message: errorMessage);
                          }
                          else{
                            final result = Leader();
                            result.title = title!;
                            result.firstName = firstName!;
                            result.middleInitial = middleInitial!;
                            result.lastName = lastName!;
                            if(widget.onDone != null) widget.onDone!(result);
                            Navigator.pop(context);
                          }
                        },
                      ),
                      Space(spacing: Spacing.small,),
                      if (widget.leader != null)
                        DeleteButton(
                          width: buttonWidth,
                          onTap: () {
                            if(widget.onDelete != null) widget.onDelete!();
                            Navigator.pop(context);
                          },
                        )
                    ],
                  )
                ]
              )
            )
          )
        ]
      )
    );
  }
  String? _validate(){
    return title == null || firstName == null || lastName == null || middleInitial == null 
      || signupModel.validateMiddleInitial(middleInitial!) != null
    ? AppLanguage.pleaseFillOutAllFields 
    : null;
  }
}