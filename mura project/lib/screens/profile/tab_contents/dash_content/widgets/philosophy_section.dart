import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/popups/info_series_popup.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/controllers/firebase/database.dart';
import '../../../../../objects/user_info.dart';
import 'package:video_player/video_player.dart';

class PhilosophySection extends StatefulWidget {
  const PhilosophySection(
      {super.key,
      required this.philosophy,
      required this.profileBelongsToUser,
      required this.onChange,
      required this.fontSize,
      required this.userID});

  final String philosophy;
  final bool profileBelongsToUser;
  final Function(String) onChange;
  final FontSize fontSize;
  final String userID;

  @override
  State<PhilosophySection> createState() => _PhilosophySectionState();
}

class _PhilosophySectionState extends State<PhilosophySection> {
  final GlobalKey<MainPopUpContentState> _spuKey = GlobalKey<MainPopUpContentState>();
  bool? _isGroupProgram;

  late VideoPlayerController? _videoController;
  final Completer<void> _viewBuiltCompleter = Completer<void>();
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late Database database;
  late UserInfo currentUserInfo;
  late UserModel userModel;
  bool dashPopUp = false;
  bool dashCheck = false;
  bool databaseDownloadCheck = false;
  @override
  void initState() {
    _controller.text = widget.philosophy;
    _focusNode.addListener(_onFocusChange);
    WidgetsBinding.instance.addPostFrameCallback((_) => _viewBuiltCompleter.complete());
    super.initState();
  }

    void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      // The keyboard has been dismissed
      _handleKeyboardDismissed();
    }
  }

  void _handleKeyboardDismissed() {
    // Add your logic here to execute something when the keyboard is dismissed
    if(dashCheck == false){
      InfoSeriesPopup.showDashPopUp(1, context, currentUserInfo, database, userModel, openTextField, _isGroupProgram, _spuKey, _videoController);
    }
  }
    // Function to open the TextField
  void openTextField() {
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: widget.userID);

    _videoController = null;
    _viewBuiltCompleter.future.then((_) async {
      if (!databaseDownloadCheck) {
        currentUserInfo = UserInfo();
        databaseDownloadCheck = true;
        await database.downloadUserInfo(userId: widget.userID).then((snapshot) {
          currentUserInfo = UserInfo.fromSnapshot(snapshot);
        
          dashCheck = currentUserInfo.infoSeries?.dash ?? false;
          if (dashCheck == false && !dashPopUp) {
            dashPopUp = true;
            InfoSeriesPopup.showDashPopUp(0, context, currentUserInfo, database, userModel,  openTextField, _isGroupProgram, _spuKey, _videoController);
            _videoController = null;
          }
        });
    }});
    return Padding(
        padding: EdgeInsets.symmetric(
            vertical: Dimensions.THIN_MARGIN, horizontal: Dimensions.SLIM_MARGIN),
        child: GlassContainer(
            padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
            width: MediaQuery.of(context).size.width,
            child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                maxLines: 2,
                readOnly: !widget.profileBelongsToUser,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                    hintText: AppLanguage.philosophyHint,
                    hintStyle:
                        TextStyle(color: FontColor.feint.color, fontWeight: FontWeight.normal),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
                onSubmitted: widget.onChange,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(AppConstants.maxPhilosophyLength),
                ])));
  }
}
