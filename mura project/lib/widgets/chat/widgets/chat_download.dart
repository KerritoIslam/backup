import 'package:flutter/material.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chat_member.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/chatroom.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/widgets/chat/main_page_content/main_page_content.dart';
import 'package:mura/widgets/chat/prop_model.dart';
import 'package:mura/widgets/database_widget.dart';

class ChatDownload extends StatefulWidget {
  const ChatDownload({
    super.key,
    required this.propModel,
    required this.bcastedPoll,
    required this.nextPoll,
    required this.onPollChange,
    this.filterTag,
    this.isHeadVisible,
    this.lastOpened,
    this.hasFilter,
  });
  
  final PropModel1 propModel;
  final ValueNotifier<bool>? hasFilter;
  final DateTime? lastOpened;
  final ChatFilter? filterTag;
  final ValueNotifier<bool>? isHeadVisible;
  final ProgramPoll? bcastedPoll;
  final ProgramPoll? nextPoll;
  final Function(ProgramPoll) onPollChange;

  @override
  State<ChatDownload> createState() => _ChatDownloadState();
}


class _ChatDownloadState extends State<ChatDownload> {
  bool hasUnreadMessgaes = true;
  List<TaggedMember> taggedMembers = [];

  late UserModel userModel;
  late Database database;

  late final TextEditingController controller;

  @override
  void initState() {
    controller = TextEditingController();
    AppPreferences.getChatUnsendMessageContent(widget.propModel.chatId)
    .then((value) {
      if (value != null) {
        controller.text = value;
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    bool isSeshProgram = widget.propModel.chatType.isSeshOrProgram;
    return DatabaseWidget(
      databaseCall: isSeshProgram
          ? database.getSeshProgramChat(chatId: widget.propModel.chatId)
          : database.getChatRoomStream(widget.propModel.chatId),
      assignId: true,
      downloadMethod: DownloadMethod.stream,
      pageGenerator: (Map<String, dynamic> chatData) {
        ChatRoom chatRoom = ChatRoom.fromMap(chatData);
        widget.propModel.isMuraChat = chatRoom.isMuraChat;
        widget.propModel.authorId = chatRoom.author;
        return DatabaseWidget(
          databaseCall: isSeshProgram
              ? database.getChatParticipant(chatId: widget.propModel.chatId, memberId: userModel.userId)
              : database.getChatInfoStream(widget.propModel.chatId, userModel.userId),
          assignId: true,
          pageGenerator: (rawData) {
            if (isSeshProgram) {
              return _mainPageContent(
                currentMemberInfo: ChatMemberInfo.fromMap(rawData),
                chatroom: chatRoom,
                );
            }
            return _mainPageContent(
            currentParticipantInfo: ParticipantInfo.fromMap(rawData),
            chatroom: chatRoom,
            );
          },
          downloadMethod: DownloadMethod.stream);
        }
    );
  }

  Widget _mainPageContent({
    required ChatRoom chatroom,
    ChatMemberInfo? currentMemberInfo,
    ParticipantInfo? currentParticipantInfo,
  }) => ChatMainPageContent(
      propModel: widget.propModel,
      removeTag : removeTag,
      cleanTaggedMembers: cleanTaggedMembers,
      tagMember: tagMember,
      lastOpened: widget.lastOpened ?? currentMemberInfo?.lastOpened ?? currentParticipantInfo?.lastOpened ?? DateTime.now(),
      filterTag: widget.filterTag,
      taggedMembers: taggedMembers,
      hasFilter: widget.hasFilter,
      isHeadVisible: widget.isHeadVisible,
      chatRoom: chatroom,
      currentMemberInfo: currentMemberInfo,
      currentParticipantInfo: currentParticipantInfo,
      currentUser: userModel.userId,
      onDropDownChange: (String value) => setState(() => controller.text = value),
      controller: controller,
      bcastedPoll: widget.bcastedPoll,
      nextPoll: widget.nextPoll,
      onPollChange: widget.onPollChange,
    );

  void tagMember(TaggedMember value) => taggedMembers.add(value);

  void cleanTaggedMembers() => taggedMembers.clear();

  void removeTag(String tag){
    List<TaggedMember> copy = List.from(taggedMembers);
    copy.removeWhere((element) => element.tag == tag);
    taggedMembers = copy;
  }
}