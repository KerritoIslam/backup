import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/dialogs/bcast_dialog.dart';
import 'package:mura/widgets/options_menu.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/objects/fave.dart';
import 'package:mura/objects/user_info.dart';

class VideoStudyViewEllipsesTappable extends StatefulWidget {
  const VideoStudyViewEllipsesTappable({
    super.key,
    required this.postVideo,
    this.reloadPage,
    required this.isFaved,
    required this.onEdit,
    required this.onDelete,
    required this.onFaved,
    required this.userInfo,
    this.onRemoveFromProgram,
    this.onAddToProgram,
    this.isProgram = false,
    this.color,
  });

  final dynamic postVideo;
  final Function()? reloadPage;
  final bool isFaved;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Function(bool) onFaved;
  final VoidCallback? onRemoveFromProgram;
  final VoidCallback? onAddToProgram;
  final bool isProgram;
  final Color? color;
  final UserInfo? userInfo;
  @override
  State<VideoStudyViewEllipsesTappable> createState() => _VideoStudyViewEllipsesTappable();
}

class _VideoStudyViewEllipsesTappable extends State<VideoStudyViewEllipsesTappable> {
  bool _isDown = false;
  bool isFavedState = false;
  bool userIsCreator = false;

  late Database database;
  late UserModel userModel;

  @override
  void initState() {
    isFavedState = widget.isFaved;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    userIsCreator = userModel.userId == widget.postVideo.author;

    return Align(
      alignment: Alignment.topRight,
      child: OptionsMenu(
        customWidth: MediaQuery.of(context).size.width / 2.5,
        customChild: Icon(
          Icons.more_vert_rounded,
          color: _isDown ? AppColors.mainAccent : widget.color ?? AppColors.white,
        ),
        customOnTapDown: () => setState(() {
          _isDown = true;
        }),
        customOnTapUp: () => setState(() {
          _isDown = false;
        }),
        listItems: [
          if (userIsCreator) ...[
            OptionsMenuItem(
              icon: Icons.edit_sharp,
              text: TextDisplay(
                  text: AppLanguage.edit,
                  fontColor: FontColor.primary,
                  fontSize: FontSize.large),
              onTap: () {
                Navigator.pop(context);
                widget.onEdit();
              },
              isLast: false,
            ),
          ],
          OptionsMenuItem(
            icon: MdiIcons.bullhorn,
            text: TextDisplay(
                text: AppLanguage.bcast,
                fontColor: FontColor.primary,
                fontSize: FontSize.large),
            onTap: () {
              Navigator.pop(context);
              bcastDialog(context,
                  title: widget.postVideo.title,
                  type: widget.postVideo is Video
                      ? BcastType.video
                      : BcastType.study,
                  typeId: widget.postVideo.id,
                  studyVideoAuthorId: widget.postVideo.author, onTap: (message) {
                if (widget.postVideo is Video) {
                  (widget.postVideo as Video).bcasts!.add(userModel.userId);
                  database.updateUserProfileVideo(
                      videoUserId: widget.postVideo.author, update: widget.postVideo.toMap());
                }
              });
            },
            isLast: false,
          ),
          if (!userIsCreator) ...[
            OptionsMenuItem(
              icon: widget.isFaved ? Icons.bookmark : Icons.bookmark_border_outlined,
              text: TextDisplay(
                  text: widget.isFaved ? AppLanguage.unFave : AppLanguage.fave,
                  fontColor: FontColor.primary,
                  fontSize: FontSize.large),
              onTap: () => _faveOnTap(),
              isLast: false,
            ),
          ],
          if (widget.isProgram)
            OptionsMenuItem(
              icon: Icons.remove,
              iconColor: Colors.red,
              text: TextDisplay(
                  text: AppLanguage.removeFromProgram,
                  fontColor: FontColor.primary,
                  fontSize: FontSize.large),
              onTap: () => widget.onRemoveFromProgram!(),
              isLast: false,
            ),
          if (!widget.isProgram && userIsCreator)
            OptionsMenuItem(
              icon: Icons.add,
              text: TextDisplay(
                  text: AppLanguage.addToProgram,
                  fontColor: FontColor.primary,
                  fontSize: FontSize.large),
              onTap: () {
                Navigator.pop(context);
                widget.onAddToProgram!();
              },
              isLast: false,
            ),
          if (userIsCreator) ...[
            OptionsMenuItem(
              icon: Icons.delete,
              iconColor: Colors.red,
              text: TextDisplay(
                  text: AppLanguage.delete, fontColor: FontColor.primary, fontSize: FontSize.large),
              onTap: () {
                Navigator.pop(context);
                if (!widget.isProgram) {
                  AppDialog.yesNoDialog(context,
                      message: AppLanguage.deleteVideoStudyWithEllipsesWarning(
                          widget.postVideo is Video ? AppLanguage.video : AppLanguage.study),
                      onYesClick: () => widget.onDelete(),
                      noOverride: AppLanguage.cancel);
                } else {
                  AppDialog.multiButtonDialog(context,
                      message: AppLanguage.deleteVideoStudyFromProgramWithEllipsesWarning(
                          widget.postVideo is Video ? AppLanguage.video : AppLanguage.study),
                      buttonColors: [
                        AppColors.mainAccent,
                        AppColors.mainAccent,
                        AppColors.stopAccent
                      ],
                      buttonMessages: [
                        AppLanguage.remove,
                        AppLanguage.delete,
                        AppLanguage.cancel
                      ],
                      buttonOnClicks: [
                        () => widget.onRemoveFromProgram != null
                            ? widget.onRemoveFromProgram!()
                            : null,
                        () => widget.onDelete(),
                        () {}
                      ]);
                }
              },
              isLast: true,
            )
          ]
        ],
      ),
    );
  }

  void _faveOnTap() async {
    if (widget.isFaved) {
      AppMethods.showToast(context, message: AppLanguage.toastMessageOnUnFaved);
      database.removeUserFave(
          id: !userIsCreator ? widget.postVideo.author : userModel.userId,
          faveIdToRemove: widget.postVideo.id!);
    } else {
      AppMethods.showToast(context, message: AppLanguage.toastMessageOnFaveProgram);
      Fave fave = Fave(
          id: widget.postVideo.id!,
          faveDate: DateTime.now(),
          type: widget.postVideo is Video ? FaveType.video : FaveType.study,
          videoStudyAuthor: widget.postVideo.author);
      widget.userInfo!.favesList!.add(fave.id);
      await database.addUserFave(
          id: !userIsCreator ? widget.postVideo.author : userModel.userId,
          faveAsMap: fave.toMap());
    }
    widget.reloadPage?.call();
    Navigator.pop(context);
  }
}
