import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/checklist.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_response_card/village_response_card.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/response_input.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/dialogs/report_dialog.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';

class VillageCardResponseListWrapper extends StatefulWidget {
  const VillageCardResponseListWrapper({
    super.key,
    required this.type,
    required this.parentPostAuthor,
    required this.parentPostId,
    required this.onUploadResponse,
    required this.onDelete,
    required this.userInfo,
    this.responseEnabled = true,
    this.isSinglePost = false,
    this.isEditPost,
    this.editPost,
    this.editPostReply,
    this.isEditPostReply,
    this.focusNode,
  });

  final VillageReplyType type;
  final String parentPostAuthor;
  final String parentPostId;
  final VoidCallback onUploadResponse;
  final VoidCallback onDelete;
  final bool isSinglePost;
  final UserInfo userInfo;
  final bool responseEnabled;
  final ValueNotifier<VillagePost?>? editPost;
  final ValueNotifier<bool>? isEditPost;
  final ValueNotifier<VillageReply?>? editPostReply;
  final ValueNotifier<bool>? isEditPostReply;
  final FocusNode? focusNode;

  @override
  State<VillageCardResponseListWrapper> createState() => _VillageCardResponseListWrapperState();
}

class _VillageCardResponseListWrapperState extends State<VillageCardResponseListWrapper> {
  bool _isShowingResponse = false;
  final TextEditingController editPostController = TextEditingController();
  final ValueNotifier<bool> refetchResponses = ValueNotifier(false);
  final ValueNotifier<VillageReply?>? postReply = ValueNotifier<VillageReply?>(null);
  final ValueNotifier<bool>? editPostReply = ValueNotifier(false);

  @override
  Widget build(BuildContext context) {
    final userModel = UserModel.of(context);
    final database = Database(userId: userModel.userId);
    bool isStudy = widget.type == VillageReplyType.study;
    return Column(
      children: [
        if (widget.responseEnabled)
          ValueListenableBuilder(
            valueListenable:  editPostReply ?? ValueNotifier(false),
            builder: (_, __, ___) {
              return ResponseInput(
                isStudy: widget.type == VillageReplyType.study,
                isVideo: widget.type == VillageReplyType.video,
                controller: editPostController,
                editPostReply: widget.editPostReply ?? postReply,
                isEditPostReply: widget.isEditPostReply ?? editPostReply,
                isEditPost: widget.isEditPost,
                editPost: widget.editPost,
                respondToName: isStudy ? null : widget.userInfo.fullName,
                parentPostAuthor: widget.parentPostAuthor,
                parentPostId: widget.parentPostId,
                isSinglePost: widget.isSinglePost,
                onSubmit: (String text) {
                  _uploadResponse(userId: userModel.userId, text: text);
                },
                checklist: widget.userInfo.checklist!,
                focusNode: widget.focusNode,);
                
            }
          ),
        ValueListenableBuilder(
          valueListenable: refetchResponses,
          builder: (_, __, ___) {
            return DatabaseWidget(
              databaseCall: database.getResponseCount(
                  objectUserId: widget.parentPostAuthor,
                  objectId: widget.parentPostId,
                  type: widget.type),
              isDownloadingMap: true,
              showLoading: false,
              pageGenerator: (rawData) {
                bool postHasResponses = (rawData[AppConstants.content] ?? 0) != 0;
                if (!postHasResponses) return SizedBox.shrink();
                if (!_isShowingResponse && widget.type != VillageReplyType.study && !widget.isSinglePost) {
                  return Center(
                    child: TappableText(
                      text: AppLanguage.viewResponses,
                      fontWeight: FontWeight.bold,
                      onTap: () => setState(() => _isShowingResponse = !_isShowingResponse)));
                }
                return VillageCardResponseList(
                  parentPostId: widget.parentPostId,
                  parentPostAuthor: widget.parentPostAuthor,
                  onDelete: widget.onDelete,
                  isStudy: widget.type == VillageReplyType.study,
                  isVideo: widget.type == VillageReplyType.video,
                  isPost: widget.type == VillageReplyType.post,
                  onTapShowResponses: () => setState(() => _isShowingResponse = !_isShowingResponse),
                  isSinglePost: widget.isSinglePost,
                  checklist: widget.userInfo.checklist!,
                  isEditPostReply: editPostReply,
                  editPostReply: postReply,
                  focusNode: widget.focusNode,);
              },
              downloadMethod: DownloadMethod.future);
          }
        ),
      ],
    );
  }

  _uploadResponse({required String userId, required String text}) {
    if (text.trim().isNotEmpty) {
      final response = VillageReply(
        author: userId,
        content: text,
        datetime: TimeStamp.now(),
      );
      Database database = Database(userId: userId);
      database.uploadResponse(
        objectUserId: widget.parentPostAuthor,
        objectId: widget.parentPostId,
        responseMap: response.toMap(),
        type: widget.type,
        onDone: (String? newId) {});
    }
    setState((){
      refetchResponses.value = true;
    });
  }
}

class VillageCardResponseList extends StatefulWidget {
  const VillageCardResponseList(
      {super.key,
      this.showAllPopup = false,
      required this.parentPostId,
      this.parentReply,
      this.isResponseToResponse = false,
      this.isVideo = false,
      this.isStudy = false,
      this.isPost = false,
      required this.parentPostAuthor,
      this.parentPostAuthorUserInfo,
      this.onUploadResponseToResponse,
      this.onDelete,
      this.onUpdate,
      this.onTapShowResponses,
      this.commentsOnly = false,
      required this.checklist,
      this.questionsOnly = false,
      this.isSinglePost = false,
      this.isTapReply = false,
      this.isEditPostReply,
      this.editPostReply,
      this.focusNode,
      this.isEditResponseToResponse,
      this.editResponseToResponse,}); 
  final Checklist checklist;
  final bool showAllPopup;
  final String parentPostId;
  final VillageReply? parentReply;
  final bool isResponseToResponse;
  final bool isVideo;
  final bool isStudy;
  final bool isPost;
  final String parentPostAuthor;
  final UserInfo? parentPostAuthorUserInfo;
  final VoidCallback? onUploadResponseToResponse;
  final VoidCallback? onTapShowResponses;
  final VoidCallback? onDelete;
  final VoidCallback? onUpdate;
  final bool commentsOnly;
  final bool questionsOnly;
  final bool isSinglePost;
  final bool isTapReply;
  final ValueNotifier<VillageReply?>? editPostReply;
  final ValueNotifier<bool>? isEditPostReply;
  final ValueNotifier<bool>? isEditResponseToResponse;
  final ValueNotifier<VillageReply?>? editResponseToResponse;
  final FocusNode? focusNode;

  @override
  State<VillageCardResponseList> createState() => _VillageCardResponseListState();
}

class _VillageCardResponseListState extends State<VillageCardResponseList> {
  late UserModel userModel;
  late Database database;

  final int _maxReplyLength = 4;

  late PaginationService _responseProvider;
  late final PaginationService _studyResponseProvider;
  late final PaginationService _studyCommentsProvider;
  late final PaginationService _studyQuestionsProvider;
  late PageController _pageController;
  bool triggerAnimation = false;
  VillageReply? _currentReply;
  final FocusNode _focusNode = FocusNode();
  final TextEditingController editPostController = TextEditingController();
  final ValueNotifier<bool>? isEditResponseToResponse = ValueNotifier(false);
  final ValueNotifier<VillageReply?>? editResponseToResponse = ValueNotifier<VillageReply?>(null);
  
  final ValueNotifier<bool>? isEditResponseOnSpu = ValueNotifier(false);
  final ValueNotifier<VillageReply?>? editResponseOnSpu = ValueNotifier<VillageReply?>(null);

  @override
  void initState() {
    database = Database(userId: widget.parentPostAuthor);
    if (widget.showAllPopup || widget.isResponseToResponse || widget.isSinglePost) {
      _responseProvider = PaginationService(
          query: widget.isResponseToResponse && widget.parentReply?.id != null
              ? database.getResponsesToResponsesQuery(
                  objectUserId: widget.parentPostAuthor,
                  objectId: widget.parentPostId,
                  responseId: widget.parentReply!.id!,
                  type: _getResponseType,
                  queryFilter: (collection) => collection
                      .orderBy(AppConstants.utcDateTime, descending: true))
              : database.getResponsesQuery(
                  objectUserId: widget.parentPostAuthor,
                  objectId: widget.parentPostId,
                  type: _getResponseType,
                  queryFilter: (collection) {
                    final query = widget.commentsOnly || widget.questionsOnly
                        ? collection.where(AppConstants.isQuestion,
                            isEqualTo: widget.questionsOnly ? true : false)
                        : collection;
                    return query.orderBy(AppConstants.utcDateTime,
                        descending: true);
                  }),
          itemsPerPage: widget.isSinglePost ? 10 : 30);
    }
    if (widget.isStudy) {
      _studyResponseProvider = PaginationService(
          query: database.getResponsesQuery(
              objectUserId: widget.parentPostAuthor,
              objectId: widget.parentPostId,
              type: _getResponseType,
              queryFilter: (collection) => collection.orderBy(AppConstants.utcDateTime, descending: true)),
          itemsPerPage: 10);
      _studyQuestionsProvider = PaginationService(
          query: database.getResponsesQuery(
              objectUserId: widget.parentPostAuthor,
              objectId: widget.parentPostId,
              type: _getResponseType,
              queryFilter: (collection) => collection
                  .where(AppConstants.isQuestion, isEqualTo: true)
                  .orderBy(AppConstants.utcDateTime, descending: true)),
          itemsPerPage: 10);
      _studyCommentsProvider = PaginationService(
          query: database.getResponsesQuery(
              objectUserId: widget.parentPostAuthor,
              objectId: widget.parentPostId,
              type: _getResponseType,
              queryFilter: (collection) => collection
                  .where(AppConstants.isQuestion, isEqualTo: false)
                  .orderBy(AppConstants.utcDateTime, descending: true)),
          itemsPerPage: 10);
    }
    super.initState();
    _pageController = PageController(initialPage: 0);
    
    // values used in here come from sliding_pop_ups.dart file
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        sheetController.animateTo(
          0.95, 
          duration: Duration(milliseconds: 300), 
          curve: Curves.easeInOut
        );
      }
    });

    if (widget.focusNode != null) {
      widget.focusNode!.addListener(() { 
        if (widget.focusNode!.hasFocus) {
          sheetController.animateTo(
            0.95, 
            duration: Duration(milliseconds: 300), 
            curve: Curves.easeInOut
          );
        }
      });
    }
  }

  void animateToReply(VillageReply reply) {
    Future.microtask(() {
      if (!mounted) return; 
      setState(() {
        _currentReply = reply;
        _responseProvider = PaginationService(
          query: database.getResponsesToResponsesQuery(
            objectUserId: widget.parentPostAuthor,
            objectId: widget.parentPostId,
            responseId: reply.id!,
            type: _getResponseType,
            queryFilter: (collection) => collection
              .orderBy(AppConstants.utcDateTime, descending: true)),
          itemsPerPage: 30,
        );
      });    
      _pageController.animateToPage(
        1,
        duration: Duration(milliseconds: 500),
        curve: Curves.easeInOut
      );
    });
  }

  void animateBack() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _currentReply = null;
        _responseProvider = PaginationService(
          query: database.getResponsesQuery(
            objectUserId: widget.parentPostAuthor,
            objectId: widget.parentPostId,
            type: _getResponseType,
            queryFilter: (collection) {
              final query = widget.commentsOnly || widget.questionsOnly
                  ? collection.where(AppConstants.isQuestion,
                      isEqualTo: widget.questionsOnly ? true : false)
                  : collection;
              return query.orderBy(AppConstants.utcDateTime,
                  descending: true);
            }),
          itemsPerPage: heightNotifier.value > 0.0 ? 12 : 10
        );
      }); 

      _pageController.animateToPage(
        0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut
      );
    });
  }

  @override
  void dispose() {
    if (widget.showAllPopup || widget.isResponseToResponse || widget.isSinglePost || widget.isTapReply) _responseProvider.dispose();
    if (widget.isStudy) {
      _studyCommentsProvider.dispose();
      _studyQuestionsProvider.dispose();
      _studyResponseProvider.dispose();
    }
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);

    if (widget.showAllPopup || widget.isResponseToResponse) {
      return ValueListenableBuilder(
        valueListenable: widget.isEditPostReply ?? isEditResponseOnSpu ?? isEditResponseToResponse ?? ValueNotifier(false),
        builder: (context, isEdit, _) {
          return PageView(
            physics: NeverScrollableScrollPhysics(),
            controller: _pageController,
            children: [
              Column(
                children: [
                  SizedBox(
                    height: Dimensions.TABBAR_HEIGHT,
                    child: TextDisplay(
                      fontFamily: FontFamily.primary,
                      text: _getHeadTiteString,
                      fontWeight: FontWeight.bold,
                      fontColor: FontColor.darkest,
                      fontSize: FontSize.mainTabTitleCramped)),
                  if(widget.isResponseToResponse)
                    _villageResponseCard(widget.parentReply!, true, widget.isStudy || widget.isVideo),
                  Expanded(
                    child: InfiniteScrollListView<Map<String, dynamic>>(
                      paginationService: _responseProvider,
                      assignId: true,
                      itemBuilder: (data, index, _) => _villageResponseCard(VillageReply.fromMap(data), false, false))),
                  if (widget.isResponseToResponse || isEdit as bool)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom
                      ),
                      child: ResponseInput(
                      respondToName: widget.parentPostAuthorUserInfo?.fullName ?? "",
                      responseToResponse: widget.isResponseToResponse,
                      forFullScreen: true,
                      fillColor: Colors.transparent,
                      onSubmit: _onResponseToResponseSubmit,
                      isStudy: widget.isStudy,
                      isVideo: widget.isVideo,
                      reply: widget.parentReply,
                      checklist: widget.checklist,
                      editPostReply: widget.editPostReply,
                      isEditPostReply: widget.isEditPostReply,
                      controller: editPostController,
                      focusNode: widget.focusNode ?? _focusNode,
                      editResponseToResponse: editResponseToResponse,
                      isEditResponseToResponse: isEditResponseToResponse,
                      editResponseOnSpu: widget.editPostReply,
                      isEditResponseOnSpu: widget.isEditPostReply,
                      parentPostAuthor: widget.parentPostAuthor,
                      parentPostId: widget.parentPostId,
                      parentReply: widget.parentReply,
                      isSinglePost: widget.isSinglePost,
                      ),
                    )
                ],
              ),
              _currentReply != null ? Column(
                children: [
                  SizedBox(
                    height: Dimensions.TABBAR_HEIGHT,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                          onPressed: animateBack,
                          icon: Icon(Icons.arrow_back_ios_new)
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 130),
                          child: TextDisplay(
                          fontFamily: FontFamily.primary,
                          text: _getHeadTiteString,
                          fontWeight: FontWeight.bold,
                        fontColor: FontColor.darkest,
                        fontSize: FontSize.mainTabTitleCramped),
                      )
                    ],)),
                  if(_currentReply != null)
                    _villageResponseCard(_currentReply!, true, widget.isStudy || widget.isVideo),
                  Expanded(
                    child: InfiniteScrollListView<Map<String, dynamic>>(
                      paginationService: _responseProvider,
                      assignId: true,
                      itemBuilder: (data, index, _) => _villageResponseCard(VillageReply.fromMap(data), false, false))),
                  if (_currentReply != null)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom
                      ),
                      child: ResponseInput(
                        respondToName: widget.parentPostAuthorUserInfo?.fullName ?? "",
                        responseToResponse: true,
                        forFullScreen: true,
                        fillColor: Colors.transparent,
                        onSubmit: _onResponseToResponseSubmit,
                        isStudy: widget.isStudy,
                        isVideo: widget.isVideo,
                        reply: _currentReply,
                        checklist: widget.checklist,
                        editResponseToResponse: editResponseToResponse,
                        isEditResponseToResponse: isEditResponseToResponse,
                        controller: editPostController,
                        focusNode: widget.focusNode ?? _focusNode,
                        parentPostAuthor: widget.parentPostAuthor,
                        parentPostId: widget.parentPostId,
                        parentReply: _currentReply,),
                    )
                ],
              ) : SizedBox.shrink(),
            ],
          );
        }
      ); 
    }
    if (widget.isPost) {
      return SizedBox(
        height: widget.isSinglePost ? MediaQuery.sizeOf(context).height * .75 : null,
        child: _responseListMainContent());
    }
    return DatabaseWidget(
      databaseCall: database.getResponseCount(
        objectUserId: widget.parentPostAuthor,
        objectId: widget.parentPostId,
        type: _getResponseType,
        queryFilter: (collection) => collection.where(AppConstants.isQuestion, isEqualTo: true)),
      showLoading: false,
      isDownloadingMap: true,
      pageGenerator: (questionData) {
        bool hasQuestions = (questionData[AppConstants.content] ?? 0) != 0;
        return DefaultTabController(
          length: hasQuestions ? 3 : 2,
          child: Column(
            children: [
              SizedBox(
                height: Dimensions.TABBAR_HEIGHT,
                child: Center(
                  child: TabBar(
                    indicator: BoxDecoration(),
                    labelColor: FontColor.appAccent.color,
                    unselectedLabelColor: AppColors.feintDark,
                    labelStyle: TextStyle(
                      fontSize: FontSize.large.fontSize,
                      fontWeight: FontWeight.bold),
                    tabs: [
                      Tab(text: AppLanguage.all),
                      Tab(text: AppLanguage.comments),
                      if (hasQuestions) Tab(text: AppLanguage.questions),
                    ],
                  ))),
              SizedBox(
                height: widget.isVideo ? Dimensions.VIDEO_RESPONSE_SECTION_HEIGHT : (MediaQuery.sizeOf(context).height * 0.5),
                child: TabBarView(
                  children: [
                    _responseListMainContent(tabIndex: 0),
                    _responseListMainContent(isQuestion: false, tabIndex: 1),
                    if (hasQuestions) _responseListMainContent(isQuestion: true, tabIndex: 2)
                ]),
              ),
          ]),
        );
      },
      downloadMethod: DownloadMethod.future);
  }

  Widget _singelPostStudyResponseScrollView(int tabIndex) =>
    ShowMoreExtendedListView<Map<String, dynamic>>(
      paginationService: widget.isSinglePost
        ? _responseProvider
        : tabIndex == 0
          ? _studyResponseProvider
          : tabIndex == 1
              ? _studyCommentsProvider
              : _studyQuestionsProvider,
      showMoreText: _getShowMoreText(0, tabIndex),
      assignId: true,
      itemBuilder: (data, index) => _villageResponseCard(VillageReply.fromMap(data), false, false));

  Widget _responseListMainContent({bool? isQuestion, int? tabIndex}) => widget.isStudy || widget.isSinglePost
      ? _singelPostStudyResponseScrollView(tabIndex ?? 0)
      : DatabaseWidget(
          databaseCall: database.downloadResponses(
            objectUserId: widget.parentPostAuthor,
            objectId: widget.parentPostId,
            type: _getResponseType,
            queryFilter: (collection) {
              final query = isQuestion == null
                  ? collection
                  : collection.where(AppConstants.isQuestion,
                      isEqualTo: isQuestion);
              return query
                  .orderBy(AppConstants.numReplies, descending: true)
                  .limit(_maxReplyLength);
            }),
          isDownloadingCollection: true,
          pageGenerator: (responseListData) => DatabaseWidget(
            databaseCall: database.getResponseCount(
              objectUserId: widget.parentPostAuthor,
              objectId: widget.parentPostId,
              type: _getResponseType,
              queryFilter: (collection) => isQuestion == null
                  ? collection
                  : collection.where(AppConstants.isQuestion,
                      isEqualTo: isQuestion)),
            isDownloadingMap: true,
            showLoading: false,
            pageGenerator: (responseData) {
              List<VillageReply> responseList = (responseListData[AppConstants.content] ?? [])
                      .map<VillageReply>((reply) => VillageReply.fromMap(reply))
                      .toList();
              int responseCount = responseData[AppConstants.content] ?? 0;
              String viewRepliesText = _getShowMoreText(responseCount, tabIndex);
              if (responseList.isEmpty) return SizedBox.shrink();
              return Column(
                children: [
                  if (widget.isVideo)
                    Expanded(
                      child: ListView(
                        children: responseList
                          .map((reply) => _villageResponseCard(reply, false, false))
                          .toList(),
                      ))
                  else ...responseList.map((reply) => _villageResponseCard(reply, false, false)),
                  if (responseList.isNotEmpty && viewRepliesText.isNotEmpty)
                    Center(
                      child: TappableText(
                        text: viewRepliesText,
                        fontWeight: FontWeight.bold,
                        onTap: () {
                         !viewRepliesText.contains("Close")
                            ? _viewRepliesOnTap(isQuestion, true)
                            : widget.onTapShowResponses?.call(); 
                        }
                      ),
                    ),
                ],
              );
            },
            downloadMethod: DownloadMethod.future),
          downloadMethod: DownloadMethod.stream);

  VillageResponseCard _villageResponseCard(VillageReply reply, bool topReply, bool isTopStudy) {
    return VillageResponseCard(
          reply: reply,
          parentPostId: widget.parentPostId,
          parentReply: widget.isTapReply ? _currentReply : widget.parentReply,
          isResponseToResponse: _currentReply != null ? true : widget.isResponseToResponse,
          isVideo: widget.isVideo,
          isStudy: widget.isStudy,
          parentPostAuthor: widget.parentPostAuthor,
          onDelete: (_) => setState(() => widget.onDelete?.call()),
          onReport: () => _onReport(reply),
          onUpdate: widget.onUpdate,
          isTopReply: topReply,
          isTapReply: widget.isTapReply,
          isTopStudy: isTopStudy,
          onAnimateToReply: animateToReply,
          isEditPostReply: widget.isEditPostReply,
          editPostReply: widget.editPostReply,
          focusNode: widget.focusNode ?? FocusNode(),
          editResponseToResponse: editResponseToResponse,
          isEditResponseToResponse: isEditResponseToResponse,
        );
  }

  String get _getHeadTiteString {
    if (widget.isResponseToResponse) {
      return AppLanguage.replies;
    } else if (_currentReply != null) {
      return AppLanguage.replies;
    } else if (widget.commentsOnly) {
      return AppLanguage.comments;
    } else if (widget.questionsOnly) {
      return AppLanguage.questions;
    } else {
      return AppLanguage.responses;
    }
  }

  void _viewRepliesOnTap(bool? isQuestion, tapReply) => SlidingPopUp.slidingPopUpBottom(
    context,
    height: SlidingPopUpHeight.half,
    child: Expanded(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: AppColors.transparent,
        body: VillageCardResponseList(
          showAllPopup: true,
          parentPostId: widget.parentPostId,
          parentReply: widget.parentReply,
          isResponseToResponse: widget.isResponseToResponse,
          isVideo: widget.isVideo,
          isStudy: widget.isStudy,
          parentPostAuthor: widget.parentPostAuthor,
          commentsOnly: !(isQuestion ?? true),
          questionsOnly: isQuestion ?? false,
          checklist: widget.checklist,
          isTapReply: tapReply,
          isEditPostReply: isEditResponseOnSpu,
          editPostReply: editResponseOnSpu,
          focusNode: _focusNode,
          isEditResponseToResponse: isEditResponseToResponse,
          editResponseToResponse: editResponseToResponse,
        ))));

  void _onResponseToResponseSubmit(String text) {
    if (text.trim().isNotEmpty) {
      VillageReply response = VillageReply(
        author: userModel.userId,
        content: text,
        datetime: TimeStamp.now(),
        updatedatetime: TimeStamp.now(),
      );

      if (_currentReply != null) {
        database.uploadResponseToResponse(
            objectUserId: widget.parentPostAuthor,
            objectId: widget.parentPostId,
            responseId: _currentReply!.id!,
            responseToResponseMap: response.toMap(),
            type: _getResponseType,
            onDone: (String responseId) {});
        // widget.onUploadResponseToResponse!();
      } else if (widget.isResponseToResponse && widget.onUploadResponseToResponse != null) {
        database.uploadResponseToResponse(
            objectUserId: widget.parentPostAuthor,
            objectId: widget.parentPostId,
            responseId: widget.parentReply!.id!,
            responseToResponseMap: response.toMap(),
            type: _getResponseType,
            onDone: (String responseId) {});
        widget.onUploadResponseToResponse!();
      } 
    }
  }

  void _onReport(VillageReply reply) {
    if (reply.reports!.contains(userModel.userId)) {
      AppMethods.showToast(context, message: AppLanguage.toastMessageOnAlreadyReported);
    } else {
      launchReportDialog(
        context,
        itemId: reply.id!,
        reportSourceType: ReportSourceType.villagePostResponse,
        onDone: () {
          reply.reports!.add(userModel.userId);
          if (widget.isResponseToResponse) {
            database.updateResponseToResponse(
                objectUserId: widget.parentPostAuthor,
                objectId: widget.parentPostId,
                responseId: widget.parentReply!.id!,
                update: reply.toMap(),
                type: _getResponseType);
          } else {
            database.updateResponse(
                objectUserId: widget.parentPostAuthor,
                objectId: widget.parentPostId,
                update: reply.toMap(),
                type: _getResponseType);
          }
          widget.onUpdate?.call();
        });
    }
  }

  VillageReplyType get _getResponseType {
    if (widget.isStudy) {
      return VillageReplyType.study;
    } else if (widget.isVideo) {
      return VillageReplyType.video;
    }
    return VillageReplyType.post;
  }

  String _getShowMoreText(int responseCount, int? tabIndex) {
    if (widget.isResponseToResponse) return "";
    if (widget.isSinglePost) return AppLanguage.viewMoreResponses;
    if (widget.isStudy) {
      switch (tabIndex) {
        case 0: //All tab
          return AppLanguage.viewMoreResponses;
        case 1: //Comments tab
          return AppLanguage.viewMoreComments;
        case 2: //Questions tab
          return AppLanguage.viewMoreQuestions;
        default:
          return AppLanguage.viewMoreResponses;
      }
    }
    if (widget.isVideo) {
      if (responseCount >= _maxReplyLength) {
        switch (tabIndex) {
          case 0: //All tab
            return AppLanguage.viewAllResponses(responseCount);
          case 1: //Comments tab
            return AppLanguage.viewAllComments(responseCount);
          case 2: //Questions tab
            return AppLanguage.viewAllQuestions(responseCount);
          default:
            return AppLanguage.viewAllResponses(responseCount);
        }
      } else {
        switch (tabIndex) {
          case 0: //All tab
            return AppLanguage.closeResponses;
          case 1: //Comments tab
            return AppLanguage.closeComments;
          case 2: //Questions tab
            return AppLanguage.closeQuestions;
          default:
            return AppLanguage.closeResponses;
        }
      }
    }
    if (widget.isPost) {
      if (responseCount >= _maxReplyLength) {
        return AppLanguage.viewAllResponses(responseCount);
      } else {
        return AppLanguage.closeResponses;
      }
    }
    return AppLanguage.viewResponses;
  }
}