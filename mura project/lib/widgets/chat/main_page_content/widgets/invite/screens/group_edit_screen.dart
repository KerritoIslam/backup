import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/invitable_group.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/widgets/believer_group_listtile.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/widgets/search_text_field.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';

class GroupEditScreen extends StatefulWidget {
  final InviteGroup group;
  final UserInfo currentUserInfo;
  final bool isSesh;
  final List<String> expelled;
  final Function() refreshStatusCallback;

  const GroupEditScreen({
    required this.group,
    required this.currentUserInfo,
    required this.isSesh,
    required this.expelled,
    required this.refreshStatusCallback,
    super.key,
  });

  @override
  State<GroupEditScreen> createState() => _GroupEditScreenState();
}

class _GroupEditScreenState extends State<GroupEditScreen> {
  List<UserInfo> _allbelieverList = [];
  List<UserInfo> _believersList = [];
  List<UserInfo> _believersListFiltered = [];
  final _listTileHeight = 60.0;
  final _trailingButtonHeight = 30.0;
  String _isLoadingUserId = '';
  bool _hasLoadedbelievers = false;
  final FocusNode _focusNode = FocusNode();

  @override
  dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.transparent,
      body: GlassContainer(
        child: FutureBuilder(
          future: _hasLoadedbelievers ? null : _loadbelievers(),
          builder: (context, snapshot) {
            return snapshot.connectionState == ConnectionState.waiting
                ? Center(
                    child: LoadingIndicator(),
                  )
                : SafeArea(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            TappableContainer(
                              onTap: () => Navigator.pop(context),
                              height: _listTileHeight,
                              width: _listTileHeight * 5 / 6,
                              alignment: Alignment.centerRight,
                              child: Text(
                                String.fromCharCode(Icons.arrow_back_ios.codePoint),
                                style: TextStyle(
                                  inherit: false,
                                  color: AppColors.white,
                                  fontSize: FontSize.huge.fontSize,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: Icons.arrow_back_ios.fontFamily,
                                  package: Icons.arrow_back_ios.fontPackage,
                                ),
                              ),
                            ),
                            Expanded(
                              child: SearchTextField(
                                focusNode: _focusNode,
                                hinttext: AppLanguage.addVillagers,
                                onSearch: (value) {
                                  setState(() {
                                    _believersListFiltered = _believersList
                                        .where((user) =>
                                            user.firstName
                                                .toString()
                                                .toLowerCase()
                                                .contains(value.toLowerCase()) ||
                                            user.lastName
                                                .toString()
                                                .toLowerCase()
                                                .contains(value.toLowerCase()) ||
                                            (AppMethods.titleStringFromConstant((user.title)))
                                                .toString()
                                                .toLowerCase()
                                                .contains(value.toLowerCase()))
                                        .toList();
                                  });
                                },
                              ),
                            ),
                            Space(spacing: Spacing.small),
                          ],
                        ),
                        Space(spacing: Spacing.small),
                        SectionContainer(
                          height: _listTileHeight,
                          width: double.infinity,
                          child: Row(children: [
                            Padding(
                              padding: EdgeInsets.only(left: Dimensions.NORMAL_MARGIN),
                              child: TextDisplay(
                                text: widget.group.title,
                                fontSize: FontSize.xlarge,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Spacer(),
                            TextDisplay(
                              text:
                                  '${widget.group.members.length.toString()} ${AppLanguage.villagers}  ',
                              fontSize: FontSize.small,
                              fontColor: FontColor.feint,
                            ),
                          ]),
                        ),
                        AnimatedContainer(
                          height: _listTileHeight * (widget.group.members.length),
                          duration: Duration(milliseconds: 300),
                          child: Column(children: [
                            ...widget.group.members.map(
                              (memberId) => BelieverGroupListTile(
                                title: _getTitleFromId(memberId),
                                avatarUrl: _getAvatarFromId(memberId),
                                isSesh: widget.isSesh,
                                trailing: _addRemoveButton(memberId, false),
                              ),
                            )
                          ]),
                        ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: _believersListFiltered.length,
                            itemBuilder: (context, i) {
                              String username;
                              if (_believersListFiltered[i].title.isNotEmpty) {
                                username =
                                    "${AppMethods.titleStringFromConstant(_believersListFiltered[i].title)} ${_believersListFiltered[i].firstName} ${_believersListFiltered[i].lastName}";
                              } else {
                                username =
                                    "${_believersListFiltered[i].firstName} ${_believersListFiltered[i].lastName}";
                              }
                              String userId = _believersListFiltered[i].userId;
                              String avatarUrl = _believersListFiltered[i].avatar;
                              return BelieverGroupListTile(
                                title: username,
                                avatarUrl: avatarUrl,
                                isSesh: widget.isSesh,
                                trailing: _addRemoveButton(userId, true),
                              );
                            },
                          ),
                        )
                      ],
                    ),
                  );
          },
        ),
      ),
    );
  }

  BaseButton _addRemoveButton(String userId, bool isAdd) {
    return BaseButton(
      height: 30,
      width: 70,
      rounding: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
      border: isAdd ? Border.all(color: AppColors.feintDark, width: 1) : null,
      color: isAdd ? AppColors.white : AppColors.stopAccent,
      onTap: () {
        isAdd ? _addGroupMember(userId) : _deleteGroupMember(userId);
      },
      child: _isLoadingUserId == userId
          ? SizedBox(
              height: _trailingButtonHeight / 2,
              width: _trailingButtonHeight / 2,
              child: FittedBox(
                  child: CircularProgressIndicator(
                color: isAdd ? AppColors.deepmainAccent : AppColors.deepStopAccent,
              )))
          : TextDisplay(
              text: isAdd ? AppLanguage.add : AppLanguage.remove,
              fontSize: FontSize.large,
              fontColor: isAdd ? FontColor.black : FontColor.white,
            ),
    );
  }

  Future<void> _loadbelievers() async {
    final database = Database(userId: widget.currentUserInfo.userId);
    _allbelieverList = await database.getInviteUsers(
      believers: widget.currentUserInfo.believersList!,
      activeMembers: [],
      expelled: widget.expelled,
    );
    _believersList = [];
    for (var fol in _allbelieverList) {
      var contain = widget.group.members.where((element) => (element == fol.userId));
      if (contain.isEmpty) _believersList.add(fol);
    }
    _believersListFiltered = _believersList;
    _hasLoadedbelievers = true;
  }

  Future<void> _addGroupMember(String userIdToAdd) async {
    setState(() {
      _isLoadingUserId = userIdToAdd;
    });
    final database = Database(userId: widget.currentUserInfo.userId);
    await database.addGroupMember(
        groupId: widget.group.groupId,
        userIdToAdd: userIdToAdd,
        isSesh: widget.isSesh,
        onDone: () {
          setState(() {
            widget.group.members.add(userIdToAdd);
            _believersListFiltered.removeWhere((element) => element.userId == userIdToAdd);
            _believersList.removeWhere((element) => element.userId == userIdToAdd);
            _isLoadingUserId = '';
          });
          widget.refreshStatusCallback();
        });
  }

  Future<void> _deleteGroupMember(String userID) async {
    setState(() {
      _isLoadingUserId = userID;
    });
    final database = Database(userId: widget.currentUserInfo.userId);
    await database.deleteGroupMember(
        groupId: widget.group.groupId,
        userIdToRemove: userID,
        isSesh: widget.isSesh,
        onDone: () {
          setState(() {
            widget.group.members.remove(userID);
            // _hasLoadedbelievers = false;
            _believersList.add(_allbelieverList.firstWhere((element) => element.userId == userID));
            _isLoadingUserId = '';
          });
          widget.refreshStatusCallback();
        });
  }

  String _getTitleFromId(String id) {
    for (var fol in _allbelieverList) {
      if (fol.userId == id) {
        String username;
        String title = AppMethods.titleStringFromConstant(fol.title);
        if(title.isNotEmpty) title = '$title ';
        if (fol.title.isNotEmpty) {
          username =
              "$title${fol.firstName} ${fol.lastName}";
        } else {
          username = "${fol.firstName} ${fol.lastName}";
        }
        return username;
      }
    }
    return '';
  }

  String _getAvatarFromId(String id) {
    for (var fol in _allbelieverList) {
      if (fol.userId == id) {
        return fol.avatar;
      }
    }
    return '';
  }
}
