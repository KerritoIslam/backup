import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/checklist.dart';
import 'package:mura/objects/eval.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/dialogs/program_agenda_pu.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/program/widgets/main_view_content/main_view_content.dart';
import 'package:geolocator/geolocator.dart';

import 'widgets/main_view_content/functions/price_button_on_tap.dart';
import 'widgets/main_view_content/functions/program_disabled.dart';

class ProgramView extends StatefulWidget {
  const ProgramView(
      {super.key,
      required this.checklist,
      required this.program,
      required this.userInfo,
      this.onTagClick,
      this.currentPosition,
      this.onTap,
      this.reloadPage,
      this.profileView = false,
      this.onUnFave,
      this.onProgramEdit,
      this.isFave = false,
      this.isBcast = false,});
  final Position? currentPosition;
  final Checklist checklist;
  final Function(String value)? onTagClick;
  final Program program;
  final UserInfo userInfo;
  final VoidCallback? onTap;
  final Function(Program)? onProgramEdit;
  final Function()? reloadPage;
  final bool isFave;
  final bool profileView;
  final Function(String)? onUnFave;
  final bool isBcast;

  @override
  State<ProgramView> createState() => _ProgramViewState();
}

class _ProgramViewState extends State<ProgramView> {
  double height = 0;
  String? authorName;
  Rating? averageRating;
  String? userType;
  String _errorMessage = "";
  late UserModel _userModel;
  late Database database;
  bool userAlreadyHaveMaxGoals = false;

  @override
  void initState() {
    height = widget.profileView ? 110 : height;
    UserInfo().alreadyHaveMaxGoals(widget.userInfo.userId).then((value) {
       userAlreadyHaveMaxGoals = value;
        setState(() {});
      });
    super.initState();
    _getAuthorName();
  }

  @override
  Widget build(BuildContext context) {
    _userModel = UserModel.of(context);
    database = Database(userId: _userModel.userId);
    height = MediaQuery.of(context).size.height *
        ((widget.profileView && !widget.isFave) ? 0.13 : 0.165);
    final program = widget.program;
    return FlexibleGlass(
      height: height,
      expandedHeight: height,
      expansionDuration: const Duration(milliseconds: 400),
      rounding: BorderRadius.zero,
      onTap: (isTapped) {
        if (widget.isBcast) {
          Navigation.goToSeek(context, programId: program.id);
        } else if (widget.isFave) {
          programAgendaSlidingPopUp(context, program: widget.program, reloadPage: widget.reloadPage);
        } else if (widget.profileView) {
          _onJoinEnterTap(program);
        } else {
          programAgendaSlidingPopUp(context, program: widget.program, reloadPage: widget.reloadPage);  
        }
      },
      child: Wrap(
        children: [
          ProgramViewMainViewContent(
            currentPosition: widget.currentPosition,
            height: height,
            program: program,
            reloadPage: widget.reloadPage,
            isFave: widget.isFave,
            isReported:
                widget.userInfo.reports?.map((e) => e.id).toList().contains(program.id) ?? false,
            profileView: widget.profileView,
            userInfo: widget.userInfo,
            onUnFave: widget.onUnFave,
            isBcast: widget.isBcast,
            checklist: widget.checklist,
            onProgramEdit: widget.onProgramEdit,
          ),
        ],
      ),
    );
  }

  void _onJoinEnterTap(Program program) => priceButtonOnTap(
        context,
        userInfo: widget.userInfo,
        currentPosition: widget.currentPosition,
        programDisabled: _programDisabled,
        errorMessage: _errorMessage,
        program: widget.program,
        database: database,
        reloadPage: widget.reloadPage,
        userModel: _userModel,
        programScreens: false,
        userAlreadyParticipant:
            widget.program.userIsParticipantAuthor(_userModel.userId),
  );
  bool get _programDisabled => programDisabled(
      widget.program, _userModel, widget.userInfo, widget.checklist,
      setErrorMessage: (String error) => setState(() => _errorMessage = error), userAlreadyHaveMaxGoals: userAlreadyHaveMaxGoals);

  _getAuthorName() async {
    final database =  Database();
    final authorSnapshot = await database.downloadUserInfo(userId: widget.program.author);
    final author = UserInfo.fromSnapshot(authorSnapshot);

    averageRating = author.averageRating;
    userType = author.userType;

    String authorTitle = AppMethods.abbreviatedTitleStringFromConstant(author.title);
    authorTitle = authorTitle.isEmpty ? '' : '$authorTitle ';

    setState(() {
      authorName = '$authorTitle${author.firstName}';
    });
  }
}