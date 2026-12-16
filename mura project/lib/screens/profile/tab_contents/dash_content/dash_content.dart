import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/controllers/location_methods.dart';
import 'package:mura/extensions/int.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/dash_content/widgets/expandable_info.dart';
import 'package:mura/screens/profile/tab_contents/dash_content/widgets/intro_video.dart';
import 'package:mura/screens/profile/tab_contents/dash_content/widgets/philosophy_section.dart';
import 'package:mura/screens/profile/tab_contents/dash_content/widgets/program_header/program_header.dart';
import 'package:mura/widgets/collapsible_content.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/program/program_view.dart';
import 'package:mura/widgets/sesh/sesh_view.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:geolocator/geolocator.dart';

import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';

import 'package:mura/widgets/space.dart' as sp;


class DashContent extends StatefulWidget {
  const DashContent({
    super.key,
    required this.userInfo,
    this.scrollController,
  });
  final UserInfo userInfo;
  final ScrollController? scrollController;

  @override
  State<DashContent> createState() => _DashContentState();
}

class _DashContentState extends State<DashContent> with RouteAware {
  late Database database;
  late UserModel userModel;
  Position? currentPosition;

  double snapHeight = 185;
  double offset = 0;
  bool profileBelongsToUser = false;
  bool _experienceIsExpanded = false;
  bool _helpedIsExpanded = false;
  bool _ratingIsExpanded = false;

  late final PaginationProvider _programPagination;
  late final PaginationProvider _seshPagination;
  late final ValueNotifier _filterSelectionNotifier;

  @override
  void initState() {
    _getCurrentPosition();
    _filterSelectionNotifier = ValueNotifier(null);
    database = Database(userId: widget.userInfo.userId);
    _programPagination = PaginationService(
        query: database.getPrograms((collection) => collection
            .where(AppConstants.author, isEqualTo: widget.userInfo.userId)
            .orderBy(AppConstants.rank)),
        itemsPerPage: 15);
    _seshPagination = PaginationService(
        query: database.getSeshes((collection) => collection
            .where(AppConstants.author, isEqualTo: widget.userInfo.userId)
            .orderBy(AppConstants.rank)),
        itemsPerPage: 15);
    super.initState();
  }

  @override
  void dispose() {
    _filterSelectionNotifier.dispose();
    _programPagination.dispose();
    _seshPagination.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userInfo = widget.userInfo;
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    profileBelongsToUser = userInfo.userId == userModel.userId;

    final int numRatings = userInfo.evals?.length ?? 0;
    FontSize dashHeadersFontSize = FontSize.normal;
    final double experience = DateTime.now().difference(userInfo.expertTrainerSince!).inDays / 365;

    return CollapsibleContent(
      snapHeight: snapHeight,
      scrollController: widget.scrollController,
      onScrollChange: (double value) => setState(() => offset = value),
      collabsible: Container(
          color: AppColors.mainAccent,
          height: snapHeight,
          child: IntroVideo(
              introVideo: userInfo.introVideo,
              userInfo: userInfo,
              profileBelongsToUser: profileBelongsToUser)),
      hookContent: [
        sp.Space(spacing: sp.Spacing.normal),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
                child: ExpandableInfo(
                    title: AppLanguage.experience,
                    value: experience < 1 ? "<1" : experience.floor().toString(),
                    unit: AppLanguage.yrTimeUnit,
                    isExpanded: _experienceIsExpanded,
                    onTap: _experienceIsExpandedOnTap,
                    outlineValues: _helpedTrainedAt1k || _busHelpedTrainedAt5k,
                    subText: userInfo.expertTrainerSince != null
                        ? "${AppLanguage.since} ${userInfo.expertTrainerSince?.year}"
                        : "",
                    fontSize: dashHeadersFontSize)),
            Expanded(
                child: ExpandableInfo(
                    title: _middleCredentialText(userInfo),
                    value: _middleCredentialValue(userInfo),
                    unit: _helpedTrainedAt1k ? "k" : "",
                    isExpanded: _helpedIsExpanded,
                    outlineValues: _helpedTrainedAt1k || _busHelpedTrainedAt5k,
                    onTap: () => _middleCredentialOnTap(userInfo),
                    subText: userInfo.helpedTrained?.length.thousandsWithCommas ?? "",
                    fontSize: dashHeadersFontSize)),
            Expanded(
                child: ExpandableInfo(
                    title: numRatings == 0 ? AppLanguage.leanRating : AppLanguage.average,
                    value: numRatings == 0 ? "-" : null,
                    rating: numRatings == 0 ? null : userInfo.averageRating,
                    isExpanded: _ratingIsExpanded,
                    onTap: () => _ratingOnTap(userInfo, numRatings),
                    subText: numRatings.toString(),
                    fontSize: dashHeadersFontSize))
          ],
        ),
        if (offset == 0) ...[
          PhilosophySection(
            philosophy: userInfo.philosophy,
            profileBelongsToUser: profileBelongsToUser,
            onChange: database.updateDashPhilosophy,
            fontSize: dashHeadersFontSize,
            userID: userModel.userId,
          ),
          sp.Space(),
        ],
        ProgramHeader(
          userInfo: userInfo,
          database: database,
          profileBelongsToUser: profileBelongsToUser,
          filterSelectionNotifier: _filterSelectionNotifier),
      ],
      bottom: (scrollController) => ValueListenableBuilder(
            valueListenable: _filterSelectionNotifier,
            builder: (context, filter, _) {
              return Stack(
                children: [
                  if (filter != AppLanguage.sesh && filter != AppLanguage.programs) SizedBox.shrink(),
                  Visibility(
                    visible: filter == AppLanguage.sesh,
                    child: InfiniteScrollListView<Map<String, dynamic>>(
                      paginationService: _seshPagination,
                      scrollController: scrollController,
                      emptyListWidget: _noSeshFound,
                      itemBuilder: (data, index, _) {
                        Sesh currSesh = Sesh.fromMap(data);
                        if (currentPosition != null) currSesh.setDistance(currentPosition!);
                        return SeshView(
                          sesh: currSesh,
                          inSeekScreen: true,
                          checklist: userInfo.checklist!);
                      },
                    ),
                  ),
                  Visibility(
                    visible: filter == AppLanguage.programs,
                    child: InfiniteScrollListView<Map<String, dynamic>>(
                      paginationService: _programPagination,
                      scrollController: scrollController,
                      emptyListWidget: _noProgramsFound,
                      itemBuilder: (data, index, _) {
                        Program currProgram = Program.fromMap(data);
                        if (currentPosition != null) currProgram.setDistance(currentPosition!);
                        return ProgramView(
                            program: currProgram,
                            userInfo: userInfo,
                            checklist: userInfo.checklist!,
                          );
                      }),
                    )
                ],
              );
            },
          )
      );
  }
  
  Widget get _noSeshFound => SizedBox(
        height: MediaQuery.of(context).size.height * 0.25,
        child: Center(
            child: TextDisplay(
          text: widget.userInfo.userId == widget.userInfo.userId
              ? AppLanguage.youHaventCreatedASesh
              : AppLanguage.noSeshPublished,
          fontSize: FontSize.xlarge,
          fontWeight: FontWeight.bold,
        )),
      );
  
  Widget get _noProgramsFound => SizedBox(
        height: MediaQuery.of(context).size.height * 0.25,
        child: Center(
            child: TextDisplay(
          text: widget.userInfo.userId == widget.userInfo.userId
              ? AppLanguage.youHaventCreatedAProgram
              : AppLanguage.noProgramPublished,
          fontSize: FontSize.xlarge,
          fontWeight: FontWeight.bold,
        )),
      );

  bool get _helpedTrainedAt1k => (widget.userInfo.helpedTrained?.length ?? 0) >= 1000;

  bool get _busHelpedTrainedAt5k {
    if (widget.userInfo.getUserType() == UserType.business) {
      return (widget.userInfo.helpedTrained?.length ?? 0) >= 5000;
    } else {
      return false;
    }
  }

  String _middleCredentialText(UserInfo userInfo) {
    if (userInfo.getUserType() == UserType.trainer) {
      return AppLanguage.trained;
    } else if (userInfo.getUserType() == UserType.expert) {
      return AppLanguage.helped;
    } else if (userInfo.getUserType() == UserType.business) {
      return AppLanguage.served;
    } else {
      return "";
    }
  }

  String _middleCredentialValue(UserInfo userInfo) {
    if (_helpedTrainedAt1k) {
      return (userInfo.helpedTrained!.length / 1000).floor().toString();
    } else if (userInfo.helpedTrained!.isEmpty) {
      return "-";
    } else {
      return userInfo.helpedTrained!.length.toString();
    }
  }

  void _experienceIsExpandedOnTap() {
    setState(() => _experienceIsExpanded = !_experienceIsExpanded);
    Future.delayed(AppConstants.reverseAction, () => setState(() => _experienceIsExpanded = false));
  }

  void _middleCredentialOnTap(UserInfo userInfo) {
    if (_helpedTrainedAt1k) {
      setState(() => _helpedIsExpanded = !_helpedIsExpanded);
      Future.delayed(AppConstants.reverseAction, () => setState(() => _helpedIsExpanded = false));
    } else if (userInfo.helpedTrained!.isEmpty) {
      AppDialog.messageDialog(context, message: AppLanguage.noHelpedTrainedMessage);
    }
  }

  void _ratingOnTap(UserInfo userInfo, int numRatings) {
    if (numRatings == 0) {
      AppDialog.messageDialog(context, message: AppLanguage.noEvalsMessage);
    } else {
      setState(() => _ratingIsExpanded = !_ratingIsExpanded);
      Future.delayed(AppConstants.reverseAction, () => setState(() => _ratingIsExpanded = false));
    }
  }

  void _getCurrentPosition() => LocationMethods
      .currentPosition(context).then((value) => setState(() {
          currentPosition = value;
      }));
}
