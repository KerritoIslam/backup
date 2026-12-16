import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/eval_content/widgets/eval_post_input.dart';
import 'package:mura/screens/profile/tab_contents/eval_content/widgets/program_selector.dart';
import 'package:mura/screens/profile/tab_contents/eval_content/widgets/rating_selector.dart';
import 'package:mura/widgets/collapsible_content.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/popups/info_series_popup.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

import '../../../../miscellaneous/constants/assets.dart';
import '../../../../miscellaneous/constants/dimensions.dart';
import '../../../../objects/eval.dart';
import 'widgets/eval_filter_head.dart';
import 'widgets/eval_post_card.dart';

class EvalContent extends StatefulWidget {
  const EvalContent(
      {super.key,
      required this.userInfo,
      this.scrollController,
      this.initialProgramId});

  final UserInfo userInfo;
  final String? initialProgramId;
  final ScrollController? scrollController;

  @override
  State<EvalContent> createState() => _EvalContentState();
}

class _EvalContentState extends State<EvalContent>
    with TickerProviderStateMixin {
  final Completer<void> _viewBuiltCompleter = Completer<void>();

  GlobalKey<CollapsibleContentState> collapseKey =
      GlobalKey(debugLabel: 'collapse_key');
  late TextEditingController evaluationController;
  late UserType? userType;
  late UserModel userModel;
  late Database database;
  bool profileBelongsToUser = false;
  bool canUserLeaveEval = true;
  double inputBoxHeight = 85;
  Map rawMap = {};
  double ratingProgramSelectorHeight = 75;
  bool _userHasDoneFirstEval = false;
  bool _userCanAddRating = false;
  String selectedProgram = "";
  String selectedRating = "";
  bool evalPopUp = false;
  bool evalCheck = false;
  bool databaseDownloadCheck = false;
  late UserInfo currentUserInfo;
  String _selectedFilter = AppLanguage.stack;
  late final PaginationDataService _evalPaginatian;

  @override
  void initState() {
    evaluationController = TextEditingController();
    userType = widget.userInfo.getUserType();
    _evalPaginatian = PaginationDataService(data: _getfilteredUserEvals, itemsPerPage: 20);
    WidgetsBinding.instance.addPostFrameCallback((_) => _viewBuiltCompleter.complete());
    super.initState();
  }

  @override
  void dispose() {
    evaluationController.dispose();
    _evalPaginatian.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    _viewBuiltCompleter.future.then((_) async {
      database = Database(userId: widget.userInfo.userId);
      database.downloadListOfPrograms(programIds)
          .then((rawData) => setState(() => rawMap = rawData));
      if (!databaseDownloadCheck) {
        currentUserInfo = UserInfo();

        databaseDownloadCheck = true;
        final snapshot =
            await database.downloadUserInfo(userId: userModel.userId);
        currentUserInfo = UserInfo.fromSnapshot(snapshot);
      }

      Future.delayed(Duration(seconds: 1), () {
        evalCheck = currentUserInfo.infoSeries?.eval ?? false;
        if (evalCheck == false && evalPopUp == false) {
          evalPopUp = true;
          InfoSeriesPopup.showEvalPopUp(
              0, context, currentUserInfo, userModel, database);
        }
      });
    });
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    final userInfo = widget.userInfo;
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);

    profileBelongsToUser = userInfo.userId == userModel.userId;
    List<Eval> evals = _getfilteredUserEvals;
    _userHasDoneFirstEval =
        widget.userInfo.evals?.where((e) => e.author == userModel.userId).isNotEmpty ?? false;
    final deletedPrograms = userInfo.deletedPrograms ?? [];
    _userCanAddRating = !profileBelongsToUser && !_userHasDoneFirstEval;
    List<Program> programs = _getEvalProgramsList(rawMap[AppConstants.content] ?? {}, deletedPrograms, userInfo);
    
    double snapHeight = _getSnapHeight(programs.isNotEmpty);
    if (programs.map((e) => e.id).contains(widget.initialProgramId)) {
      selectedProgram = widget.initialProgramId ?? "";
    }
    return CollapsibleContent(
      scrollController: widget.scrollController,
      key: collapseKey,
      snapHeight: snapHeight,
      collabsible: SizedBox(
        height: snapHeight,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (canUserLeaveEval)
                  AnimatedContainer(
                    duration: Duration(milliseconds: 1),
                    decoration: BoxDecoration(color: AppColors.white),
                    height: inputBoxHeight),
                Container(
                  height: ratingProgramSelectorHeight,
                  decoration: BoxDecoration(
                      color: (_userCanAddRating) ? selectedColor : AppColors.offWhite,
                      gradient: selectedColor == null && _userCanAddRating 
                        ? LinearGradient(
                          colors: const [
                            AppColors.redGradient,
                            AppColors.offWhite,
                            AppColors.greenGradient]) 
                        : null)),
                ]),
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 3.0, sigmaY: 3.0),
              child: Column(
                children: [
                  if (canUserLeaveEval)
                    EvalPostInput(
                      onSubmitted: (value) {
                        final title = programs.firstWhere((program) => program.id == selectedProgram).title;
                        _onSubmitted(value, title);
                      },
                      onHeightChange: (height) {
                        setState(() {
                          inputBoxHeight = height;
                        });
                      },
                      snapHeight: inputBoxHeight,
                      evaluationController: evaluationController),
                  SizedBox(
                    height: ratingProgramSelectorHeight,
                    child: Column(
                      mainAxisAlignment: (_userCanAddRating)
                          ? MainAxisAlignment.spaceBetween
                          : MainAxisAlignment.end,
                      children: [
                        if (_userCanAddRating)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: Dimensions.THIN_MARGIN, horizontal: Dimensions.SLIM_NORMAL_MARGIN).copyWith(bottom: 0),
                            child: RatingSelector(
                              selectedRating: selectedRating,
                              onTap: (String asset) {
                                setState(() => selectedRating =
                                    selectedRating == asset
                                        ? ""
                                        : asset);
                              }),
                          ),
                        Expanded(
                          child: ProgramSelector(
                            database: database,
                            eval: evals,
                            programs: programs,
                            userId: userModel.userId,
                            canAddRating: _userCanAddRating,
                            initialProgramId: widget.initialProgramId,
                            onChanged: (String value) => setState(() {
                                selectedProgram = value;

                                int programIndex = programs.indexWhere((element) => element.id == selectedProgram);

                                if (programIndex != -1) {
                                  final selectedProgramInstance = programs[programIndex];
                                  if (selectedProgramInstance.runtimeType is DeletedProgram) {
                                    canUserLeaveEval = true;
                                  } else {
                                    if (selectedProgramInstance.isGroup ?? false) {
                                      bool? hasCompletedFirstClass = selectedProgramInstance.firstOccurenceEndTime?.isBefore(DateTime.now().subtract(Duration(minutes: 30)));
                                      canUserLeaveEval = hasCompletedFirstClass ?? false;
                                    } else {
                                      canUserLeaveEval = selectedProgramInstance.isPlanAccepted;
                                    }
                                  }
                                }
                              })),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: -5,
              child: Container(
                height: 10,
                decoration: BoxDecoration(
                    gradient: LinearGradient(colors: const [
                  AppColors.redGradient,
                  AppColors.offWhite,
                  AppColors.greenGradient,
                ]))),
            )
          ],
        )),
      hookContent: [
        Space(),
        EvalFilterHead(
          evals: userInfo.evals ?? [],
          selectedFilter: _selectedFilter,
          userInfo: userInfo,
          onSelectFilter: _onFilterTap
        )
      ],
      bottom: (scrollController) => InfiniteScrollListView<Eval>(
          paginationService: _evalPaginatian,
          emptyListWidget: _noEvalsFound,
          scrollController: scrollController,
          itemBuilder: (data, index, _) => EvalPostCard(
            eval: data,
            isStacked: _selectedFilter == AppLanguage.stack,
            showComments: _selectedFilter == AppLanguage.comments,
            currentUserInfo: widget.userInfo,
            profileBelongsToUser: profileBelongsToUser,
          ),
        ));
  }

    Widget get _noEvalsFound => SizedBox(
        height: MediaQuery.of(context).size.height * 0.25,
        child: Center(
            child: TextDisplay(
          text: profileBelongsToUser
              ? AppLanguage.youGottenYourFirstEval
              : AppLanguage.noEvalsYet,
          fontSize: FontSize.xlarge,
          fontWeight: FontWeight.bold,
        )),
      );

  void _onSubmitted(String value, String selectedTitle) async {
    String errorMessage = "";
    if (value.trim().isEmpty) {
      errorMessage = AppLanguage.emptyEvaluationError;
    }
    if (selectedProgram.trim().isEmpty) {
      errorMessage = AppLanguage.emptyProgramError;
    }
    if (!_userHasDoneFirstEval && selectedRating.trim().isEmpty) {
      errorMessage = AppLanguage.emptyRatingError;
    }

    if (errorMessage.isNotEmpty) {
      AppDialog.messageDialog(context, message: errorMessage);
      setState(() {
        evaluationController.text = '';
      });
    } else {
      String rating = "";
      switch (selectedRating) {
        case Assets.positive:
          rating = AppConstants.positive;
          break;
        case Assets.lean_positive:
          rating = AppConstants.leanPositive;
          break;
        case Assets.neutral:
          rating = AppConstants.neutral;
          break;
        case Assets.lean_negative:
          rating = AppConstants.leanNegative;
          break;
        case Assets.negative:
          rating = AppConstants.negative;
          break;
        default:
          rating = "";
      }

      late Eval eval;
      if (_userHasDoneFirstEval) {
        final List<Eval> evals = widget.userInfo.evals ?? [];
        eval = evals.firstWhere((e) => e.author == userModel.userId);
      } else {
        eval = Eval(
          author: userModel.userId,
          rating: Eval.ratingFromString(rating),
        );
      }

      eval.addEvalPost(
          content: value,
          programId: selectedProgram,
          programTitle: selectedTitle);
      setState(() {
        evaluationController.text = '';
        selectedProgram = "";
        selectedRating = "";
        if (widget.userInfo.evals == null) {
          widget.userInfo.evals = [eval];
        } else if (_userHasDoneFirstEval) {
          int index = widget.userInfo.evals
                  ?.indexWhere((element) => element.id == eval.id) ??
              -1;
          if (index != -1) {
            widget.userInfo.evals?[index] = eval;
          }
        } else {
          widget.userInfo.evals?.add(eval);
        }
      });
      setState(() {});
      await database.updateUserEvalsList(
          eval: eval.toMap(), userId: widget.userInfo.userId);
    }
  }

  List<String> get programIds {
    final evals = widget.userInfo.evals ?? [];
    
    int userEvalIndex = evals.indexWhere((eval) => eval.author == userModel.userId);
    Eval? userEval = (userEvalIndex != -1) ? evals[userEvalIndex] : null; 
    Iterable<String> evalProgramIds = userEval?.posts?.map((post) => post.programId) ?? [];

    List<String> programIds = widget.userInfo.programs
            ?.where((element) => !evalProgramIds.contains(element))
            .toList() ??
        [];
    return programIds;
  }

  List<Eval> get _getfilteredUserEvals {
    List<Eval> evals = widget.userInfo.evals ?? [];
    if (_selectedFilter == AppLanguage.helpful) {
      List<Eval> helpfulfiltered = [];
      for (var eval in evals) {
        final helpfulPosts = eval.posts?.where((post) => post.helpful?.isNotEmpty ?? false) ?? [];
        if (helpfulPosts.isNotEmpty) {
          final helpfulEvals = helpfulPosts.map((post) => Eval(author: eval.author, rating: (post.id == eval.posts?.first.id) ? eval.rating : Rating.none, posts: [post]));
          helpfulfiltered.addAll(helpfulEvals);
        }
      }
      helpfulfiltered.sort((a, b) => (b.posts?.first.helpful?.length ?? 0).compareTo((a.posts?.first.helpful?.length ?? 0)));
      return helpfulfiltered;
    } else if (_selectedFilter == AppLanguage.comments) {
      List<Eval> comments = [];
      for (var eval in evals) {
        if (eval.posts != null && eval.posts!.length > 1) {
          comments.addAll(eval.posts!.sublist(1).map((post) => Eval(author: eval.author, rating: Rating.none, posts: [post])).toList());
        }
      }
      comments.sort((a, b) => b.posts!.first.datetime.compareTo(a.posts!.first.datetime));
      return comments;
    }
    evals.sort((a, b) {
      if ((b.posts?.isEmpty ?? true) && (a.posts?.isEmpty ?? true)) return 0;
      if (b.posts?.isEmpty ?? true) return -1;
      if (a.posts?.isEmpty ?? true) return 1;
      return b.posts!.first.datetime.compareTo(a.posts!.first.datetime);
    });
    return evals;
  }

  List<Program> _getEvalProgramsList(Map<String , dynamic> rawData, List<DeletedProgram> deletedPrograms, UserInfo userInfo) {
    List<Program> programs = [];

    List<Eval> evals = widget.userInfo.evals ?? [];
    int userEvalIndex = evals.indexWhere((eval) => eval.author == userModel.userId);
    Eval? userEval = (userEvalIndex != -1) ? evals[userEvalIndex] : null; 
    Iterable<String> evalProgramIds = userEval?.posts?.map((post) => post.programId) ?? [];

    // adding deleted programs
    if (deletedPrograms.isNotEmpty) {
      for (var tempProgram in deletedPrograms) {
        if (tempProgram.deleteDate.difference(DateTime.now()).inDays >= 7) {
          if (tempProgram.program.id != null) {
            database.deleteUserDeletedProgramList(
                programId: tempProgram.program.id!,
                userId: userInfo.userId);
            widget.userInfo.deletedPrograms?.removeWhere((element) =>
                element.program.id == tempProgram.program.id);
          }
        } else {
          final program = tempProgram.program;
          bool userisSG0 =
              program.specialGuest?.contains(userModel.userId) ?? false;
          bool userHasFE0 = program.firstExperienceList?.getFirstExpByUserId(userModel.userId)?.isAlreadyCompleted ?? false;
          if (userHasFE0 &&
              !userisSG0 &&
              !evalProgramIds.contains(program.id)) {
            programs.add(program);
          }
        }
      }
    }
    // adding current programs
    rawData.forEach((key, value) {
      var program = Program.fromMap(value);
      program.id = key;
      bool userisSG =
          program.specialGuest?.contains(userModel.userId) ?? false;
      bool userHasFE = program.firstExperienceList
              ?.hasUserFinishedFE(userModel.userId) ??
          false;
      if (userHasFE && !userisSG && !evalProgramIds.contains(key)) {
        programs.add(program);
      }
    });

    return programs;
  }

  double _getSnapHeight(bool hasPrograms) {
    if (!hasPrograms || profileBelongsToUser) return 0;

    ratingProgramSelectorHeight = (_userCanAddRating) ? 75 : 35;
    return (canUserLeaveEval)
        ? inputBoxHeight + ratingProgramSelectorHeight
        : ratingProgramSelectorHeight;
  }

  Color? get selectedColor {
    switch (selectedRating) {
      case Assets.negative:
        return AppColors.redGradient;
      case Assets.lean_negative:
        return AppColors.redGradient2;
      case Assets.neutral:
        return AppColors.offWhite;
      case Assets.lean_positive:
        return AppColors.greenGradient2;
      case Assets.positive:
        return AppColors.greenGradient;
      default:
       return null;
    }
  }

  void _onFilterTap(String selectedFilter, Map<String, dynamic> rawData) {
    if (_selectedFilter != selectedFilter) {
      List<Eval> eval = widget.userInfo.evals ?? [];
      switch (_selectedFilter) {
        case AppLanguage.stack:
          List visitedStack = rawData[AppLanguage.stack] ?? [];
          final newList = eval.where((eval) {
            int index = visitedStack.indexWhere((element) => element[AppConstants.id] == eval.id);
            if (index != -1) {
              final visitedCount = visitedStack[index][AppConstants.post];
              final currentCount = eval.posts?.length ?? 0;
              if (visitedCount == 0 && currentCount > 0) {
                return true;
              }
            }
            return false;
          });
          if (newList.isNotEmpty) {
            final stackedEvals = eval.map((eval) => { AppConstants.id: eval.id, AppConstants.post: eval.posts?.length ?? 0 });
            database.updateUserVisitedDocumentField(widget.userInfo.userId, AppLanguage.stack, stackedEvals);
          }
          break;
        case AppLanguage.leanRating:
          List visitedRating = rawData[AppLanguage.leanRating] ?? [];
          final newList = eval.where((element) => !visitedRating.contains(element.id));
          if (newList.isNotEmpty) {
            database.updateUserVisitedDocumentField(widget.userInfo.userId, AppLanguage.leanRating, eval.map((e) => e.id));
          }
          break;
        case AppLanguage.helpful:
          final helpfulPosts = <String>[];
          for (var eval in eval) {
            final evalhelpful = eval.posts
                  ?.where((post) => post.helpful?.isNotEmpty ?? false)
                  .map((e) => "${e.id}") ?? [];
            if (evalhelpful.isNotEmpty) {
              helpfulPosts.addAll(evalhelpful);
            }
          }
          List visitedHelpful = rawData[AppLanguage.helpful] ?? [];
          final newList = helpfulPosts.where((element) => !visitedHelpful.contains(element));
          if (newList.isNotEmpty) {
            database.updateUserVisitedDocumentField(widget.userInfo.userId, AppLanguage.helpful, helpfulPosts);
          }
          break;
        case AppLanguage.comments:
          List visitedComments = rawData[AppLanguage.comments] ?? [];
          final commentsPost = <String>[];
          for (var eval in eval) {
            final evalComments = eval.posts?.sublist(1).map((e) => "${e.id}") ?? [];
            if (evalComments.isNotEmpty) {
              commentsPost.addAll(evalComments);
            }
          }
          final newList = commentsPost.where((element) => !visitedComments.contains(element));
          if (newList.isNotEmpty) {
            database.updateUserVisitedDocumentField(widget.userInfo.userId, AppLanguage.comments, commentsPost);
          }
          break;
        default:
          break;
      }
      setState(() {
        _selectedFilter = selectedFilter;
        _evalPaginatian.didChangeDependencies(_getfilteredUserEvals);
      });
    }
  }  
}
