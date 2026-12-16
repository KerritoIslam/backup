import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chatroom.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/loading_shimmer_tile.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/widgets/believer_group_listtile.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/widgets/search_text_field.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class BelieversSelectList extends StatefulWidget {
  const BelieversSelectList({super.key});

  @override
  State<BelieversSelectList> createState() => _BelieversSelectListState();
}

class _BelieversSelectListState extends State<BelieversSelectList> {
  List<String> selectedIdList = [];
  late Database database;
  late UserModel userModel;
  final FocusNode _focusNode = FocusNode();
  String filterQuery = "";
  bool isGroupNameEnterState = false;

  @override
  dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    return Column(
      children: [
        Space(spacing: Spacing.xsmall),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Dimensions.XLARGE_MARGIN,
            vertical: Dimensions.SLIM_MARGIN,
          ),
          child: _searchbelieverTextField,
        ),
        Space(),
        DatabaseWidget(
            databaseCall: database.getUserInfoStream(userId: userModel.userId),
            pageGenerator: (rawData) {
              UserInfo userInfo = UserInfo.fromMap(rawData);
              return Expanded(
                child: ListView(
                  children: (userInfo.believersList ?? [])
                      .where((believerId) => believerId != userModel.userId && believerId.isNotEmpty)
                      .map((believerId) => _believerListTile(believerId))
                      .toList(),
                ),
              );
            },
            downloadMethod: DownloadMethod.stream),
        if (isGroupNameEnterState)
          Padding(
            padding: EdgeInsets.only(
                top: Dimensions.XLARGE_MARGIN,
                left: Dimensions.XLARGE_MARGIN,
                right: Dimensions.XLARGE_MARGIN,
                bottom: Dimensions.NORMAL_MARGIN),
            child: TextField(
              autofocus: true,
              style: TextStyle(fontSize: FontSize.large.fontSize, color: FontColor.primary.color),
              maxLength: 50,
              buildCounter: (context, {required currentLength, required isFocused, required maxLength}) => null,
              decoration: InputDecoration(
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(right: 4, left: 5),
                  child: Text(
                    String.fromCharCode(Icons.edit.codePoint),
                    style: TextStyle(
                        color: AppColors.textFieldHint,
                        fontWeight: FontWeight.bold,
                        fontSize: Dimensions.MEDIUM_SMALL_ICON_SIZE,
                        fontFamily: Icons.edit.fontFamily,
                        package: Icons.edit.fontPackage),
                  ),
                ),
                prefixIconConstraints: BoxConstraints(),
                contentPadding: EdgeInsets.all(0),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
                    borderSide: BorderSide(color: AppColors.textFieldHint)),
                filled: true,
                fillColor: AppColors.textField,
                hintText: AppLanguage.customGroupName,
                hintStyle: TextStyle(color: FontColor.hintText.color),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
                  borderSide: BorderSide(color: AppColors.textFieldHint),
                ),
              ),
              onSubmitted: (groupName) async => await database.createChat(
                  userIds: selectedIdList,
                  title: groupName,
                  onDone: (newchatId) {
                    Navigator.pop(context);
                    Navigation.openChat(context, chatId: newchatId);
                  },
                ),
            ),
          )
        else Visibility(
          visible: selectedIdList.isNotEmpty,
          child: Padding(
            padding: EdgeInsets.only(
                top: Dimensions.XLARGE_MARGIN,
                left: Dimensions.XLARGE_MARGIN,
                right: Dimensions.XLARGE_MARGIN,
                bottom: Dimensions.NORMAL_MARGIN),
            child: SaveButton(
              onTap: createChat,
              text: AppLanguage.contact,
            ),
          ),
        ),
      ],
    );
  }

  Widget get _searchbelieverTextField => SearchTextField(
      hinttext: AppLanguage.contactYourbelievers,
      onSearch: (filter) => setState(() {
        filterQuery = filter;
      }),
      focusNode: _focusNode,
    );

  Widget _believerListTile(String believerId) => DatabaseWidget(
      databaseCall: database.getUserInfoStream(userId: believerId),
      loadingIndicator: LoadingShimmerListtiles(count: 1, tralingWidth: 30),
      pageGenerator: (rawData) {
        UserInfo believerInfo = UserInfo.fromMap(rawData);
        if (believerInfo.firstName.contains(filterQuery) ||
            believerInfo.lastName.contains(filterQuery)) {
          return BelieverGroupListTile(
            title: believerInfo.fullName,
            avatarUrl: believerInfo.avatar,
            isSesh: false,
            trailing: Checkbox(
              value: selectedIdList.contains(believerId),
              onChanged: (value) {
                setState(() {
                  if (selectedIdList.contains(believerId)) {
                    selectedIdList.remove(believerId);
                  } else {
                    selectedIdList.add(believerId);
                  }
                });
              },
            ),
          );
        }
        return SizedBox.shrink();
      },
      downloadMethod: DownloadMethod.stream);

  void createChat() async {
    bool isGroup = selectedIdList.length > 1;
    if (isGroup) {
      setState(() {
        isGroupNameEnterState = true;
      });
    } else {
      AppDialog.loadingDialog(context);
      String otherId = selectedIdList.first;
      
      await database.otherUserChattingWithCurrentUser(otherId)
      .then((chatData) async {
        if (chatData == null) {
          await database.createChat(
            userIds: selectedIdList,
            onDone: (chatId) {
              Navigator.pop(context);
              Navigator.pop(context);
              Navigation.openChat(context, chatId: chatId);
            });
        } else {
          ChatRoom chatroom = ChatRoom.fromMap(chatData);
          if (chatroom.participants.contains(userModel.userId)) {
            Navigator.pop(context);
            Navigator.pop(context);
            Navigation.openChat(context, chatId: chatroom.chatId);
          } else {
            await database.addUserTochat(
                userToAddId: userModel.userId, chatId: chatroom.chatId);
          }
        }
      });
    }
  }
}
