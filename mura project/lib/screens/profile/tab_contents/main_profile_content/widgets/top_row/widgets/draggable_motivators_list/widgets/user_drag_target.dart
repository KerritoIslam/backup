import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/believer_motivator.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/text_display.dart';
import 'user_draggable.dart';
import 'user_draggable_content.dart';

class UserDragTargetRow extends StatelessWidget {
  const UserDragTargetRow(
    {super.key,
    required this.userList,
    required this.chiefsRow,
    required this.onSwap,
    required this.dragDisabled,
    required this.numChiefs,
    required this.numSupporting,
  });

  final List<BelieverMotivator> userList;
  final bool chiefsRow;
  final Function(BelieverMotivator, BelieverMotivator?, bool) onSwap;
  final bool dragDisabled;
  final int numChiefs;
  final int numSupporting;

  @override
  Widget build(BuildContext context) {
    final database = Database();
    double height = MediaQuery.sizeOf(context).height * .19;
    int listLength = chiefsRow ? AppConstants.maxChiefMotivators : AppConstants.maxTotalMotivators - AppConstants.maxChiefMotivators;
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Center(
            child: TextDisplay(
              text: chiefsRow ? AppLanguage.chief : AppLanguage.support,
              fontColor: FontColor.white,
              fontWeight: FontWeight.w800,
              fontSize: FontSize.xhuge),
          ),
          Row(
            children: List.generate(listLength, (index) {
              if (_isNotBlankBox(index)) {
              BelieverMotivator user = userList.elementAt(index);
              return DatabaseWidget(
                  databaseCall: database.getUserInfoStream(userId: user.userId),
                  downloadMethod: DownloadMethod.stream,
                  pageGenerator: (rawdata) {
                    user.updateFromUserInfo(rawdata);
                    return DragTarget<BelieverMotivator> (
                      builder: (BuildContext context, List<dynamic> accepted, List<dynamic> rejected) {
                        return UserDraggable(user: user, dragDisabled: dragDisabled, chiefsRow: chiefsRow, numChiefs: numChiefs);
                      },
                      onWillAcceptWithDetails: (droppedOnIndex) => true,
                      onAcceptWithDetails: (droppedUser) => onSwap(
                          droppedUser.data,
                          user,
                          // If dropping on blank and same row, do nothing
                          !_isNotBlankBox(index) && (chiefsRow == droppedUser.data.isChief) 
                        ),
                    );
                  },
                );
              }
              return DragTarget<BelieverMotivator> (
                builder: (BuildContext context, List<dynamic> accepted, List<dynamic> rejected) {
                  return UserDraggableContent(isDraggable: false, isChief: chiefsRow);
                },
                onWillAcceptWithDetails: (droppedOnIndex) => true,
                onAcceptWithDetails: (droppedUser) => onSwap(
                    droppedUser.data, 
                    null,
                    // If dropping on blank and same row, do nothing
                    !_isNotBlankBox(index) && (chiefsRow == droppedUser.data.isChief) 
                  ),
              );
            }),
          ),
        ],
      ),
    );
    }

  bool _isNotBlankBox(index) => (chiefsRow && index < numChiefs) || (!chiefsRow && index < numSupporting);
}