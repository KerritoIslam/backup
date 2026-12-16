import 'package:flutter/material.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/pad_notes.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/popups/info_series_popup.dart';
import 'package:mura/widgets/text_display.dart';

class PadTabContent extends StatelessWidget {
  const PadTabContent({super.key});

  @override
  Widget build(BuildContext context) {
    double cardWidth = MediaQuery.sizeOf(context).width / 2;
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    return DatabaseWidget(
      databaseCall: database.getUsersPadNotes(userModel.userId),
      isDownloadingCollection: true,
      assignId: true,
      pageGenerator: (rawData) {
        List<Map<String, dynamic>> padContent = rawData[AppConstants.content];
        return ListView(
          children: _arrangeInGroupOfTwo(padContent)
            .map((padRow) => Row(
              children: padRow.map((json) {
                PadNote padNote = PadNote.fromMap(json);
                return GlassContainer(
                  width: cardWidth,
                  height: Dimensions.CARD_HEIGHT,
                  rounding: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
                  padding: EdgeInsets.all(4),
                  onTap: () {
                    if (padNote.isLocked) {
                      AppPreferences.getPin()
                        .then((userPin) => InfoSeriesPopup.showPinLoginPopUp(context,
                          userModel.userId, userPin ?? "",
                          onPop: () {},
                          onPinSucess: () => Navigation.openEditPadNote(context, padNote: padNote)));
                    } else {
                      Navigation.openEditPadNote(context, padNote: padNote);
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: TextDisplay(
                          text: padNote.title,
                          fontWeight: FontWeight.w600)),
                      
                      TextDisplay(text: padNote.updateDate?.chatFormatted ?? "")
                    ],
                  ));
              }).toList(),
            )).toList()
          );      
      },
      downloadMethod: DownloadMethod.stream);
  }

  List<List<Map<String, dynamic>>> _arrangeInGroupOfTwo(List<Map<String, dynamic>> notes) {
    List<List<Map<String, dynamic>>> newNotes = [];
    for (int i = 0; i < notes.length; i+=2) {
      if (i + 2 <= notes.length) {
        newNotes.add(notes.sublist(i, i + 2));
      } else if (i < notes.length) {
        newNotes.add([notes[i]]);
      }
    }
    return newNotes;
  }
}