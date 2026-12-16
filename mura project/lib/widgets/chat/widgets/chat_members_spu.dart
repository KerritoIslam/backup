import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/chatroom.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/widgets/search_text_field.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart' as sp;

import 'package:mura/widgets/chat/main_page_content/widgets/invite/widgets/believer_group_listtile.dart';
import 'package:mura/widgets/text_display.dart';

class ChatMembersSPU extends StatefulWidget {
  const ChatMembersSPU({
    super.key,
    required this.database,
    required this.chatId,
    required this.usermodel,
    required this.chatRoom});

  final Database database;
  final ChatRoom chatRoom;
  final UserModel usermodel;
  final String chatId;

  @override
  State<ChatMembersSPU> createState() => _ChatMembersSPUState();
}

class _ChatMembersSPUState extends State<ChatMembersSPU> {
  List<String> isSure = [];
  late FocusNode _focusNode;
  late FocusNode _nameFocusNode;
  late final TextEditingController _nameController;
  String searchKey = "";

  @override
  void initState() {
    _focusNode = FocusNode();
    _nameFocusNode = FocusNode();
    String title = widget.chatRoom.title.length > 50 ? widget.chatRoom.title.substring(0, 50) : widget.chatRoom.title;
    _nameController = TextEditingController(text: widget.chatRoom.hasTitle ? title: "");
    _focusNode.addListener(() => setState(() {}));
    _nameFocusNode.addListener(() => setState(() {}));
    super.initState();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool get _isSearching => _focusNode.hasFocus;

  @override
  Widget build(BuildContext context) {
    bool isAdmin = false;
    if (widget.chatRoom.chatContainsAuthor) {
      isAdmin = widget.chatRoom.author == widget.usermodel.userId;
    } else {
      if (widget.chatRoom.participants.isNotEmpty) {
        String author = widget.chatRoom.participants.first;
        isAdmin = author == widget.usermodel.userId;
      }
    }
    return DatabaseWidget(
      databaseCall: widget.database.getUserInfoStream(userId: widget.usermodel.userId),
      pageGenerator: (userData) {
        UserInfo currentUserInfo = UserInfo.fromMap(userData);
        Iterable<String> remaningbelievers = currentUserInfo.believersList?.where((id) => !widget.chatRoom.participants.contains(id)) ?? [];
        Iterable<String> currentData = widget.chatRoom.participants.followedBy(_isSearching ? remaningbelievers : []);
        return Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              sp.Space(),
              if (widget.chatRoom.isGroupChat && isAdmin) _searchbelieverTextField,
              Expanded(
                child: ListView(
                  shrinkWrap: true,
                  children: <Widget>[
                    sp.Space(spacing: sp.Spacing.xlarge),
                    if (widget.chatRoom.isGroupChat && isAdmin)
                      SectionContainer(
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
                          leading: SizedBox(
                            width: Dimensions.SMALL_AVATAR_HEIGHT,
                            child: Icon(
                              _nameFocusNode.hasFocus ? Icons.edit : Icons.group,
                              size: Dimensions.MEDIUM_ICON_SIZE,
                              color: AppColors.feintDark),
                          ),
                          title: TextField(
                            focusNode: _nameFocusNode,
                            controller: _nameController,
                            maxLength: 50,
                            buildCounter: (context, {required currentLength, required isFocused, required maxLength}) => null,
                            decoration: InputDecoration(
                              hintStyle: TextStyle(color: AppColors.feintDark),
                              border: InputBorder.none,
                              hint: TextDisplay(text: AppLanguage.customGroupName),
                            ),
                            onEditingComplete: () {
                              widget.database.updateChatTitle(chatId: widget.chatId, title: _nameController.text);
                              _nameFocusNode.unfocus();
                            },
                          ),
                        ),
                      ),
                    ]
                    .followedBy(currentData
                      .map((memberId) => DatabaseWidget(
                          databaseCall: widget.database.getUserInfoStream(userId: memberId),
                          pageGenerator: (memberData) {
                            UserInfo memberInfo = UserInfo.fromMap(memberData, userId: memberId);
                            if (searchKey.isNotEmpty && 
                              memberInfo.firstNameLower.contains(searchKey) || 
                              memberInfo.lastNameLower.contains(searchKey)) {
                                return BelieverGroupListTile(
                                  onTapTile: () => Navigation.openProfile(context, userId: memberId, startPageIndex: 1),
                                  isSesh: false,
                                  title: memberInfo.generateFullName(andTitle: true,abbreviatedTitle: true),
                                  avatarUrl: memberInfo.avatar,
                                  trailing: (widget.chatRoom.isGroupChat && isAdmin)
                                      ? _addLeaveRemoveButton(memberInfo)
                                      : SizedBox.shrink(),
                                );
                            }
                            return SizedBox.shrink();
                          },
                          downloadMethod: DownloadMethod.stream)))
                    .toList()
                ),
              ),
            ],
          ),
        );
      },
      downloadMethod: DownloadMethod.stream);
  }

  Widget get _searchbelieverTextField {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
        child: SearchTextField(
          hinttext: AppLanguage.addYourbelievers,
          onSearch: (searchText) => setState(() => searchKey = searchText.toLowerCase()),
          focusNode: _focusNode,
        ),
      );
    }

    Widget _addLeaveRemoveButton(UserInfo member) {
      bool isAdded = !widget.chatRoom.participants.contains(member.userId);
      return BaseButton(
      height: 30,
      width: 70,
      rounding: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
      border: isAdded ? Border.all(color: AppColors.feintDark, width: 1) : null,
      color: isAdded ? AppColors.white : AppColors.stopAccent,
      onTap: () => (isAdded) ? _addOnTap(member) : _removeLeaveOnTap(member),
      child: TextDisplay(
              text: isAdded 
               ? AppLanguage.add
               : (isSure.contains(member.userId)) 
                  ? AppLanguage.sure
                  : (member.userId == widget.usermodel.userId) ? AppLanguage.leave : AppLanguage.remove,
              fontSize: FontSize.large,
              fontColor: isAdded ? FontColor.black : FontColor.white,
            ),
    );
    }

  void _addOnTap(UserInfo member) {
    setState(() {
      widget.chatRoom.participants.add(member.userId);
    });
    widget.database.addUserTochat(chatId: widget.chatId, userToAddId: member.userId);
    String content = "${widget.usermodel.firstName} ${AppLanguage.added} ${member.firstName}";
    final chatmessage = ChatMessage(
      author: widget.usermodel.userId, 
      content: content, 
      datetime: TimeStamp.now(), 
      isInformationLine: true).toMap();
    widget.database.uploadChatMessage(chatId: widget.chatId, message: chatmessage, onDone: (docId) {});
  }

  void _removeLeaveOnTap(UserInfo member) {
    if (isSure.contains(member.userId)) {
      setState(() {
        widget.chatRoom.participants.remove(member.userId);
        isSure.remove(member.userId);
      });
      if (member.userId == widget.usermodel.userId) {
        Navigator.pop(context);
        Navigator.pop(context);
        widget.database.removeUserFromChat(chatId: widget.chatId, userToRemoveId: member.userId);
        return;
      }
      widget.database.removeUserFromChat(chatId: widget.chatId, userToRemoveId: member.userId, isExpelled: true);
      String content = "${widget.usermodel.firstName} removed ${member.firstName}";
      ChatMessage chatmessage = ChatMessage(
        author: widget.usermodel.userId, 
        content: content, 
        datetime: TimeStamp.now(), 
        isInformationLine: true);
      widget.database.uploadChatMessage(chatId: widget.chatId, message: chatmessage.toMap(),
      onDone: (docId) {
        chatmessage.id = docId;
      });
    } else {
      setState(() => isSure.add(member.userId)); 
      Future.delayed(Duration(seconds: 5), () => setState(() => isSure.remove(member.userId)));
    }
  }
}
