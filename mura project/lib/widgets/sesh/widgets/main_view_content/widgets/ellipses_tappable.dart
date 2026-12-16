import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/checklist.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/fave.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/sesh_dialog_content/sesh_dialog_content.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/dialogs/report_dialog.dart';
import 'package:mura/widgets/options_menu.dart';
import 'package:mura/widgets/text_display.dart';

class EllipsesTappable extends StatefulWidget {
  const EllipsesTappable(
      {super.key,
      required this.sesh,
      this.reloadPage,
      required this.isFaved,
      required this.checklist});
  final Sesh sesh;
  final Function()? reloadPage;
  final bool isFaved;
  final Checklist checklist;

  @override
  State<EllipsesTappable> createState() => _EllipsesTappableState();
}

class _EllipsesTappableState extends State<EllipsesTappable> {
  bool isDown = false;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    bool userIsCreator = userModel.userId == widget.sesh.author;

    return Align(
      alignment: Alignment.topRight,
      child: OptionsMenu(
        listItems: [
          if (userIsCreator)
            OptionsMenuItem(
              icon: Icons.edit_sharp,
              text: TextDisplay(
                  text: AppLanguage.edit, fontColor: FontColor.primary, fontSize: FontSize.large),
              onTap: () {
                Sesh oldSesh = widget.sesh;
                SlidingPopUp.slidingPopUpBottom(context,
                  // key: _spuKey,
                  height: SlidingPopUpHeight.almostFull,
                  title: AppLanguage.currentSesh,
                  child: Expanded(
                      child: SeshDialogContent(widget.sesh,
                      isEdit: true,
                      onDone: (Sesh sesh) async {
                        database.updateSesh(sesh.id!, sesh.toMap(), oldSesh: oldSesh);
                        widget.reloadPage?.call();
                      },
                    )));
              },
              isLast: false,
            ),
          OptionsMenuItem(
            icon: widget.isFaved ? Icons.bookmark : Icons.bookmark_border_outlined,
            text: widget.isFaved
                ? TextDisplay(
                    text: AppLanguage.unFave,
                    fontColor: FontColor.primary,
                    fontSize: FontSize.large)
                : TextDisplay(
                    text: AppLanguage.fave, fontColor: FontColor.primary, fontSize: FontSize.large),
            onTap: () async {
              if (widget.isFaved) {
                database.removeUserFave(faveIdToRemove: widget.sesh.id!);
                AppMethods.showToast(context, message: AppLanguage.toastMessageOnUnFaved);
              } else {
                await database.addUserFave(
                    faveAsMap:
                        Fave(
                          id: widget.sesh.id!,
                          faveDate: TimeStamp.now(),
                          type: FaveType.sesh,
                          videoStudyAuthor: widget.sesh.author)
                      .toMap(),
                );
                AppMethods.showToast(context, message: AppLanguage.toastMessageOnFaveSesh);
              }
              widget.reloadPage?.call();

              Navigator.of(context).pop();
            },
            isLast: false,
          ),
          if (!userIsCreator)
            OptionsMenuItem(
              icon: Icons.flag_rounded,
              text: TextDisplay(
                  text: AppLanguage.report, fontColor: FontColor.primary, fontSize: FontSize.large),
              onTap: () => AppDialog.glassDialog(context,
                    content: ReportDialog(
                      itemId: widget.sesh.id!,
                      reportSourceType: ReportSourceType.sesh,
                    )),
              isLast: true,
            ),
          if (userIsCreator)
            OptionsMenuItem(
              icon: Icons.delete,
              iconColor: Colors.red,
              text: TextDisplay(text: AppLanguage.delete, fontColor: FontColor.primary, fontSize: FontSize.large), 
              onTap: () async {
                await AppDialog.yesNoDialog(context, message: AppLanguage.sureDeleteSesh,
                onYesClick: () {
                    Navigator.of(context).pop();
                    database.deleteSesh(widget.sesh.toMap());
                    AppMethods.showToast(context, message: AppLanguage.seshDeleted);
                    widget.reloadPage?.call();
                  }
                );
              }, 
              isLast: true,
            ),
        ],
        customChild: Icon(Icons.more_vert_rounded,
          color: isDown ? AppColors.mainAccent : AppColors.black),
          customOnTapDown: () => setState(() {
            isDown = true;
          }),
          customOnTapUp: () => setState(() {
            isDown = false;
          })));
  }
}
