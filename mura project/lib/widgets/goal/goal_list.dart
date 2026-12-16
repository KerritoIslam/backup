import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/goal/widgets/goal/goal_spu.dart';
import 'package:mura/widgets/goal/widgets/goal/goal_view.dart';
import '../../objects/user_info.dart';

class GoalList extends StatefulWidget {
  const GoalList({
    super.key,
    this.goals,
    this.upsert,
    this.showPU = true,
    this.hasAccess = true,
    this.editTitleOnly = false,
    this.onGoalTitleChange,
    this.selectableDays,
    this.profileView = false,
    this.programView = false,
    this.groupProgram = false,
    this.program,
    this.userInfo,
    this.scrollController,
  });

  final bool showPU;
  final List<Goal>? goals;
  final Function? upsert;
  final bool hasAccess;
  final bool editTitleOnly;
  final Function(String)? onGoalTitleChange;
  final List<int>? selectableDays;
  final bool profileView;
  final bool programView;
  final bool groupProgram;
  final Program? program;
  final UserInfo? userInfo;
  final ScrollController? scrollController;

  @override
  GoalListState createState() => GoalListState();
}

class GoalListState extends State<GoalList> {
  bool _hasActionSteps = true;
  bool _hasShownNoGoalOrASWarning = false;

   @override
  void initState() {
    if(widget.showPU){
      WidgetsBinding.instance.addPostFrameCallback((_) => _showNoGoalsASWarning());
    }
    super.initState();
    Future.delayed(Duration.zero, () async {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() {
          _showNoGoalsASWarning();
        });
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    if (widget.goals != null) {
      _hasActionSteps = widget.goals!.where((e) => e.steps != null && e.steps!.isNotEmpty).isNotEmpty;
    }
    return ListView.builder(
      itemCount: widget.goals?.length ?? 0,
      controller: widget.scrollController,
      itemBuilder: (context, index) {
        return GoalView(
          widget.goals![index],
          index: index,
          upsert: widget.upsert,
          hasAccess: widget.hasAccess,
          editTitleOnly: widget.editTitleOnly,
          onGoalTitleChange: widget.onGoalTitleChange,
          selectableDays: widget.selectableDays,
          profileView: widget.profileView,
          programView: widget.programView,
          groupProgram: widget.groupProgram,
          program: widget.program,
          currentUsersInfo: widget.userInfo,
        );
      },
    );
  }

  addGoal(BuildContext context) {
    final numberOfGoals = widget.goals?.length ?? 0;
    if (widget.hasAccess && numberOfGoals < AppConstants.maxGoals) {
      goalAddEditSlidingPopUp(
        context,
        title: AppLanguage.addGoal,
        upsert: (Goal goal) => 
          widget.upsert?.call(numberOfGoals, goal, false),
      );
    }
  }

  void _showNoGoalsASWarning() {
    if ((widget.goals == null || widget.goals!.isEmpty || !_hasActionSteps) 
      && !_hasShownNoGoalOrASWarning && widget.hasAccess) {
      AppDialog.messageDialog(
        context,
        message: AppLanguage.noGoalsOrASWarning,
        buttonText: AppLanguage.createGoal,
        onOkClick: () => addGoal(context),
      );
      _hasShownNoGoalOrASWarning = true;
    }
 }
}