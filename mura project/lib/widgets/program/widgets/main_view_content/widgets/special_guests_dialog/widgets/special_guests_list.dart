import 'package:flutter/material.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/program/widgets/main_view_content/widgets/special_guests_dialog/widgets/sg_search_user_card.dart';

class SpecialGuestsList extends StatelessWidget {
  const SpecialGuestsList({
    super.key,
    required this.userInfos,
    required this.program,
    required this.onLoadChange
  });

  final List<UserInfo> userInfos;
  final Program program;
  final VoidCallback onLoadChange;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      itemCount: userInfos.length,
      itemBuilder:(context, index){
        final userInfo = userInfos[index];
        return SGSearchUserCard(
          userInfo: userInfo,
          program: program,
          onLoadChange: onLoadChange,
        );
      }
    );
  }
}