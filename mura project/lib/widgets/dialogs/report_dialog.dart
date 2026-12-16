import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/miscellaneous/AppMethods.dart';

launchReportDialog(BuildContext context,
        {
  required String itemId,
  required reportSourceType,
  required onDone,
}) =>
    AppDialog.glassDialog(context,
        content: ReportDialog(
          itemId: itemId,
          reportSourceType: reportSourceType,
          onDone: onDone,
        ));

class ReportDialog extends StatefulWidget {
  const ReportDialog({
    super.key,
    required this.itemId,
    required this.reportSourceType,
    this.studyVideoUserId,
    this.onDone,
  });

  final String itemId;
  final ReportSourceType reportSourceType;
  final String? studyVideoUserId;
  final VoidCallback? onDone;
  


  @override
  State<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportDialog> {
  late final TextEditingController controller;
  late final FocusNode focusNode;
  late Database database;
  late UserModel userModel;
  
  @override
  initState() {
    controller = TextEditingController();
    focusNode = FocusNode();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);

    return Padding(
        padding: EdgeInsets.only(
          left: Dimensions.NORMAL_MARGIN,
          right: Dimensions.NORMAL_MARGIN,
          bottom: Dimensions.LARGE_MARGIN,
          top: Dimensions.LARGE_MARGIN,
        ),
        child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextDisplay(
                text: AppLanguage.whatAreYouReporting,
                fontWeight: FontWeight.bold,
                fontSize: FontSize.xlarge,
                fontColor: FontColor.darkest,
                textAlign: TextAlign.center,
              ),
              Space(),
              TextFormField(
                focusNode: focusNode,
                controller: controller,
                textAlign: TextAlign.start,
                minLines: 4,
                maxLines: 7,
                style: TextStyle(
                  fontSize: FontSize.normal.fontSize,
                  color: FontColor.primary.color,
                ),
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  border: MaterialStateOutlineInputBorder.resolveWith(
                    (states) => OutlineInputBorder(
                      borderSide: BorderSide(
                        color: AppColors.thickWhiteBorder,
                        width: AppConstants.thickWhiteBorderWidth,
                      ),
                      borderRadius: BorderRadius.all(
                        Radius.circular(Dimensions.CARD_ROUNDING),
                      ),
                    ),
                  ),
                  contentPadding: EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 10.0),
                  fillColor: AppColors.textField,
                  hintText: AppLanguage.describeWhatYouAreReporting,
                  hintStyle: TextStyle(fontSize: FontSize.normal.fontSize, color: Colors.white),
                ),
              ),
              Space(spacing: Spacing.large),
              Row(
                children: [
                  Expanded(
                    child: SubmitButton(
                    onTap: _onSubmit,
                  )),
                  Space(),
                  Expanded(
                    child: CancelButton(
                    onTap: () => Navigator.pop(context),
                  ))
                ],
              )
            ]));
  }

  void _onSubmit() {
    if (controller.text.isNotBlank) {

      switch (widget.reportSourceType) {
        case ReportSourceType.sesh:
          AppMethods.showToast(context, message: AppLanguage.toastMessageOnReportSesh);
          break;
        case ReportSourceType.program:
          AppMethods.showToast(context, message: AppLanguage.toastMessageOnReportProgram);
          break;
        case ReportSourceType.video:
          AppMethods.showToast(context, message: AppLanguage.toastMessageOnReportVideo);
          break;
        case ReportSourceType.study:
          AppMethods.showToast(context, message: AppLanguage.toastMessageOnReportStudy);
          break;
        case ReportSourceType.profile:
          AppMethods.showToast(context, message: AppLanguage.toastMessageOnReportProfile);
          break;
        case ReportSourceType.villagePostResponse:
          AppMethods.showToast(context, message: AppLanguage.toastMessageOnReportResponse);
          break;
        case ReportSourceType.villagePost:
          AppMethods.showToast(context, message: AppLanguage.toastMessageOnReportPost);
          break;
        default:
          AppMethods.showToast(context, message: "${widget.reportSourceType.toString()} reported");
      }
      ChatMessage message = ChatMessage(
          author: userModel.userId,
          content: AppLanguage.reportMessageTemplate(
              reportType:
                  ChatMessage.reportSourceTypeToString(widget.reportSourceType, constant: false) ??
                      "",
              content: controller.text),
          datetime: TimeStamp.now(),
          isReport: true,
          reportSourceType: widget.reportSourceType,
          reportSourceId: widget.itemId,
          studyVideoUserId: widget.studyVideoUserId);
      database.uploadMuraChatMessage(
        message: message.toMap(),
        onDone: (docId) {
          message.id = docId; 
        });
      Navigator.pop(context);
      widget.onDone?.call();
    } else {
      AppDialog.messageDialog(context, message: AppLanguage.emptyReportTestError);
    }
      
  }

  OutlineInputBorder thickWhiteBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
      borderSide: BorderSide(color: AppColors.white, width: 3));
}
