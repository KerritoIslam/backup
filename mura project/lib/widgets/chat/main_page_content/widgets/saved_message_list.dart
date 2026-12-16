import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/utils/chat_types.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/widgets/search_text_field.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/saved_message_chat_bubble.dart';
import 'package:mura/widgets/database_widget.dart';

class SavedMessageList extends StatefulWidget {
  const SavedMessageList(
      {super.key,
      this.controller,
      this.chatType,
      this.chatId,
      this.isNote = false,
      this.selectedMessageId});

  final TextEditingController? controller;
  final ChatType? chatType;
  final String? chatId;
  final bool isNote;
  final String? selectedMessageId;

  @override
  State<SavedMessageList> createState() => _SavedMessageListState();
}

class _SavedMessageListState extends State<SavedMessageList> {
  String searchQuery = "";
  final FocusNode _focusNode = FocusNode();

  @override
  dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    return DatabaseWidget(
      databaseCall: database.getUserSavesMessages(),
      assignId: true,
      isDownloadingCollection: true,
      downloadMethod: DownloadMethod.stream,
      pageGenerator: pageGenerator,
    );
  }

  Widget pageGenerator(Map<String, dynamic> rawData) {
    List<Map<String, dynamic>> content = rawData[AppConstants.content] ?? [];
    List<SavedScheduledMessages> messages = content
      .map((json) => SavedScheduledMessages.fromMap(json))
      .where((message) {
        String chatContent = message.chatMessage.content.toLowerCase();
        if (!chatContent.contains(searchQuery)) return false;
        return true;
        })
      .toList();
    double spuHeight = MediaQuery.of(context).size.height * .95;
    double upperMargin = 94;
    return SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(
                  left: Dimensions.NORMAL_MARGIN,
                  right: Dimensions.NORMAL_MARGIN,
                  top: Dimensions.SLIM_NORMAL_MARGIN),
                child: SearchTextField(
                  focusNode: _focusNode,
                  hinttext: AppLanguage.searchSavedMessages,
                  onSearch: (value) => setState(() => searchQuery = value),
                )),
            SizedBox(
              height: spuHeight - upperMargin,
              child: ListView(
                children: messages
                  .map((message) => SendLaterMessageChatBubble(
                      chatId: widget.chatId,
                      message: message,
                      chatType: widget.chatType,
                      controller: widget.controller,
                      isNote: widget.isNote,
                      isSelected: message.id == widget.selectedMessageId,
                    ))
                  .toList(),
                )
              ),
          ],
      ),
    );
  }
}
