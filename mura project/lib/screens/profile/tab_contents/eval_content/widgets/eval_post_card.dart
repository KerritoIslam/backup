import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/eval.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/dialogs/program_agenda_pu.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';

class EvalPostCard extends StatefulWidget {
  const EvalPostCard(
      {super.key,
      required this.eval,
      required this.profileBelongsToUser,
      this.evalPost,
      required this.currentUserInfo,
      required this.isStacked,
      required this.showComments});

  final Eval eval;
  final EvalPost? evalPost;
  final bool isStacked;
  final bool showComments;
  final UserInfo currentUserInfo;
  final bool profileBelongsToUser;

  @override
  State<EvalPostCard> createState() => _EvalPostCardState();
}

class _EvalPostCardState extends State<EvalPostCard> {
  late Database database;
  late UserModel userModel;
  int? maxLines = 2;
  bool _showAllEvalPost = false;
  late int tempStackListLength;
  EvalPost? evalPost;
  bool _isEditing = false;

  late final TextEditingController _controller;

  @override
  void initState() {
    _controller = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    evalPost = widget.evalPost ?? widget.eval.posts?.first;
    _controller.text = evalPost?.content ?? "";
    tempStackListLength =
        widget.eval.posts!.length > 3 ? 3 : widget.eval.posts!.length - 1;
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    tempStackListLength = widget.eval.posts!.length > 3 ? 3 : widget.eval.posts!.length - 1;
    return Stack(
      children: [
        ...stackList,
        Padding(
          padding: EdgeInsets.only(
              bottom: hasMultiplePost && !_showAllEvalPost && widget.isStacked
                  ? tempStackListLength * 8
                  : 0),
          child: Column(
            children: [
              if (widget.evalPost == null && widget.eval.rating != Rating.none && !widget.showComments) 
                Container(
                  decoration: (widget.isStacked && hasMultiplePost) ? BoxDecoration(
                    boxShadow: [
                      if (!_showAllEvalPost && tempStackListLength > 0)
                      BoxShadow(
                        color: Colors.black45,
                        offset: Offset(0, 10.0),
                        blurRadius: 10.0,
                      )
                    ]
                  ) : null,
                  margin: EdgeInsets.only(top: Dimensions.SLIM_MARGIN),
                  child: GlassContainer(
                      onTap: () => (widget.isStacked && hasMultiplePost) ? setState(() {
                              _showAllEvalPost = !_showAllEvalPost;
                            }) : null,
                      opacity: 1,
                      noGradient: true,
                      child: _evalPostCardMainContent),
                )
              else
              Container(
                  margin: EdgeInsets.all(Dimensions.SLIM_MARGIN).copyWith(bottom: 0),
                  decoration: BoxDecoration(
                    color: AppColors.offWhite,
                    borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
                  ),
                  child: _evalPostCardMainContent),
              if (hasMultiplePost && _showAllEvalPost && widget.isStacked) _extendedEvalPost,
            ],
          ),
        ),
      ],
    );
  }

  Widget get _evalPostCardMainContent => Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _topRowWidget,
            Padding(
                padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
                child: (_isEditing)
                    ? TextField(
                        controller: _controller,
                        autofocus: true,
                        decoration: InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero),
                        style: TextStyle(
                          color: FontColor.black.color,
                          fontSize: FontSize.large.fontSize,
                        ),
                        maxLines: null,
                        keyboardType: TextInputType.text,
                        readOnly: !_isEditing,
                        onTapOutside: (event) =>
                            setState(() => _isEditing = false),
                        onEditingComplete: () async {
                          setState(() => _isEditing = false);
                          if (_controller.text != evalPost?.content && _controller.text.isNotEmpty) {
                            evalPost?.content = _controller.text;
                            bool isUpdated = widget.eval.updateEvalPost(evalPost: evalPost!);
                            setState(() {});
                            if (isUpdated) {
                              await database.updateUserEvalsList(
                                  eval: widget.eval.toMap(),
                                  userId: widget.currentUserInfo.userId);
                            } 
                          }
                        },
                      )
                    : TextDisplay(
                        text: evalPost?.content ?? "",
                        maxLines: maxLines,
                        overflow: TextOverflow.clip,
                        fontSize: FontSize.large)),
            _bottomRowWidget
          ]);

  Widget get _bottomRowWidget => SizedBox(
        height: 30,
        child: Row(
            mainAxisAlignment: _canShowBottomContent
                ? MainAxisAlignment.spaceBetween
                : MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (_canShowBottomContent)
                TextDisplay(
                    text: evalPost?.datetime.chatFormatted ?? "",
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    fontWeight: FontWeight.w600,
                    fontSize: FontSize.small,
                    fontColor: FontColor.feint,
                    overflow: TextOverflow.ellipsis),
              if (_didExceedMaxLines && !_isEditing)
                TappableIcon(
                  maxLines == null
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 25,
                  color: AppColors.feintText,
                  onTap: () => setState(() {
                    maxLines = (maxLines == null) ? 2 : null;
                  }),
                ),
              if (_canShowBottomContent)
                TappableText(
                  text: '${AppLanguage.helpfulReview}${isHelpfulMarked ? "" : "?"} (${evalPost?.helpfulCount}) ',
                  textAlign: TextAlign.start,
                  fontWeight: FontWeight.bold,
                  fontColor: isHelpfulMarked ? FontColor.blueHyperlink : FontColor.feint,
                  overflow: TextOverflow.ellipsis,
                  onTap: () async {
                    if (!widget.profileBelongsToUser && (evalPost?.id?.isNotEmpty ?? false)) {
                      bool doesAddHelpful = widget.eval.addRemoveHelpful(userModel.userId, evalPost!.id!);
                      setState(() {});
                      if (doesAddHelpful) {
                        await database.updateUserEvalsList(
                          eval: widget.eval.toMap(),
                          userId: widget.currentUserInfo.userId);
                      }
                    }
                  },
                ),
            ]),
      );

  Widget get _topRowWidget => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StreamBuilder<dynamic>(
          stream: database.getUserInfoStream(userId: widget.eval.author),
          builder: (context, snapshot) {
            return Avatar(
              onTap: () {},
              sourceUrl: snapshot.data?.data()?[AppConstants.avatar] ?? "",
              height: Dimensions.MEDIUM_SMALL_ICON_SIZE,
              width: Dimensions.MEDIUM_SMALL_ICON_SIZE,
            );
          },
        ),
        StreamBuilder<dynamic>(
          stream: database.downloadProgramStream(evalPost?.programId ?? ""),
          builder: (context, snapshot) {
            if (snapshot.data?.data() == null) return _programTitleWidget(null, context);
            Program? program = (snapshot.hasData)
                ? Program.fromSnapshot(snapshot.data as DocumentSnapshot)
                : null;
            return _programTitleWidget(program, context);
          },
        ),
        Space(),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Edit Icon For 15 min after eval post
              if (!(evalPost?.datetime.add(AppConstants.evalEditWindow).hasPassed ?? true))
                TappableIcon(Icons.edit,
                    size: Dimensions.SMALL_ICON_SIZE,
                    onTap: () => setState(() {
                          _isEditing = !_isEditing;
                        }))
              else
                SizedBox.shrink(),
              // rating icon
              if (widget.evalPost == null && widget.eval.ratingImage != null)
                Image.asset(widget.eval.ratingImage!,
                    height: Dimensions.MEDIUM_SMALL_ICON_SIZE,
                    width: Dimensions.MEDIUM_SMALL_ICON_SIZE),
            ],
          ),
        ),
      ],
    );

  Widget _programTitleWidget(Program? program, BuildContext context) => Padding(
      padding: EdgeInsets.only(left: Dimensions.SLIM_MARGIN),
      child: InkWell(
        onTap: () => (program != null)
            ? programAgendaSlidingPopUp(context, program: program)
            : AppMethods.showToast(context,
                message: AppLanguage.programNoLongerAvailable),
        child: TextDisplay(
            text: evalPost?.programTitle ?? "",
            maxLines: 1,
            fontWeight: FontWeight.bold,
            fontSize: FontSize.large,
            fontColor:
                (program != null) ? FontColor.appAccent : FontColor.black,
            overflow: TextOverflow.ellipsis),
      ));

  Widget get _extendedEvalPost {
    final stackedEvals = widget.eval.posts!
            .sublist(1)
            ..sort((a, b) {
                if (a.helpful?.length == b.helpful?.length) return b.datetime.compareTo(a.datetime);
                return (b.helpful?.length ?? 0).compareTo((a.helpful?.length ?? 0));
              });
    return Column(
        children: stackedEvals
            .map((post) => EvalPostCard(
                eval: widget.eval,
                evalPost: post,
                isStacked: widget.isStacked,
                showComments: true,
                currentUserInfo: widget.currentUserInfo,
                profileBelongsToUser: widget.profileBelongsToUser))
            .toList(),
      );
  }

  List get stackList => hasMultiplePost && !_showAllEvalPost && widget.isStacked
      ? List.generate(
          tempStackListLength,
          (index) => Positioned(
              bottom: (8 * index).toDouble(),
              right: Dimensions.THIN_MARGIN,
              left: Dimensions.THIN_MARGIN,
              top: Dimensions.SLIM_NORMAL_MARGIN,
              child: GlassContainer(
                noGradient: true,
                width: MediaQuery.sizeOf(context).width,
                border: Border(bottom: BorderSide(color: Colors.black38)),
              )),
        )
      : [];

  bool get _didExceedMaxLines {
    EvalPost? evalPost = widget.evalPost ?? widget.eval.posts?.first;
    final painter = TextPainter(
      text: TextSpan(
          text: evalPost?.content ?? "",
          style: TextStyle(
              fontWeight: FontWeight.normal,
              fontSize: FontSize.large.fontSize)),
      maxLines: 2,
      textDirection: TextDirection.ltr,
    )..layout(
        maxWidth: MediaQuery.sizeOf(context).width - Dimensions.XXLARGE_MARGIN);
    return painter.didExceedMaxLines;
  }

  bool get hasMultiplePost =>
      (widget.eval.posts?.isNotEmpty ?? false) &&
      widget.eval.posts!.length > 1 &&
      widget.evalPost == null;

  bool get _canShowBottomContent =>
      (_didExceedMaxLines && maxLines == null) || !_didExceedMaxLines;

  bool get isHelpfulMarked =>
      (evalPost?.helpful?.contains(userModel.userId) ?? false) &&
      !widget.profileBelongsToUser;
}
