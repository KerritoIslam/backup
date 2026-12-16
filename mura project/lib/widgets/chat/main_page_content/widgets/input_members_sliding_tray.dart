import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/program_poll.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/chat/chatmember_list/chatmember_list.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/message_input.dart';
import 'package:mura/widgets/chat/prop_model.dart';
import 'package:mura/widgets/sliding_tray.dart';
import 'package:mura/widgets/space.dart';

enum BottomSliderHeight { low, lowMid, mid, highMid }

class InputMembersSlidingTray extends StatelessWidget {
  const InputMembersSlidingTray({
    super.key,
    required this.propModel,
    required this.isGroupChat,
    required this.currentUserIsChatCreator,
    required this.currentUser,
    required this.onDropDownChange,
    required this.controller,
    required this.bcastedPoll,
    required this.nextPoll,
    required this.onPollChange,
    required this.onSlideDown,
    required this.onSlideUp,
    required this.sliderHeight,
    required this.height,
    required this.closeFilter,
    required this.isFilter,
    required this.replyChatMessage,
    required this.focusNode,
    this.taggedMembers,
    this.cleanTaggedMembers,
    this.showAnimation = true,
    required this.filterTag,
    required this.participantIds,
    required this.selectedChatMessage,
    required this.isEditable,
    required this.onChangeHeight
  });

  final FocusNode focusNode;
  final bool showAnimation;
  final ValueNotifier<ChatMessage?> replyChatMessage;
  final ValueNotifier<bool> isFilter;
  final ChatFilter? filterTag;
  final Function() closeFilter;
  final bool isGroupChat;
  final bool currentUserIsChatCreator;
  final String currentUser;
  final List<String> participantIds;
  final Function(String) onDropDownChange;
  final TextEditingController controller;
  final ProgramPoll? bcastedPoll;
  final ProgramPoll? nextPoll;
  final Function(ProgramPoll) onPollChange;
  final VoidCallback onSlideDown;
  final VoidCallback onSlideUp;
  final BottomSliderHeight sliderHeight;
  final double height;
  final List<TaggedMember>? taggedMembers;
  final Function()? cleanTaggedMembers;
  final ValueNotifier<ChatMessage?> selectedChatMessage;
  final ValueNotifier<bool> isEditable;
  final PropModel1 propModel;
  final Function(Size size)? onChangeHeight;

  @override
  Widget build(BuildContext context) {
    if (propModel.chatType.isPrivate) return _buildSlidingTrayContent();
    return SlidingTray(
      height: height,
      showAnimation:  showAnimation,
      slidingTrayOrientation: SlidingTrayOrientation.vertical,
      onSlideDown: () {
        if(MediaQuery.of(Scaffold.of(context).context).viewInsets.bottom == 0){
          onSlideDown();
        }
      },
      onSlideUp: () {
        if(MediaQuery.of(Scaffold.of(context).context).viewInsets.bottom == 0){
          onSlideUp();
        }
      },
      child: _buildSlidingTrayContent(),
    );
  }

  Widget _buildSlidingTrayContent() => Column(
      children: [
        if (propModel.isMuraChat) ...[
          Padding(
              padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
              child: CustomDropDown(
                height: 50,
                hint: AppLanguage.muraChatHint,
                options: AppLanguage.muraChatQuestions,
                values: AppLanguage.muraChatQuestions,
                onChanged: (String value) => onDropDownChange(value),
              )),
          Space(),
        ],
        MessageInput(
            propModel: propModel,
            taggedMembers: taggedMembers,
            participantIds: participantIds,
            filterTag: filterTag,
            cleanTaggedMembers: cleanTaggedMembers,
            focusNode: focusNode,
            replyChatMessage: replyChatMessage,
            isFilter: isFilter,
            closeFilter: closeFilter,
            currentUser: currentUser,
            selectedChatMessage: selectedChatMessage,
            isEditable: isEditable,
            controller: controller,
            onChangeHeight: onChangeHeight,),
        if (!propModel.chatType.isPrivate && isGroupChat && sliderHeight != BottomSliderHeight.low)
          Expanded(
            child: ChatMemberList(
              propModel: propModel,
              currentUserIsChatCreator: currentUserIsChatCreator,
              bcastedPoll: bcastedPoll,
              nextPoll: nextPoll,
              onPollChange: onPollChange,
            ),
          ),
      ],
    );
}