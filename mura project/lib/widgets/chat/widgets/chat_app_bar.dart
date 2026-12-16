import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chatroom.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/main_chat_avatar.dart';
import 'package:mura/widgets/chat/widgets/chat_members_spu.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';

class ChatAppBar extends StatefulWidget {
  const ChatAppBar({
    super.key,
    required this.isHeadVisible,
    required this.chatId,
    required this.hasFilter,
  });

  final ValueNotifier<bool> isHeadVisible;
  final String chatId;
  final ValueNotifier<bool> hasFilter;

  @override
  State<ChatAppBar> createState() => _ChatAppBarState();
}

class _ChatAppBarState extends State<ChatAppBar> {
  late Database database;
  late UserModel userModel;
  late bool isUserActive;
  late final ValueNotifier<bool> _isUserInProgram;
  bool _expandDeleteButton = false;
  bool _showDeleteText = false;
  bool _isLeaveIntent = false;

  @override
  void initState() {
    _isUserInProgram = ValueNotifier(false);
    super.initState();
  }

  @override
  void dispose() {
    _isUserInProgram.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    return DatabaseWidget(
        databaseCall: database.getChatRoomStream(widget.chatId),
        assignId: true,
        downloadMethod: DownloadMethod.stream,
        pageGenerator: _pageGenerator);
  }

  Widget _pageGenerator(chatdata) {
    ChatRoom chatRoom = ChatRoom.fromMap(chatdata);

    isUserActive = chatRoom.participants.contains(userModel.userId);
    _checkifParticipentsAreInUserProgram(chatRoom.participants);

    return Column(
      children: [
        GlassContainer(
          rounding: BorderRadius.zero,
          height: 90,
          noGradient: true,
          child: Padding(
          padding: EdgeInsets.only(top: 30), // Adjust the value as needed
          child: Row(
            children: [
              _backIconButton(),
              Spacer(),
              Expanded(child: _participantsListView(chatRoom)),
              if (!chatRoom.isMuraChat) _rightActionDeleteButton(chatRoom.isGroupChat),
            ],
          ),
        ),
        ),
        if (!chatRoom.isMuraChat) _userInProgramCardHeader(chatRoom.isGroupChat),
      ],
    );
  }

  Widget _participantsListView(ChatRoom chatRoom) {
    Iterable<String> participants = chatRoom.participants.where((id) => id != userModel.userId);

    return ValueListenableBuilder<bool>(
      valueListenable: widget.isHeadVisible,
      builder: (context, value, child) => Visibility(
        visible: !value,
        child: SizedBox(
          height: Dimensions.LARGE_ICON_SIZE,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            reverse: true,
            padding: EdgeInsets.symmetric(horizontal: Dimensions.XSMALL_SPACE),
            itemCount: participants.length,
            itemBuilder: (context, index) {
              String memberId = participants.elementAt(index);
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: Dimensions.XSMALL_SPACE),
                child: MainChatAvatar(
                  otherUserId: memberId,
                  onTap: () => isUserActive ? _showMemberSPU(chatRoom) : null,
                  size: Dimensions.LARGE_ICON_SIZE,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _backIconButton() => TappableContainer(
        width: Dimensions.NORMAL_ICON_SIZE,
        height: Dimensions.LARGE_ICON_SIZE,
        onTap: () => Navigator.pop(context),
        child: Icon(Icons.arrow_back_rounded, color: AppColors.appbarIcons, size: 38),
      );

  Widget _rightActionDeleteButton(bool isGroupChat) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: _expandDeleteButton ? Dimensions.LARGE_ICON_SIZE + 10: Dimensions.NORMAL_ICON_SIZE,
      height: Dimensions.LARGE_ICON_SIZE,
      decoration: BoxDecoration(
        color: AppColors.redAccent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: () {
          if (!_expandDeleteButton) {
            setState(() {
              _expandDeleteButton = true;
              _isLeaveIntent = (isGroupChat && isUserActive);
                          Future.delayed(Duration(milliseconds: 100), () {
              if (mounted) {
                setState(() {
                  _showDeleteText = true;
                });
              }
            });
            });

            Future.delayed(Duration(seconds: 2), () {
              if (mounted) {
                setState(() {
                  _expandDeleteButton = false;
                  _showDeleteText = false;
                });
              }
            });
          } else {
            if (_isLeaveIntent) {
              isUserActive = false;
              database.removeUserFromChat(chatId: widget.chatId, userToRemoveId: userModel.userId);
              setState(() {
                _expandDeleteButton = false;
                _showDeleteText = false;
              });
            } else {
              database.deleteChat(chatId: widget.chatId);
              Navigator.pop(context);
            }
          }
        },
        child: Center(
          child: _showDeleteText
              ? Text(
                  _isLeaveIntent ? AppLanguage.leaveQuestion : AppLanguage.deleteQuestion,
                  style: TextStyle(color: AppColors.white, fontWeight: FontWeight.bold,),
                )
              : Icon(
                  (isGroupChat && isUserActive) ? Icons.exit_to_app_outlined : Icons.delete,
                  color: AppColors.white,
                ),
        ),
      ),
    );
  }

  Widget _userInProgramCardHeader(bool isGroupChat) => ValueListenableBuilder<bool>(
    valueListenable: _isUserInProgram,
    builder: (context, value, child) => value ? child ?? SizedBox.shrink() : SizedBox.shrink(),
    child: ValueListenableBuilder<bool>(
      valueListenable: widget.hasFilter,
      builder: (context, isFilter, child) =>
        !isFilter ? child ?? SizedBox.shrink() : SizedBox.shrink(),
      child: Container(
        height: Dimensions.TABBAR_HEIGHT,
        width: double.infinity,
        color: AppColors.mainAccent,
        child: Center(
          child: TextDisplay(
              text: (isGroupChat)
                  ? AppLanguage.atleastOneIsInYourProgram
                  : AppLanguage.currentlyInYourProgram,
              fontColor: FontColor.white,
              fontSize: FontSize.header,
              fontWeight: FontWeight.bold),
        ),
      )),
  );

  _checkifParticipentsAreInUserProgram(Iterable<String> participants) async {
    participants = participants.where((id) => id != userModel.userId);
    final snapshot = await database.downloadUserPrograms();
    Set<String> programsParticipantIdsList = {};
    DatabaseCleaningMethods
      .purifyDatabaseQuerySnapshot(snapshot)
      .forEach((key, value) {
        Program temp = Program.fromMap(value);
        programsParticipantIdsList.addAll(temp.participantIds);
      });
    for (var userId in participants) {
      if (programsParticipantIdsList.contains(userId)) {
        _isUserInProgram.value = true;
        return;
      }
    }
  }

  void _dialogPopUp(String message, String buttonText, VoidCallback onRemoveOrDelete) => AppDialog.twoButtonDialog(context,
        message: message,
        leftButtonColor: AppColors.mainAccent,
        leftButtonMessage: AppLanguage.cancel,
        onLeftClick: () {},
        rightButtonColor: AppColors.red,
        rightButtonMessage: buttonText,
        onRightClick: onRemoveOrDelete);

  void _showMemberSPU(ChatRoom chatRoom) => SlidingPopUp.slidingPopUpBottom(context,
        child: ChatMembersSPU(
          database: database, 
          usermodel: userModel,
          chatRoom: chatRoom,
          chatId: widget.chatId),
        height: SlidingPopUpHeight.half);
}
