import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/objects/leader.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/leader/leader_dialog_content.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';

class LeaderList extends StatefulWidget {
  const LeaderList({super.key, required this.signupModel});
  final SignupModel signupModel;

  @override
  State<LeaderList> createState() => _LeaderListState();
}

class _LeaderListState extends State<LeaderList> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * .28,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: widget.signupModel.leaders.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: Dimensions.THIN_MARGIN),
              child: LeaderCard(signupModel: widget.signupModel, index: index)
            );
          },
        )
      )
    );
  }
}

class LeaderCard extends StatelessWidget {
  const LeaderCard({super.key, required this.signupModel, required this.index});
  final SignupModel signupModel;
  final int index;

  @override
  Widget build(BuildContext context) {
    List<Leader> leaders = signupModel.leaders;
    Leader leader = leaders[index];

    return TappableContainer(
        height: Dimensions.SMALL_CARD_HEIGHT,
        onTap: ()=> AppDialog.titledDialog(
          context,
          title: AppLanguage.addLeader,
          height: DialogPopUpHeight.halfPlus,
          content: LeaderDialogContent(
            leader: leaders[index],
            onDone: (Leader leader){
              signupModel.updateLeader(index, leader: leader);
            },
            onDelete: (){
              signupModel.updateLeader(index);
            },
          ),
        ),
        margin: EdgeInsets.only(left: Dimensions.SLIM_MARGIN, right: Dimensions.SLIM_MARGIN),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING))
        ),
        child: Row(
          children: [
            Space(spacing: Spacing.small,),
            const CircleAvatar(
              radius: 13,
              backgroundColor: AppColors.mainAccent,
              child: Icon(Icons.edit, color: AppColors.buttonText, size: Dimensions.SMALL_ICON_DIAM,),
            ),
            Space(spacing: Spacing.small,),
            Expanded(
              flex: 2,
              child: TextDisplay(
                overflow: TextOverflow.ellipsis,
                text: leader.leaderTitleString ?? "",
                fontWeight: FontWeight.bold
              )
            ),
            Expanded(
              flex: 3,
              child: TextDisplay(
                overflow: TextOverflow.ellipsis,
                text: "${leader.firstName} ${leader.middleInitial} ${leader.lastName}",
              )
            ),
          ],
        )
    );
  }
}