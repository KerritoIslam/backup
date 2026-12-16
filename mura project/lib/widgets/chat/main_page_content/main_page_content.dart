import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/chat_member.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/chatroom.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/utils/chat_types.dart';
import 'package:mura/utils/member_title.dart';
import 'package:mura/widgets/buttons.dart' as buttons;
import 'package:mura/widgets/chat/main_page_content/functions/show_invite_button.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/bcast_button.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/chat_bubble/chat_bubble.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/input_members_sliding_tray.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/invite_user_list_widget.dart' as invite;
import 'package:mura/widgets/chat/main_page_content/widgets/pchat_filter.dart';
import 'package:mura/widgets/chat/prop_model.dart';
import 'package:mura/widgets/page_position_circles.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/text_display.dart';
import '../../../../controllers/navigation.dart';

import '../../../controllers/firebase/database.dart';
import 'widgets/message_list.dart';
import 'widgets/sesh_program_chat_title_bar.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

class ChatMainPageContent extends StatefulWidget {
  const ChatMainPageContent({
    super.key,
    required this.propModel,
    required this.chatRoom,
    required this.currentUser,
    required this.onDropDownChange,
    required this.controller,
    required this.bcastedPoll,
    required this.nextPoll,
    required this.onPollChange,
    this.isHeadVisible,
    required this.hasFilter,
    required this.taggedMembers,
    required this.tagMember,
    required this.cleanTaggedMembers,
    required this.removeTag,
    required this.filterTag,
    required this.lastOpened,
    this.currentMemberInfo,
    this.currentParticipantInfo,
  });

  final ValueNotifier<bool>? hasFilter;
  final ChatMemberInfo? currentMemberInfo;
  final ParticipantInfo? currentParticipantInfo;
  final ValueNotifier<bool>? isHeadVisible;
  final ChatRoom chatRoom;
  final DateTime lastOpened;
  final ChatFilter? filterTag;
  final String currentUser;
  final Function(String) onDropDownChange;
  final TextEditingController controller;
  final ProgramPoll? bcastedPoll;
  final ProgramPoll? nextPoll;
  final Function(ProgramPoll) onPollChange;
  final List<TaggedMember> taggedMembers;
  final Function(TaggedMember value) tagMember;
  final Function() cleanTaggedMembers;
  final Function(String tag) removeTag;
  final PropModel1 propModel;

  @override
  State<ChatMainPageContent> createState() => _ChatMainPageContentState();
}

class _ChatMainPageContentState extends State<ChatMainPageContent> with WidgetsBindingObserver {
  BottomSliderHeight _sliderHeight = BottomSliderHeight.lowMid;
  late Database database;
  late final ValueNotifier<double> _containerPosition;
  late final ValueNotifier<ChatMessage?> _replyChatMessage;
  late final ValueNotifier<ChatMessage?> _selectedChatMessage;
  late final ValueNotifier<bool> _isEditable;
  late final ValueNotifier<bool> _hasFilter;
  late final ValueNotifier<Iterable<UserInfo>?> _taggedMemberSelectionTray;
  late final TextEditingController _searchController;
  late final FocusNode focusNode;
  late final PaginationService _messagesPagination;
  late final ValueNotifier<String> _searchFilter;
  final double _messageInputHeight = 48;
  List<UserInfo> _memberInfoList = [];
  bool keyboardVisible = false;
  double _inputHeight = 0.0;

  @override
  void initState() {
    database = Database(userId: widget.currentUser);
    _downloadListOfMemberInfos();
    super.initState();
    KeyboardVisibilityController().onChange.listen((bool visible) {
      setState(() {
        keyboardVisible = visible;
      });
    });
    _messagesPagination = PaginationService(
      query: database.getChatMessagesQuery(
        isSeshProgram: widget.propModel.chatType.isSeshOrProgram,
        chatId: widget.propModel.chatId,
        queryFilter: (collection) {
          dynamic ref = collection;
          if (widget.propModel.chatType.isSeshOrProgram) {
            if (widget.currentMemberInfo?.dateJoinedChat != null) {
              ref = collection.where(AppConstants.utcDateTime,
                  isGreaterThan: widget.currentMemberInfo!.dateJoinedChat!.toUtc());
            }
          } else {
            if (widget.currentParticipantInfo?.isExpelled != null && widget.currentParticipantInfo?.lastMessage?.datetime != null) {
              ref = collection.where(AppConstants.utcDateTime,
                  isLessThanOrEqualTo: widget.currentParticipantInfo!.lastMessage!.datetime.toUtc());
            }
            if (widget.currentParticipantInfo?.dateleaveChat != null) {
              ref = ref.where(AppConstants.utcDateTime,
                  isGreaterThan: widget.currentParticipantInfo?.dateleaveChat?.toUtc());
            }
          }
          return ref;
        }),
      itemsPerPage: 30);
    _searchController = TextEditingController();
    focusNode = FocusNode();
    _hasFilter = widget.hasFilter ?? ValueNotifier(false);
    _containerPosition = ValueNotifier<double>(0);
    _searchFilter = ValueNotifier<String>("");
    _taggedMemberSelectionTray = ValueNotifier<Iterable<UserInfo>?>(null);
    _replyChatMessage = ValueNotifier<ChatMessage?>(null);
    _selectedChatMessage = ValueNotifier<ChatMessage?>(null);
    _searchController.addListener(() {
      _searchFilter.value = _searchController.text;
    });
    _isEditable = ValueNotifier<bool>(false)
      ..addListener(() {
          if (_isEditable.value) {
            widget.controller.text = _selectedChatMessage.value?.content ?? '';
          } else {
            widget.controller.text = '';
            focusNode.unfocus();
          }
        });
    widget.cleanTaggedMembers();
    if  (_showReplyIcon(widget.propModel.seshProgram,  widget.propModel.chatType, widget.chatRoom.isGroupChat))  {
      widget.controller.addListener(_filteringUsers);
    }
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    super.dispose();
    _messagesPagination.dispose();
    _searchFilter.dispose();
    _replyChatMessage.dispose();
    _taggedMemberSelectionTray.dispose();
    _containerPosition.dispose();
    widget.controller.removeListener(_filteringUsers);
    if (widget.hasFilter == null) _hasFilter.dispose();
    _searchController.dispose();
    _selectedChatMessage.dispose();
    _isEditable.dispose();
    focusNode.dispose();
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didUpdateWidget(ChatMainPageContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => afterRender());
  }
  

  void afterRender() {
    // Your code to run after every render goes here
    debugPrint('Render completed');

    // Example: Check user state after each render
    if (!widget.chatRoom.participants.contains(widget.currentUser) && ModalRoute.of(context)?.isCurrent == true) {
      debugPrint('User not active, popping');
      Program currProgram = widget.propModel.seshProgram as Program;
      if (currProgram.author == widget.currentUser) return;
      bool hasFECompleted = currProgram.firstExperienceList
              ?.hasUserFinishedFE(widget.currentUser) ??
          false;
      if (hasFECompleted) {
        Navigation.openProfile(context,
            userId: currProgram.author,
            programId: currProgram.id,
            startPageIndex: 3,
            replaceCurrent: true);
      } else {
        Navigator.pop(context);
      }
    }
  }


  bool _showReplyIcon(dynamic seshProgram, ChatType chatType, bool isGroupChat) {
    // reply icon doesn’t appear in personal program and single pchat - only group for both
    if (seshProgram is Program) {
      if (seshProgram.isGroup == null) {
        return false;
      }
      return seshProgram.isGroup!;
    } else if (seshProgram is Sesh) {
      // sesh always show reply icon
      return true;
    } else {
      return isGroupChat;
    }
  }

  @override
  Widget build(BuildContext context) {
    bool pushContent = widget.propModel.chatType.isSeshOrProgram &&
        (_sliderHeight == BottomSliderHeight.low ||
            _sliderHeight == BottomSliderHeight.lowMid);
    bool currentuserIsChatCreater =
        widget.currentUser == widget.chatRoom.author;
    bool isUserName =
        widget.propModel.chatType.isProgram && currentuserIsChatCreater;
    bool showInvite = isShowChatInvite(
        currentUserIsChatCreator: currentuserIsChatCreater,
        seshProgram: widget.propModel.seshProgram,
        member: widget.currentMemberInfo);
    bool isUserActive =
        widget.chatRoom.participants.contains(widget.currentUser);
    return Stack(children: [
      Positioned(
        top: widget.propModel.chatType.isSeshOrProgram
            ? MediaQuery.of(context).size.height * 0.42 -
                Dimensions.MESSAGE_INPUT_HEIGHT * 1.7
            : MediaQuery.of(context).size.height * 0.42,
        left: 0,
        right: 0,
        child: Align(
          alignment: Alignment.center,
          child: Opacity(
            opacity: 0.5,
            child: Image.asset(
              Assets.muralogo_transparent,
              width: MediaQuery.of(context).size.width * 0.5,
            ),
          ),
        ),
      ),
      Container(
        margin: EdgeInsets.only(
            bottom: pushContent
                ? MediaQuery.of(context).viewInsets.bottom +
                    Dimensions.MESSAGE_INPUT_HEIGHT -
                    2
                : Dimensions.MESSAGE_BOTTOM_HEIGHT),
        height: widget.propModel.chatType.isPrivate
            ? null
            : MediaQuery.of(context).size.height - _topHeightFactor,
        child: Stack(
          children: [
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(bottom: calculateBottomPadding(_inputHeight)),
                child: MessageList(
                  propModel: widget.propModel,
                  isHeadVisible: widget.isHeadVisible,
                  searchNotifier: _searchFilter,
                  currentMemberInfo: widget.currentMemberInfo,
                  lastOpened: widget.lastOpened,
                  messagesPagination: _messagesPagination,
                  currentParticipantInfo: widget.currentParticipantInfo,
                  chatRoom: widget.chatRoom,
                  hasFilter: _hasFilter,
                  isPUScreen: widget.filterTag != null,
                  isEditable: _isEditable,
                  selectedChatMessage: _selectedChatMessage,
                  keybordFocus: focusNode,
                  replyChatMessage: _replyChatMessage,
                  currentUser: widget.currentUser
                ),
              ),
            ),
            if (widget.propModel.chatType.isSesh)
              ValueListenableBuilder<bool>(
                valueListenable: _hasFilter,
                builder: (context, value, child) => SeshProgramChatTitleBar(
                  searchController: _searchController,
                  closeFilter: _closeFilter,
                  isFilter: value,
                  isSesh: widget.propModel.chatType == ChatType.sesh,
                  seshProgram: widget.propModel.seshProgram,
                  currentUserIsChatCreator: currentuserIsChatCreater,
                  currentUserInfo: widget.propModel.currentUserInfo,
                  seshProgramChatId: widget.propModel.chatId,
                ),
              ),
            if (widget.propModel.chatType.isProgram)
              ValueListenableBuilder<bool>(
                  valueListenable: _hasFilter,
                  builder: (context, value, child) => SeshProgramChatTitleBar(
                        searchController: _searchController,
                        closeFilter: _closeFilter,
                        isFilter: value,
                        isSesh: false,
                        seshProgram: widget.propModel.seshProgram,
                        currentUserIsChatCreator: currentuserIsChatCreater,
                        currentUserInfo: widget.propModel.currentUserInfo,
                        seshProgramChatId: widget.propModel.chatId,
                      )),
            ValueListenableBuilder<ChatMessage?>(
                valueListenable: _replyChatMessage,
                builder: (context, replyMessage, child) {
                  if (replyMessage == null) return SizedBox.shrink();
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: calculateBottomPadding(_inputHeight)),
                      child: ChatBubble(
                        propModel: widget.propModel,
                        chatRoom: widget.chatRoom,
                        replyChatMessage: _replyChatMessage,
                        isReply: true,
                        selectedChatMessage: _selectedChatMessage,
                        isEditable: _isEditable,
                        chatMessage: replyMessage,
                        currentUser: widget.currentUser,
                        isCurrentUser: widget.currentUser == replyMessage.author,
                      ),
                    ),
                  );
                }),
            ValueListenableBuilder<Iterable<UserInfo>?>(
                valueListenable: _taggedMemberSelectionTray,
                builder: (context, memberList, _) {
                  if (memberList == null) SizedBox.shrink();
                  memberList = memberList ?? [];
                  return ValueListenableBuilder<double>(
                      valueListenable: _containerPosition,
                      builder: (context, position, _) => Positioned(
                            width: MediaQuery.of(context).size.width * .3,
                            bottom: 0,
                            left: position,
                            child: Container(
                              height: memberList!.length <= 3
                                  ? (58 * memberList.length).toDouble()
                                  : MediaQuery.of(context).size.height * .33,
                              color: Colors.white,
                              child: ListView.separated(
                                reverse: true,
                                shrinkWrap: true,
                                physics: ScrollPhysics(),
                                itemCount: memberList.length,
                                itemBuilder: (context, index) {
                                  UserInfo member =
                                      memberList!.elementAt(index);
                                  MemberTitle title =
                                      MemberTitle.fromString(member.title);
                                  String displayTag;
                                  if (isUserName) {
                                    displayTag = title == MemberTitle.none
                                        ? member.firstName
                                        : "${title.humanReadable} ${member.firstName}";
                                  } else {
                                    displayTag = member.firstName;
                                  }
                                  return ListTile(
                                    title: Text(displayTag,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                    onTap: () {
                                      // Handle member selection
                                      if (memberList!.isNotEmpty &&
                                          index < memberList.length) {
                                        String currentText =
                                            widget.controller.text;
                                        int currentWordStart =
                                            currentText.lastIndexOf(' ') + 1;
                                        String newText =
                                            currentText.replaceRange(
                                                currentWordStart,
                                                currentText.length,
                                                '@$displayTag ');
                                        widget.controller.text = newText;
                                        widget.controller.selection =
                                            TextSelection.fromPosition(
                                                TextPosition(
                                                    offset: newText.length));
                                      }
                                    },
                                  );
                                },
                                separatorBuilder:
                                    (BuildContext context, int index) =>
                                        Divider(height: 2),
                              ),
                            ),
                          ));
                }),
          ],
        ),
      ),
      ValueListenableBuilder<bool>(
          valueListenable: _hasFilter,
          builder: (context, isFilter, child) =>
              (widget.propModel.chatType.isPrivate && isFilter)
                  ? child ?? SizedBox.shrink()
                  : SizedBox.fromSize(),
          child: PChatFilterAppBar(
              searchController: _searchController,
              closeFilter: _closeFilter)),
      Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: !isUserActive && widget.propModel.chatType.isPrivate
              ? _userRemovedLabel
              : _inputMembersSlidingTray),
    ]);
  }

  Widget get _userRemovedLabel => Container(
        height: Dimensions.SMALL_AVATAR_HEIGHT,
        width: double.infinity,
        color: AppColors.mainAccent,
        child: Center(
          child: TextDisplay(
              text: (widget.currentParticipantInfo?.isExpelled ?? false)
                  ? AppLanguage.youbeenremovedfromthispchat
                  : AppLanguage.youremovedyourselffromthispchat,
              fontColor: FontColor.deepBlue,
              fontSize: FontSize.header,
              fontWeight: FontWeight.bold),
        ),
      );

  Widget inviteButton() => Positioned(
        bottom: 0,
        left: MediaQuery.of(context).size.width * .1,
        child: Padding(
          padding: EdgeInsets.only(bottom: Dimensions.NORMAL_MARGIN),
          child: buttons.InviteButton(
            width: MediaQuery.of(context).size.width * .2,
            onTap: _onTapInviteButton,
          ),
        ),
      );

  void _onTapInviteButton() => SlidingPopUp.baseSlidingPopUp(
      context,
      FutureBuilder<int?>(
        future: database.getUserGroupsCount(
          forUserId: widget.currentUser,
            isSesh: widget.propModel.chatType.isSesh),
        builder: (context, snapshot) => invite.UserListView(
          onProgramChanged: (newProgram) => setState(() {
            if (widget.propModel.seshProgram is Program) {
              widget.propModel.seshProgram = newProgram;
            }
          }),
          seshProgram: widget.propModel.seshProgram,
          isSesh: widget.propModel.seshProgram is Sesh,
          participants: widget.chatRoom.participants,
          currentUserInfo: widget.propModel.currentUserInfo,
          groupsCount: snapshot.data == null ? 1 : snapshot.data!,
          authorId: widget.chatRoom.author,
        ),
      ),
      SlidingPopUpHeight.almostFull);

  Widget get _inputMembersSlidingTray {
    bool pushContent = widget.propModel.chatType.isSeshOrProgram &&
        (_sliderHeight == BottomSliderHeight.low ||
            _sliderHeight == BottomSliderHeight.lowMid ||
            _sliderHeight == BottomSliderHeight.mid);
    return InputMembersSlidingTray(
      onChangeHeight: (size) {
        if (size.height > 40) {
          setState(() {
            _inputHeight = size.height ;
          });
        } else{
          setState(() {
            _inputHeight = 0.0;
          });
        }
      },
      showAnimation: !keyboardVisible,
      propModel: widget.propModel,
      participantIds: widget.chatRoom.participants,
      taggedMembers: widget.taggedMembers,
      cleanTaggedMembers: widget.cleanTaggedMembers,
      focusNode: focusNode,
      filterTag: widget.filterTag,
      replyChatMessage: _replyChatMessage,
      isFilter: _hasFilter,
      closeFilter: _closeFilter,
      selectedChatMessage: _selectedChatMessage,
      isEditable: _isEditable,
      isGroupChat: widget.chatRoom.isGroupChat,
      currentUserIsChatCreator: widget.currentUser == widget.chatRoom.author,
      currentUser: widget.currentUser,
      onDropDownChange: widget.onDropDownChange,
      controller: widget.controller,
      bcastedPoll: widget.bcastedPoll,
      nextPoll: widget.nextPoll,
      onPollChange: widget.onPollChange,
      onSlideDown: () {
        setState(() {
          if (_sliderHeight == BottomSliderHeight.lowMid) {
            _sliderHeight = BottomSliderHeight.low;
          } else if (_sliderHeight == BottomSliderHeight.mid) {
            _sliderHeight = BottomSliderHeight.lowMid;
          } else if (_sliderHeight == BottomSliderHeight.highMid) {
            _sliderHeight = BottomSliderHeight.mid;
          }
        });
      },
      onSlideUp: () => setState(() {
        if (_sliderHeight == BottomSliderHeight.mid) {
          _sliderHeight = BottomSliderHeight.highMid;
        } else if (_sliderHeight == BottomSliderHeight.lowMid) {
          _sliderHeight = BottomSliderHeight.mid;
        } else if (_sliderHeight == BottomSliderHeight.low) {
          _sliderHeight = BottomSliderHeight.lowMid;
        }
      }),
      height: keyboardVisible && pushContent
          ? _messageInputHeight
          : keyboardVisible && _sliderHeight == BottomSliderHeight.highMid
              ? MediaQuery.sizeOf(context).height * .41
              : _sliderHeight == BottomSliderHeight.low
                  ? _bottomHeightFactor
                  : MediaQuery.sizeOf(context).height - _bottomHeightFactor,
      sliderHeight: _sliderHeight,
    );
  }

  // hard coded values are used for now, will update with a logic that gives the padding, dynamically..
  double calculateBottomPadding(double height) {
    final padding = {
      65.0: 19.5,
      90.0: 41.8,
      115.0: 65.8,
      140.0: 91.8
    };

    return padding[height] ?? 0;
  }

  double get _bottomHeightFactor {
    final double screenHeight = MediaQuery.sizeOf(context).height;
    switch (_sliderHeight) {
      case BottomSliderHeight.low:
        return Dimensions.MESSAGE_INPUT_HEIGHT;
      case BottomSliderHeight.lowMid:
        return screenHeight * .7;
      case BottomSliderHeight.mid:
        return screenHeight * .5;
      case BottomSliderHeight.highMid:
        return screenHeight * .16;
    }
  }

  double get _topHeightFactor {
    final double screenHeight = MediaQuery.of(context).size.height;
    if (widget.propModel.chatType.isPrivate) return 0;
    switch (_sliderHeight) {
      case BottomSliderHeight.low:
        return Dimensions.MESSAGE_INPUT_HEIGHT +
            Scaffold.of(context).appBarMaxHeight!;
      case BottomSliderHeight.lowMid:
        return Scaffold.of(context).appBarMaxHeight! + (screenHeight * .3);
      case BottomSliderHeight.mid:
        return Scaffold.of(context).appBarMaxHeight! + (screenHeight * .5);
      case BottomSliderHeight.highMid:
        return Scaffold.of(context).appBarMaxHeight! + (screenHeight * .82);
    }
  }

  void _closeFilter() {
    _hasFilter.value = false;
    _messagesPagination.didChangeDependencies(null);
    _searchController.text = "";
    _searchFilter.value = "";
    AppMethods.showToast(context, message: AppLanguage.unfiltered);
  }

  void _filteringUsers() {
    String text = widget.controller.text;
    List<String> words = text.split(' ');
    //remove tags that are no longer in text controller
    if (widget.taggedMembers.isNotEmpty) {
      for (TaggedMember tag in widget.taggedMembers) {
        if (!words.contains(tag.tag)) {
          widget.removeTag(tag.tag);
        }
      }
    }

    // Add the member as a tagged member if their first name matches the word
    for (String word in words) {
      if (word.isNotEmpty) {
        bool isUserName = widget.propModel.chatType.isProgram &&
            widget.chatRoom.author == widget.currentUser;
        int matchingIndex = _memberInfoList.indexWhere(
          (member) {
            final title = MemberTitle.fromString(member.title);
            String displayTag = "";
            if (isUserName) {
              displayTag = title == MemberTitle.none
                  ? member.firstName
                  : "${title.humanReadable} ${member.firstName}";
            } else {
              displayTag = member.firstName;
            }
            return "@$displayTag" == word &&
                member.userId != widget.currentUser;
          },
        );
        UserInfo? matchingMember =
            matchingIndex != -1 ? _memberInfoList[matchingIndex] : null;
        if (matchingMember?.userId.isNotEmpty ?? false) {
          if (!widget.taggedMembers.any((taggedMember) =>
              taggedMember.userId == matchingMember!.userId)) {
            TaggedMember taggedMember =
                TaggedMember(userId: matchingMember!.userId, tag: word);
            widget.tagMember(taggedMember);
          }
        }
      }
    }

    String lastWord = words.last;

    if (lastWord.startsWith("@")) {
      final userName = lastWord.substring(1);
      _taggedMemberSelectionTray.value = _memberInfoList.where((element) =>
          !widget.taggedMembers
              .any((taggedMember) => taggedMember.userId == element.userId) &&
          element.userId != widget.currentUser &&
          element.firstName.toLowerCase().contains(userName.toLowerCase()));
      _updateContainerPosition();
    } else {
      _taggedMemberSelectionTray.value = null;
    }
    FocusScope.of(context).requestFocus(focusNode);
  }

  void _updateContainerPosition() {
    // Get the text up to the cursor position
    String textBeforeCursor = widget.controller.text
        .substring(0, widget.controller.selection.baseOffset);

    // Create a TextPainter to measure the width of the text
    TextSpan span =
        TextSpan(style: TextStyle(fontSize: 16.0), text: textBeforeCursor);
    TextPainter tp = TextPainter(text: span, textDirection: TextDirection.ltr);
    tp.layout();

    // Update the position of the container
    _containerPosition.value = tp.width;
    FocusScope.of(context).requestFocus(focusNode);
  }

  void _downloadListOfMemberInfos() {
    database
        .downloadListOfUserInfos(userIds: widget.chatRoom.participants)
        .then((rawdata) {
      List<UserInfo> tempUsers = [];
      rawdata.forEach((key, value) {
        UserInfo user = UserInfo.fromMap(value);
        user.userId = key;
        tempUsers.add(user);
      });
      _memberInfoList = tempUsers;
    });
  }
}