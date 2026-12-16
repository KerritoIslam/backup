import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/program_screens/pages/program_agenda/program_agenda.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/rating_icon.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/verified_certified_icon.dart';

void programAgendaSlidingPopUp(BuildContext context, {
  Program? program,
  String? programId,
  Function()? reloadPage
}) async {
  SlidingPopUpHeight height = SlidingPopUpHeight.almostFull;
  Database database = Database();
  Future<Map<String, Object?>> loadData() async {
    Program? tempProgram;
    // If programId is passed, download the program first
    if (program == null && programId != null) {
      DocumentSnapshot progSnap = await database.downloadProgram(programId);
      tempProgram = Program.fromSnapshot(progSnap);
    } else {
      tempProgram = program!;
    }
    UserInfo? programCreatorUserInfo;
    await database.downloadUserInfo(userId: tempProgram.author).then((snapshot) {
      programCreatorUserInfo = UserInfo.fromSnapshot(snapshot);
    });
    return {'program': tempProgram, 'userInfo': programCreatorUserInfo};
  }

  
   SlidingPopUp.slidingPopUpBottom(
    context,
    titleWidget: FutureBuilder(
      future: loadData(),
      builder: (BuildContext myContext, AsyncSnapshot snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox();
        } else {
          var data = snapshot.data;
          UserInfo programCreatorUserInfo = data['userInfo'];
          return _agendaHeaderRow(context, programCreatorUserInfo: programCreatorUserInfo);
        }
      },
    ),
    height: height,
    child: FutureBuilder(
      future: loadData(),
      builder: (BuildContext myContext, AsyncSnapshot snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(height: MediaQuery.of(context).size.height * .5, child: LoadingIndicator());
        } else {
          var data = snapshot.data;
          Program program = data['program'];
          UserInfo programCreatorUserInfo = data['userInfo'];
          return Expanded(
              child: ProgramAgenda(
                program: program,
                programCreatorUserInfo: programCreatorUserInfo,
                isProgramScreens: false,
                reloadPage: reloadPage ?? () {},
              )
          );
        }
      },
    ),
  );
}

Widget _agendaHeaderRow(context, {required UserInfo programCreatorUserInfo}) {
  double iconSize = MediaQuery.of(context).size.height * .035;
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextDisplay(
            text: programCreatorUserInfo.generateFullName(andTitle: true,abbreviatedTitle: true,andLastName: false,andMiddleInitial: false),
            fontWeight: FontWeight.bold,
            fontSize: FontSize.xlargeplus,
            fontColor: FontColor.darkest
          ),
          sp.Space(),
          VerifiedCertifiedIcon(
            userInfo: programCreatorUserInfo,
            iconSize: iconSize
          ),
          if (programCreatorUserInfo.evals!.isNotEmpty)
            UserRatingIcon(
              rating: programCreatorUserInfo.averageRating,
              size: iconSize
            )
        ]
      )
    )
  );
}

