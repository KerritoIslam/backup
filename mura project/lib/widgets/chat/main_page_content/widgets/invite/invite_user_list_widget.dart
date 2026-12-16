import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/invitable_group.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/chat/chatmember_list/widgets/chat_member_row/widgets/program_expel_icon.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/loading_shimmer_tile.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/widgets/believer_group_listtile.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/widgets/search_text_field.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class UserListView extends StatefulWidget {
  final List<String> participants;
  final UserInfo currentUserInfo;
  final int groupsCount;
  final dynamic seshProgram;
  final String authorId;
  final Function(dynamic)? onProgramChanged;
  final bool isSesh;
  final bool isExpel;
  final bool isHealthCard;
  final Function(UserInfo userInfo)? onExpel;
  final Function(UserInfo userInfo)? onHC;

  const UserListView({
    required this.participants,
    required this.currentUserInfo,
    required this.groupsCount,
    required this.seshProgram,
    required this.authorId,
    this.onProgramChanged,
    this.isExpel = false,
    this.isHealthCard = false,
    this.onExpel,
    this.onHC,
    super.key,
    required this.isSesh,
  });

  @override
  State<UserListView> createState() => _UserListViewState();
}

class _UserListViewState extends State<UserListView> {
  late Database database;
  late final FocusNode _searchFocusNode;
  late InviteGroups _userInviteGroups;
  late final ValueNotifier<String?> _searchValueNotifier;
  final Set<String> _removedMembers = {};
  bool _addGroupTextFieldVisible = false;
  bool _addingGroup = false;
  String _deletingGroup = '';
  bool _editMode = false;
  bool _sgMode = false;
  bool _invitingGroup = false;
  bool _hasSGInvitePending = false;
  bool _shownSGDialog = false;
  String? _invitingSG;

  late final PaginationDataService _invitePaginationService;
  

  @override
  initState() {
    super.initState();
    _searchFocusNode = FocusNode();
    _userInviteGroups = InviteGroups();
    _searchValueNotifier = ValueNotifier<String?>(null)
        ..addListener(() {
          if (_searchValueNotifier.value?.isNotEmpty ?? false) {
            _userInviteGroups.setFilterQuery(_searchValueNotifier.value!);
          }
        });
    database = Database(userId: widget.currentUserInfo.userId);
    database.fetchInviteGroups(isSesh: widget.isSesh).then((value) => _userInviteGroups = value);

    _invitePaginationService = PaginationDataService(
      data: [],
      itemsPerPage: 30);
    
    database.getInviteUsers(
      believers: widget.currentUserInfo.believersList!,
      activeMembers: widget.participants,
      expelled: widget.seshProgram.expelled ?? [],
    ).then((userList) {
      userList.sort(_comparator);
      _invitePaginationService.didChangeDependencies(userList);
    });
    
    if (widget.seshProgram is Program) {
      _hasSGInvitePending =
          (widget.seshProgram as Program).invitedSpecialGuest != null &&
              (widget.seshProgram as Program).invitedSpecialGuest!.isNotEmpty;
      _hasSGInvitePending |=
          (widget.seshProgram as Program).specialGuest != null &&
              (widget.seshProgram as Program).specialGuest!.isNotEmpty;
    }
  }

  @override
  dispose() {
    _searchFocusNode.dispose();
    _searchValueNotifier.dispose();
    _invitePaginationService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final extraViewInsetBottom = MediaQuery.of(context).viewInsets.bottom * 0.158;
    return Expanded(
      child: Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: AppColors.transparent,
          body: Stack(
            children: [
              Column(
                children: [
                  SizedBox(height: extraViewInsetBottom),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Dimensions.XLARGE_MARGIN,
                      vertical: Dimensions.SLIM_MARGIN,
                    ),
                    height: Dimensions.LIST_TILE_HEIGHT,
                    child: _searchbelieverTextField,
                  ),
                  Space(
                    spacing: Spacing.small,
                  ),
                  AnimatedContainer(
                    height: _addGroupTextFieldVisible ? Dimensions.LIST_TILE_HEIGHT : 0,
                    duration: Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: SectionContainer(
                      padding: EdgeInsets.symmetric(
                        horizontal: Dimensions.XLARGE_MARGIN,
                        vertical: Dimensions.SLIM_MARGIN,
                      ),
                      height: Dimensions.LIST_TILE_HEIGHT,
                      child: Row(
                        children: [
                          Expanded(child: _addGroupTextField(context)),
                          if (_addingGroup)
                            Container(
                                height: Dimensions.LIST_TILE_HEIGHT - 40,
                                width: Dimensions.LIST_TILE_HEIGHT - 40,
                                margin: EdgeInsets.only(right: Dimensions.NORMAL_MARGIN),
                                alignment: Alignment.center,
                                child: LoadingIndicator())
                        ],
                      ),
                    ),
                  ),
                  Space(spacing: Spacing.small),
                  Column(
                    children: [
                      if (widget.isExpel)
                        ...widget.participants
                          .where((memberId) => !_removedMembers.contains(memberId))
                          .map((memberId) => DatabaseWidget(
                            databaseCall: database.getUserInfoStream(userId: memberId),
                            pageGenerator: (userData) {
                              UserInfo member = UserInfo.fromMap(userData);
                              return ValueListenableBuilder<String?>(
                                valueListenable: _searchValueNotifier,
                                builder: (context, keyword, child) {
                                  if ((keyword?.isNotEmpty ?? false) && (member.firstName.toLowerCase().contains(keyword!) || member.lastName.toLowerCase().contains(keyword))) {
                                    return SizedBox.shrink();
                                  }
                                  return BelieverGroupListTile(
                                    avatarUrl: member.avatar,
                                    title: '${member.firstName} ${member.lastName}',
                                    isSesh: false,
                                    isEdit: false,
                                    isGroup: false,
                                    trailing: ProgramExpelIcon(
                                      onExpel: () => setState(() {
                                        _removedMembers.add(memberId);
                                        widget.onExpel?.call(member);
                                      })));
                                });
                            },
                            downloadMethod: DownloadMethod.stream))
                      else if (widget.isHealthCard)
                        ...widget.participants
                          .where((memberId) => !_removedMembers.contains(memberId))
                          .map((memberId) => DatabaseWidget(
                            databaseCall: database.getUserInfoStream(userId: memberId),
                            pageGenerator: (userData) {
                              UserInfo member = UserInfo.fromMap(userData);
                              return ValueListenableBuilder<String?>(
                                valueListenable: _searchValueNotifier,
                                builder: (context, keyword, child) {
                                  if ((keyword?.isNotEmpty ?? false) && (member.firstName.toLowerCase().contains(keyword!) || member.lastName.toLowerCase().contains(keyword))) {
                                    return SizedBox.shrink();
                                  }
                                  return BelieverGroupListTile(
                                    avatarUrl: member.avatar,
                                    title: '${member.firstName} ${member.lastName}',
                                    isSesh: false,
                                    isEdit: false,
                                    isGroup: false,
                                    trailing: SizedBox.shrink(),
                                    onTapTile: () {
                                      setState(() {
                                        widget.onHC?.call(member);
                                      });
                                    },);
                                });
                            },
                            downloadMethod: DownloadMethod.stream))
                      else ..._userInviteGroups.groups.map((group) => BelieverGroupListTile(
                            avatarUrl: '',
                            title: group.title,
                            isSesh: widget.isSesh,
                            isEdit: _editMode,
                            isGroup: true,
                            trailing: _editMode
                                ? IconButton(
                                    onPressed: () async {
                                      await _deleteGroup(context, group);
                                      setState(() {
                                        _editMode = false;
                                      });
                                    },
                                    icon: _deletingGroup == group.groupId
                                        ? LoadingIndicator(color: AppColors.stopAccent)
                                        : Icon(
                                            Icons.delete,
                                            color:AppColors.stopAccent,
                                            size: Dimensions.MEDIUM_ICON_SIZE))
                                : group.members.length < 2 || _sgMode
                                    ? SizedBox.shrink()
                                    : _inviteButtonGroup(group),
                            onEditDone: () => setState(() {
                              _editMode = false;
                            }),
                            onTapGroup: () => Navigation.goToGroupEditScreens(
                                context,
                                group: group,
                                currentUserInfo: widget.currentUserInfo,
                                isSesh: widget.isSesh,
                                expelled: widget.seshProgram.expelled ?? [],
                                requestStatusCallBack: () =>
                                    group.checkAllMembersAreInvited(
                                        seshProgramId: widget.seshProgram.id,
                                        chatMembers: widget.participants)),
                          )),
                    ],
                  ),
                  if (!widget.isExpel && !widget.isHealthCard)
                    Expanded(
                      child: InfiniteScrollListView<UserInfo>(
                        paginationService: _invitePaginationService,
                        loadingIndicator: LoadingShimmerListtiles(count: _getbelieverListCount),
                        itemBuilder: (user, index, dataList) {
                          return ValueListenableBuilder<String?>(
                            valueListenable: _searchValueNotifier,
                            builder: (context, keyword, child) {
                              if ((keyword?.isNotEmpty ?? false) && (user.firstName.toLowerCase().contains(keyword!) || user.lastName.toLowerCase().contains(keyword))) {
                                return SizedBox.shrink();
                              }
                            String username = user.title.isNotEmpty
                                ? "${AppMethods.titleStringFromConstant(user.title)} ${user.firstName} ${user.lastName}"
                                : "${user.firstName} ${user.lastName}";
                            String avatarUrl = user.avatar;
                            String userId = user.userId;

                            return BelieverGroupListTile(
                              title: username,
                              avatarUrl: avatarUrl,
                              isSesh: widget.isSesh,
                              isSG: _sgMode,
                              isLoading: _invitingSG == userId,
                              showSGTag: _sgMode && (((widget.seshProgram as Program).specialGuest ?? '') == userId),
                              alreadyInvited: _sgMode
                                  ? widget.seshProgram.userIsInvitedSG(userId)
                                  : (user.isInvitedTo(widget.seshProgram.id,
                                      isSeshInvite: widget.seshProgram is Sesh)),
                              trailing: _sgMode && _hasSGInvitePending
                                  ? (widget.seshProgram.userIsInvitedSG(userId)
                                      ? null
                                      : SizedBox.shrink())
                                  : null,
                              onInvite: () {
                                _sgMode ? _onInviteSG(userId) : _onInvite(userId);
                                if (!_sgMode) {
                                  user.addInvite(
                                      widget.seshProgram.id,
                                      widget.currentUserInfo.userId,
                                      widget.currentUserInfo.email,
                                      '',
                                      isSeshInvite: widget.seshProgram is Sesh);
                                }
                                setState(() {});
                              },
                            );
                        });
                      }),
                    )
                ],
              ),
              if (!widget.isExpel && !widget.isHealthCard)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: GlassContainer(
                    height: Dimensions.BOTTOM_BAR_HEIGHT,
                    border: Border.all(color: AppColors.transparent, width: 0),
                    rounding: BorderRadius.zero,
                    margin: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom - extraViewInsetBottom),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _editButton,
                        Space(spacing: Spacing.xlarge),
                        _addGroupButton,
                        Space(spacing: Spacing.xlarge),
                        IgnorePointer(
                          ignoring: widget.isSesh || widget.authorId != widget.currentUserInfo.userId,
                          child: Opacity(
                            opacity: widget.isSesh || widget.authorId != widget.currentUserInfo.userId ? 0 : 1,
                            child: _sgButton(context)),
                        )
                      ],
                    ),
                  ),
                ),
            ],
          ),
      ),
    );
  }

  Widget _inviteButtonGroup(InviteGroup group) => FutureBuilder(
        future: _invitingGroup
            ? null
            : group.allMembersInvited(
                seshProgramId: widget.seshProgram.id, chatMembers: widget.participants),
        builder: (context, snapshot) {
          bool? isInvited = snapshot.data as bool?;
          return GestureDetector(
            onTap: () async {
              if (isInvited == null) return;
              if (!isInvited!) {
                setState(() {
                  _invitingGroup = true;
                });
                await group.inviteAllMembers(
                    seshProgram: widget.seshProgram,
                    currentUserInfo: widget.currentUserInfo,
                    chatMembers: widget.participants, email: '', notes: '');
                await group.checkAllMembersAreInvited(
                    seshProgramId: widget.seshProgram.id, chatMembers: widget.participants);
                setState(() {
                  _invitingGroup = false;
                  isInvited = null;
                });
              } else {
                AppMethods.showToast(context, message: AppLanguage.alreadyInvited);
              }
            },
            child: Container(
              height: Dimensions.INVITE_BUTTON_HEIGHT,
              width: Dimensions.INVITE_BUTTON_WIDTH,
              decoration: BoxDecoration(
                color: isInvited == null || isInvited!
                    ? AppColors.feintDark
                    : AppColors.mainAccent,
                borderRadius: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
              ),
              alignment: Alignment.center,
              child: isInvited == null || _invitingGroup || !snapshot.hasData
                  ? SizedBox(
                      height: Dimensions.INVITE_BUTTON_HEIGHT * 0.6,
                      width: Dimensions.INVITE_BUTTON_HEIGHT * 0.6,
                      child: FittedBox(child: LoadingIndicator(color: AppColors.white)))
                  : TextDisplay(
                      text: isInvited! ? AppLanguage.invited : AppLanguage.invite,
                      fontColor: FontColor.white,
                      fontWeight: FontWeight.bold,
                      fontSize: FontSize.xlarge,
                    ),
            ),
          );
        });

  Widget _sgButton(context) => BaseButton(
        onTap: () => setState(() async {
          _sgMode = !_sgMode;
          if (!_shownSGDialog) {
            await AppDialog.messageDialog(context, message: AppLanguage.sgInvitePuContent);
          }
          _shownSGDialog = true;
        }),
        height: Dimensions.SG_HEIGHT,
        width: Dimensions.SG_WIDTH,
        rounding: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
        color: AppColors.white,
        child: TextDisplay(
          text: _sgMode ? AppLanguage.regular : AppLanguage.specialGuest,
          fontSize: FontSize.large,
          fontWeight: FontWeight.bold,
          fontColor: FontColor.black,
        ),
      );

  Future<void> _deleteGroup(context, InviteGroup group) async {
    setState(() {
      _deletingGroup = group.groupId;
    });
    final success = await database
        .deleteGroups(selectedGroups: [group.groupId], isSesh: widget.isSesh);
    if (success) {
      _userInviteGroups.removeGroupsById(group.groupId);
      setState(() {
        _deletingGroup = '';
      });
    }
  }

  Widget get _addGroupButton => BaseButton(
        onTap: () => setState(() {
          _addGroupTextFieldVisible = true;
          FocusScope.of(context).requestFocus(_searchFocusNode);
        }),
        height: Dimensions.GROUP_BUTTON_HEIGHT,
        width: Dimensions.GROUP_BUTTON_WIDTH,
        rounding: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
        color: AppColors.white,
        child: TextDisplay(
            text: AppLanguage.addGroup,
            fontSize: FontSize.large,
            fontWeight: FontWeight.bold),
      );

  Widget get _editButton => BaseButton(
        onTap: () => setState(() {
          _editMode = !_editMode;
        }),
        height: Dimensions.EDIT_BUTTON_HEIGHT,
        width: !_editMode ? Dimensions.EDIT_BUTTON_WIDTH : Dimensions.EDIT_BUTTON_WIDTH * 1.4,
        rounding: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
        color: AppColors.white,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
          child: TextDisplay(
              text: _editMode ? AppLanguage.cancel : AppLanguage.edit,
              fontSize: FontSize.large,
              fontWeight: FontWeight.bold),
        ),
      );
  int _comparator(UserInfo a, UserInfo b) {
    bool aStatus = !a.isInvitedTo(widget.seshProgram.id,isSeshInvite: widget.seshProgram is Sesh);
    bool bStatus = !a.isInvitedTo(widget.seshProgram.id,isSeshInvite: widget.seshProgram is Sesh);

    if (_sgMode) {
      aStatus = !((widget.seshProgram as Program).userIsInvitedSG(a.userId) || (widget.seshProgram as Program).userIsSG(a.userId));
      bStatus = !((widget.seshProgram as Program).userIsInvitedSG(b.userId) || (widget.seshProgram as Program).userIsSG(a.userId));
    }

    if (aStatus) {
      return 1;
    } else if (bStatus) {
      return -1;
    } else {
      return 0;
    }
  }

  int get _getbelieverListCount {
    if (widget.currentUserInfo.believersList?.isEmpty ?? true) return 0;
    int invitedUserGroupCount = _userInviteGroups.groups.isNotEmpty
            ? 0
            : widget.groupsCount;
    return max(0, widget.currentUserInfo.believersList!.length - widget.participants.length + invitedUserGroupCount);
  }
  
  void _onInvite(String userId) async {
    if (widget.seshProgram is Sesh) {
      await database.inviteUserToSesh(
          userIdToInvite: userId,
          value: Invite(
                  seshProgramId: widget.seshProgram.id!,
                  email: '',
                  notes: '',
                  senderId: widget.currentUserInfo.userId)
              .toMap());
    } else {
      await database.inviteUserToProgram(
          userIdToInvite: userId,
          value: Invite(
                  seshProgramId: widget.seshProgram.id!,
                  email: '',
                  notes: '',
                  senderId: widget.currentUserInfo.userId)
              .toMap());
    }
    _userInviteGroups.refreshInvitedInfo(widget.seshProgram.id, widget.participants);
  }

  void _onInviteSG(String userId) async {
    setState(() {
      _invitingSG = userId;
    });
    await database.inviteSGToProgram(programId: widget.seshProgram.id, sgUserId: userId);
    widget.seshProgram.invitedSpecialGuest = userId;
    widget.onProgramChanged?.call(widget.seshProgram);
    setState(() {
      _invitingSG = null;
      _hasSGInvitePending = true;
    });
  }

  Widget _addGroupTextField(BuildContext context) {
    return TextFormField(
      focusNode: _searchFocusNode,
      textInputAction: TextInputAction.done,
      inputFormatters: [
        LengthLimitingTextInputFormatter(20),
      ],
      style: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: FontSize.xlarge.fontSize,
      ),
      decoration: InputDecoration(
        hintText: AppLanguage.groupName,
        contentPadding: EdgeInsets.symmetric(
          horizontal: Dimensions.NORMAL_MARGIN,
        ),
        hintStyle: TextStyle(
            color: AppColors.deepBlue,
            fontSize: FontSize.xlarge.fontSize,
            fontWeight: FontWeight.normal),
        border: InputBorder.none,
      ),
      onTapOutside: (_) => setState(() {
        _addGroupTextFieldVisible = false;
        FocusScope.of(context).unfocus();
      }),
      onFieldSubmitted: (value) => _addNewGroup(context, value.trim()),
    );
  }

  Future<void> _addNewGroup(BuildContext context, String groupName) async {
    if (groupName.isEmpty) {
      setState(() {
        _addGroupTextFieldVisible = false;
        _addingGroup = false;
      });
      return;
    }
    if (groupName.length > 20) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _addingGroup = true;
    });
    final database = Database(userId: UserModel.of(context).userId);
    final newGroup = await database.addInviteGroupToSeshProgram(
        userId: widget.currentUserInfo.userId,
        groupName: groupName,
        isSesh: widget.isSesh);

    if (newGroup == null) {
      AppMethods.showToast(context, message: AppLanguage.failed);
      setState(() {
        _addGroupTextFieldVisible = false;
        _addingGroup = false;
      });
      return;
    }

    _userInviteGroups = await database.fetchInviteGroups(isSesh: widget.isSesh);
    setState(() {
      _addGroupTextFieldVisible = false;
      _addingGroup = false;
    });

    Navigation.goToGroupEditScreens(context,
        group: newGroup,
        currentUserInfo: widget.currentUserInfo,
        isSesh: widget.isSesh,
        expelled: widget.seshProgram.expelled ?? [], requestStatusCallBack: () {
      newGroup.checkAllMembersAreInvited(
          seshProgramId: widget.seshProgram.id,
          chatMembers: widget.participants);
    });
  }

  Widget get _searchbelieverTextField => SearchTextField(
      focusNode: _searchFocusNode,
      hinttext: widget.isExpel 
          ? widget.isSesh ? AppLanguage.expelVillagers : AppLanguage.expelMemebers
          : widget.isHealthCard ? AppLanguage.searchMemebers : _sgMode
              ? AppLanguage.inviteSG
              : AppLanguage.invitebelievers,
      onSearch: onSearch,
    );

  void onSearch(String keyword) {
    _searchValueNotifier.value = keyword.toLowerCase();
  }
}
