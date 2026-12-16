import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/screens/profile/tab_contents/dash_content/widgets/program_header/widgets/bcast_popup_dialog_content.dart';
import 'package:mura/screens/profile/tab_contents/dash_content/widgets/program_header/widgets/reorder_popup_dialog_content.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/options_menu.dart';
import 'package:mura/widgets/program_dialog_content/program_dialog_content.dart';
import 'package:mura/widgets/sesh_dialog_content/sesh_dialog_content.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/objects/user_info.dart';

class ProgramHeaderMenuButton extends StatefulWidget {
  const ProgramHeaderMenuButton(
      {super.key,
      required this.userInfo,
      required this.programsList,
      required this.seshList,
      required this.filter});

  final List<Program> programsList;
  final List<Sesh> seshList;
  final UserInfo? userInfo;
  final String? filter;
  @override
  State<ProgramHeaderMenuButton> createState() =>
      _ProgramHeaderMenuButtonState();
}

class _ProgramHeaderMenuButtonState extends State<ProgramHeaderMenuButton> {
  bool _isDown = false;
  late UserModel userModel;
  late Database database;
  bool? _isGroupProgram;
  final GlobalKey<MainPopUpContentState> _spuKey =
      GlobalKey<MainPopUpContentState>();

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    return Padding(
      padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
      child: OptionsMenu(
        isDisabled: widget.filter == null,
        customChild: Opacity(
          opacity: widget.filter == null ? AppConstants.disabledOpacity : 1,
          child: Container(
            height: Dimensions.TABBAR_HEIGHT,
            width: Dimensions.TABBAR_HEIGHT - 2 * Dimensions.THIN_MARGIN,
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING)),
            child: Icon(Icons.menu, color: _isDown ? AppColors.mainAccent : AppColors.black),
          ),
        ),
        customOnTapDown: () => setState(() {
          _isDown = true;
        }),
        customOnTapUp: () => setState(() {
          _isDown = false;
        }),
        listItems: widget.filter == null
          ? []
          : [
          OptionsMenuItem(
            icon: Icons.create_sharp,
            text: TextDisplay(
                text: AppLanguage.create,
                fontColor: FontColor.primary,
                fontSize: FontSize.large),
            onTap: () {
              Navigator.pop(context);
              if (widget.filter == AppLanguage.sesh) {
                _seshSPU();
              } else if (widget.filter == AppLanguage.programs) {
                _programSPU();
              }
            },
            isLast: false,
          ),
          OptionsMenuItem(
            icon: Icons.reorder_sharp,
            text: TextDisplay(
                text: AppLanguage.reorder,
                fontColor: FontColor.primary,
                fontSize: FontSize.large),
            onTap: () {
              Navigator.pop(context);
              if (widget.filter == AppLanguage.sesh && widget.seshList.isEmpty) return;
              if (widget.filter == AppLanguage.programs && widget.programsList.isEmpty) return;
              _launchDialog(
                context,
                ProgramReorderPopupDialogContent(
                  programsList: widget.programsList,
                  seshList: widget.seshList,
                  isSesh: widget.filter == AppLanguage.sesh),
              );
            },
            isLast: false,
          ),
          OptionsMenuItem(
            icon: AssetImage(Assets.broadcast_unselected),
            text: TextDisplay(
                text: AppLanguage.bcast,
                fontColor: FontColor.primary,
                fontSize: FontSize.large),
            onTap: () {
              Navigator.pop(context);
              _launchDialog(
                  context,
                  ProgramBcastPopupDialogContent(
                    seshList: widget.seshList,
                    isSesh: widget.filter == AppLanguage.sesh,
                    programsList: widget.programsList));
            },
            isLast: true,
          ),
        ],
      ),
    );
  }

  void _seshSPU() => SlidingPopUp.slidingPopUpBottom(context,
      height: SlidingPopUpHeight.almostFull,
      title: AppLanguage.newSesh,
      child: Expanded(
        child: SeshDialogContent(
          Sesh.InitializeDraft(userModel.userId),
          onDone: (Sesh sesh) async {
            AppDialog.loadingDialog(context);
            sesh.calculateAndSetRecurrenceStartAndEndDateTime();
            sesh.nextOccurenceDateTime = sesh.calenderStartTime;
            database
                .uploadNewSesh(sesh.toMap(), userModel.firstName, null, sesh.title)
                .then((seshSession) {
              sesh.chatId = seshSession.chatId;
              sesh.id = seshSession.seshId;

              _popLoadingIndicatorAndForm();

              Navigation.goToSeshScreens(context,
                  showPopUpOnEnter: () => AppDialog.messageDialog(context,
                      message: AppLanguage.seshOgaMessage,
                      fontSize: FontSize.large),
                  sesh: sesh);
            });
          },
        ),
      ));

  void _programSPU() => SlidingPopUp.slidingPopUpBottom(
        context,
        key: _spuKey,
        height: SlidingPopUpHeight.almostFull,
        title: _getSlidingPUTitle,
        child:
            ProgramEditCreateDialogContent(Program.InitializeDraft(userModel),
                onDone: (Program program) async {
          if (program.isGroup ?? false) {
            program.nextOccurenceDateTime = program.nextOccurrenceStartTime();
          }
          database
              .uploadNewProgram(program, userModel.firstName, null)
              .then((Map<String, dynamic> uploadedProgramMap) {
            Program uploadedProgram = Program.fromMap(uploadedProgramMap);
            _popLoadingIndicatorAndForm();
            Navigation.goToProgramScreens(context,
                program: uploadedProgram,
                showPopUpOnEnter: () => AppDialog.messageDialog(context,
                    message: AppLanguage.programPostCreationPopUpMessage,
                    fontSize: FontSize.large));
          });
        }, onIsGroupChange: (bool isGroup) {
          _isGroupProgram = isGroup;
          _spuKey.currentState?.setTitle(_getSlidingPUTitle);
        }),
      );

  void _popLoadingIndicatorAndForm() {
    Navigator.pop(context);
    Navigator.pop(context);
  }

  _launchDialog(BuildContext context, Widget content) =>
      AppDialog.glassDialog(context,
          content: content, height: DialogPopUpHeight.large);

  String get _getSlidingPUTitle => _isGroupProgram == null
      ? AppLanguage.newProgram
      : _isGroupProgram!
          ? AppLanguage.groupProgram
          : AppLanguage.personalProgram;
}