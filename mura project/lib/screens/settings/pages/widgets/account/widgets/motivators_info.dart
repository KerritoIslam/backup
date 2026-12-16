import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/sign_up/widgets/signup_input.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class MotivatorsInfo extends StatefulWidget {
  const MotivatorsInfo({super.key, required this.userInfo});
  final UserInfo userInfo;

  @override
  State<MotivatorsInfo> createState() => _MotivatorsInfoState();
}

class _MotivatorsInfoState extends State<MotivatorsInfo> {
  List<Map<String, dynamic>> combinedMotivatorsInfo = [];

  bool loading = true;

  @override
  Widget build(BuildContext context) {
    return combinedMotivatorsInfo.isNotEmpty
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextDisplay(
                text: AppLanguage.motivators,
                fontWeight: FontWeight.bold,
                fontSize: FontSize.normalPlus,
              ),
              Space(spacing: Spacing.small),
              Container(
                padding: EdgeInsets.only(top: 8, left: 8, right: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(
                    Radius.circular(Dimensions.CARD_ROUNDING),
                  ),
                  color: AppColors.offWhite,
                ),
                child: loading
                    ? LoadingIndicator()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ...combinedMotivatorsInfo.map(
                            (e) => Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: RichText(
                                      textAlign: TextAlign.start,
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text:
                                                "${AppMethods.abbreviatedTitleStringFromConstant("${e["info"].title}")} ${e["info"].firstName}",
                                            style: TextStyle(
                                              fontFamily:
                                                  FontFamily.primary.name,
                                              color: FontColor.black.color,
                                              fontWeight: FontWeight.normal,
                                              fontSize: FontSize.large.fontSize,
                                            ),
                                          ),
                                          WidgetSpan(
                                            child: Space(
                                              spacing: Spacing.normal,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Space(
                                    spacing: Spacing.normal,
                                  ),
                                  Expanded(
                                    child: TextDisplay(
                                      text: AppConstants.isYour,
                                      fontFamily: FontFamily.primary,
                                      fontColor: FontColor.black,
                                      fontWeight: FontWeight.normal,
                                      fontSize: FontSize.large,
                                    ),
                                  ),
                                  Space(
                                    spacing: Spacing.large,
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: SignupInput(
                                      border: OutlineInputBorder(
                                          borderSide: BorderSide(
                                              color: AppColors.white),
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(
                                                  Dimensions.CARD_ROUNDING))),
                                      height: 34,
                                      hintText: AppLanguage.relationship,
                                      initText: "${e["motivator"].relation}",
                                      keyboardType: TextInputType.text,
                                      inputFormatters: [
                                        LengthLimitingTextInputFormatter(12),
                                      ],
                                      textAlign: TextAlign.start,
                                      onChanged: (value) {},
                                      onFieldSubmitted: (newValue) {
                                        final motivatorId =
                                            e['motivator'].userId;
                                        updateUserRelation(
                                            newValue, motivatorId);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        ],
                      ),
              ),
            ],
          )
        : SizedBox();
  }

  Future<void> downloadMotivatorsInfo() async {
    final Database database = Database();
    final motivators = await database.downloadUserbelieverMotivatorObjects(
        userId: widget.userInfo.userId,
        collectionType: BelieverMotivatorCollectionType.motivators);

    final rawData = await database.downloadListOfUserInfos(
        userIds: motivators.map((e) => e.userId).toList());
    if (rawData.isNotEmpty) {
      for (int i = 0; i < motivators.length; i++) {
        if (rawData[motivators[i].userId] != null) {
          UserInfo currUserInfo =
              UserInfo.fromMap(rawData[motivators[i].userId]!);
          combinedMotivatorsInfo.add({
            'motivator': motivators[i],
            'info': currUserInfo,
          });
        }
      }
      setState(() {
        loading = false;
      });
    }
  }

  Future<void> updateUserRelation(
      String relationValue, String motivatorId) async {
    final Database database = Database();
    await database.updateUserBelieverMotivatorRelation(
      userID: widget.userInfo.userId,
      motivatorID: motivatorId,
      newRelationValue: relationValue,
      collectionType: BelieverMotivatorCollectionType.motivators,
    );
  }

  @override
  void initState() {
    super.initState();
    downloadMotivatorsInfo();
  }
}
