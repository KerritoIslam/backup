import 'package:flutter/material.dart';
import 'package:mura/main.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/filter_search_input.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/text_display.dart';

import '../../../../controllers/firebase/database.dart';
import '../../../../controllers/navigation.dart';
import '../../../../miscellaneous/constants/app_language.dart';
import '../../../../objects/user_info.dart';

class SeshProgramChatTitleBar extends StatefulWidget {
  const SeshProgramChatTitleBar({
    super.key,
    required this.isSesh,
    required this.seshProgram,
    required this.currentUserInfo,
    required this.currentUserIsChatCreator,
    required this.seshProgramChatId,
    this.isFilter,
    this.closeFilter,
    this.searchController,
  });

  final bool? isFilter;
  final bool isSesh;
  final dynamic seshProgram;
  final bool currentUserIsChatCreator;
  final UserInfo currentUserInfo;
  final String seshProgramChatId;
  final Function()? closeFilter;
  final TextEditingController? searchController;

  @override
  State<SeshProgramChatTitleBar> createState() => _SeshProgramChatTitleBarState();
}

class _SeshProgramChatTitleBarState extends State<SeshProgramChatTitleBar> {
  late UserModel userModel;
  bool isSure = false;
  late Database database;

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    return GlassContainer(
      height: Dimensions.TABBAR_HEIGHT,
      width: MediaQuery.of(context).size.width,
      rounding: BorderRadius.all(Radius.zero),
      child: Row(
        children: [
          if (widget.isFilter ?? false) sp.Space(),
          Expanded(
            flex: 3,
            child: widget.isFilter ?? false
                ? FilterTextSearch(
                    searchController: widget.searchController!,
                    hintFontSize: FontSize.large.fontSize,
                    textFontSize: FontSize.large.fontSize,
                    searchIconSize: FontSize.huge.fontSize,
                  )
                : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      sp.Space(),
                      TextDisplay(
                        text: widget.seshProgram.title,
                        fontWeight: FontWeight.bold,
                        fontSize: _getTitleFontSize,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
          ),
            Padding(
              padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
              child: LeaveSeshProgramButton(
                isFilter: widget.isFilter ?? false,
                sure: isSure,
                currentUserIsChatCreator: widget.currentUserIsChatCreator,
                onTap: () =>
                    widget.isFilter ?? false ? widget.closeFilter!() : onTapLeaveEndButton(context),
              ),
            ),
        ],
      ),
    );
  }

  void onTapLeaveEndButton(context) async {
    if (widget.isSesh || !widget.currentUserIsChatCreator) {
      print("object6");
        AppDialog.loadingDialog(context);
        if (widget.currentUserIsChatCreator) {
          if (widget.isSesh) {
            database.deleteSesh(widget.seshProgram.toMap());
          } else {
            if ((widget.seshProgram as Program).nonAuthorOrSGParticipants.isNotEmpty) {
              AppDialog.messageDialog(context, message: AppLanguage.canOnlyDeleteIfProgramEmpty,
                  onOkClick: () {
                Navigator.of(context).pop();
              });
              return;
            } else {
              await database.deleteProgram(widget.seshProgram.toMap());
                final deleteProgram = (widget.seshProgram as Program).toDeletedProgram();
                await database.addUserDeletedProgramList(deletedProgram: deleteProgram.toMap(), userId: userModel.userId);
            }
          }
        } else {
          widget.isSesh
              ? await database.userLeaveSesh(
                  seshId: widget.seshProgram.id,
                  userToRemoveId: userModel.userId,
                  seshChatId: widget.seshProgramChatId,
                  firstName: widget.currentUserInfo.firstName,
                )
              : await database.userLeaveProgram(
                  program: widget.seshProgram as Program,
                  userToRemoveId: userModel.userId,
                  programChatId: widget.seshProgramChatId,
                  firstName: widget.currentUserInfo.firstName,
                );
        }
        Navigator.pop(navigatorKey.currentContext!);
        Navigator.pop(navigatorKey.currentContext!);

        if (!widget.isSesh) {
          bool hasFECompleted = (widget.seshProgram as Program)
                  .firstExperienceList
                  ?.hasUserFinishedFE(widget.currentUserInfo.userId) ??
              false;
          if (hasFECompleted) {
            Navigation.openProfile(context,
                userId: widget.seshProgram.author,
                programId: widget.seshProgram.id,showBack: widget.currentUserIsChatCreator,
                startPageIndex: 4,
                replaceCurrent: true);
          }
        }
    } else if (widget.currentUserIsChatCreator && !widget.isSesh) {
        AppDialog.loadingDialog(context);
        if ((widget.seshProgram as Program).nonAuthorOrSGParticipants.isNotEmpty) {
          AppDialog.messageDialog(context, message: AppLanguage.canOnlyDeleteIfProgramEmpty,
              onOkClick: () {
            Navigator.of(context).pop();
          });
          return;
        } else {
          await database.deleteProgram(widget.seshProgram.toMap());
          final deleteProgram = (widget.seshProgram as Program).toDeletedProgram();
          await database.addUserDeletedProgramList(deletedProgram: deleteProgram.toMap(), userId: userModel.userId);
          Navigator.of(context).pop();
          Navigator.of(context).pop();
          Navigator.of(context).pop();

          AppMethods.showToast(context, message: AppLanguage.programDeleted);
        }
    }
  }

  FontSize get _getTitleFontSize {
    int titleLength = widget.seshProgram.title.length;
    if (titleLength > 24) {
      return FontSize.xlarge;
    } else {
      return FontSize.xxlarge;
    }
  }
}
