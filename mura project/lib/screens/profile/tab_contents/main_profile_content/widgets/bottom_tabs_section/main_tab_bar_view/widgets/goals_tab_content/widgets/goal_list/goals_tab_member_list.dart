import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class GoalsTabMemberList extends StatelessWidget {
  const GoalsTabMemberList({super.key, required this.userType});

  final UserType? userType;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(
            vertical: Dimensions.SLIM_MARGIN, horizontal: Dimensions.THIN_MARGIN),
        child: ListView.builder(
          itemCount: 10,
          itemBuilder: (context, index) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: Dimensions.THIN_MARGIN),
              child: GoalsTabMemberCard(userType: userType),
            );
          },
        ),
      ),
    );
  }
}

class GoalsTabMemberCard extends StatelessWidget {
  const GoalsTabMemberCard({super.key, required this.userType});

  final UserType? userType;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      height: 50,
      rounding: BorderRadius.zero,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Space(
            spacing: Spacing.small,
          ),
          Center(
            child: Container(
              height: 40,
              width: 35,
              color: AppColors.mainAccent,
            ),
          ),
          Space(),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextDisplay(
                text: "Ludwig Prandtl",
                fontSize: FontSize.header,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Space(),
          if (userType != UserType.family) Center(child: ProgramButton()),
          Space(
            spacing: Spacing.small,
          ),
        ],
      ),
    );
  }
}
