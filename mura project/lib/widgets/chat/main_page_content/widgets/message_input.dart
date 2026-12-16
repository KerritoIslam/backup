import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/storage.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/extensions/duration.dart';
import 'package:mura/extensions/global_key.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/message_input_suffix_icon.dart';
import 'package:mura/widgets/chat/prop_model.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:record/record.dart';

class MessageInput extends StatefulWidget {
  const MessageInput(
      {super.key,
      required this.propModel,
      required this.currentUser,
      required this.controller,
      this.onSend,
      required this.closeFilter, 
      required this.isFilter, 
      required this.replyChatMessage,
      required this.focusNode, 
      required this.participantIds, 
      this.taggedMembers, 
      this.cleanTaggedMembers,
      this.filterTag,
      required this.selectedChatMessage,
      required this.isEditable,
      this.onChangeHeight,
    });
  final FocusNode focusNode;
  final ValueNotifier<ChatMessage?> replyChatMessage;
  final ValueNotifier<bool> isFilter;
  final List<String> participantIds;
  final Function() closeFilter;
  final ChatFilter? filterTag;
  final String currentUser;
  final TextEditingController controller;
  final Function(ChatMessage message)? onSend;
  final List<TaggedMember>? taggedMembers;
  final Function()? cleanTaggedMembers;
  final PropModel1 propModel;
  final ValueNotifier<ChatMessage?> selectedChatMessage;
  final ValueNotifier<bool> isEditable;
  final Function(Size size)? onChangeHeight;

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> with WidgetsBindingObserver {
  bool isAttachmentOpen = false;
  String imageToUpload = "";
  String pdfToUpload = "";
  String audioToUpload = '';
  late FocusNode focusNode;
  late Database database;
  late UserModel userModel;
  late final GlobalKey _inputKey;
  late AudioRecorder _record;
  bool _isRecording = false;
  late final ValueNotifier<Duration> _timeNotifier;
  int seriesCount = 0;
  String? punctuator;

  @override
  void initState() {
    super.initState();
    _record = AudioRecorder();
    focusNode = FocusNode();
    _inputKey = GlobalKey();
    _timeNotifier = ValueNotifier(Duration(seconds: 30));
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _record.dispose();
    _timeNotifier.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final bottomInset = View.of(context).viewInsets.bottom;
    final newValue = bottomInset > 0.0;
    if (newValue) {
      setState(() {
        isAttachmentOpen = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);

    return Container(
        constraints: BoxConstraints(minHeight: Dimensions.MESSAGE_INPUT_HEIGHT),
        color: Colors.blue,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            if (_isRecording || audioToUpload.isNotBlank && _timeNotifier.value.inSeconds != 30)
              _audioRecordingDisplayCard,
            Stack(
              alignment: (!_isRecording && audioToUpload.isBlank)
                  ? Alignment.centerRight
                  : Alignment.bottomRight,
              children: [
      Container(
        constraints: BoxConstraints(minHeight: Dimensions.MESSAGE_INPUT_HEIGHT),
        child: Row(
          children: [ 
            if (isAttachmentOpen) _attachmentWidget
            else Padding(
                padding: EdgeInsets.all(5.0),
                child: (imageToUpload.isBlank && pdfToUpload.isNotBlank)
                    ? TappableIcon(
                        Icons.picture_as_pdf,
                        size: 30,
                        color: AppColors.white,
                        onTap: () => setState(() {
                          if (!isAttachmentOpen) {
                            isAttachmentOpen = true;
                            Future.delayed(AppConstants.longReverseAction, () {
                              if (mounted) {
                                setState(() {
                                  isAttachmentOpen = false;
                                });
                              }
                            });
                          }
                        }),
                      )
                    : Avatar(
                  isInput: true,
                  height: 30,
                  width: 30,
                  sourceUrl: imageToUpload,
                  imageSource: MediaSourceType.file,
                  onTap: () => setState(() {
                    if (!isAttachmentOpen) {
                      isAttachmentOpen = true;
                      Future.delayed(AppConstants.longReverseAction, () {
                        if (mounted) {
                          setState(() {
                            isAttachmentOpen = false;
                          }); 
                        }
                      });
                    }
                  }),
                ),
              ),
            if (widget.propModel.seshProgram != null &&
                widget.propModel.seshProgram.isVirtual && !isAttachmentOpen &&
                MediaQuery.of(context).viewInsets.bottom == 0) 
              GestureDetector(
                onTap: () async {
                  final  url =  ('https://${AppLanguage.virtualMuraFit}/${widget.propModel.seshProgram.virtualShortenedLink}');
                  Navigation.goToWebView(context, url: url);
                },
                child: Container(
                  height: 30,
                  width: 30,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadiusExtension.thickBorderRadius
                  ),
                  child: Icon(
                    Icons.location_on,
                    color: AppColors.mainAccent,
                  ),
                ),
              ),
            if (widget.propModel.seshProgram != null &&
                !widget.propModel.seshProgram.isVirtual && !isAttachmentOpen &&
                MediaQuery.of(context).viewInsets.bottom == 0) 
              GestureDetector(
                onTap: ()  {
                   widget.propModel.pageController!.animateToPage(
                      widget.propModel.seshProgram is Sesh ? 1 : 2,
                      duration: AppConstants.animationDuration,
                      curve: Curves.easeInOut,
                    );
                },
                child: Container(
                  height: 30,
                  width: 30,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadiusExtension.thickBorderRadius
                  ),
                  child: Icon(
                    Icons.location_on,
                    color: AppColors.red,
                  ),
                ),
              ),
            if(!isAttachmentOpen && MediaQuery.of(context).viewInsets.bottom == 0)
              Space(spacing: Spacing.small),
            DatabaseWidget(
              databaseCall: database.getUserInfoStream(userId: userModel.userId),
              showLoading: false,
              pageGenerator: (rawData) {
                UserInfo userInfo = rawData.isEmpty ? UserInfo() : UserInfo.fromMap(rawData);
                return Expanded(
                  child: TextField(
                    key: _inputKey,
                    minLines: 1,
                    maxLines: 5,
                    textInputAction: TextInputAction.send,
                    focusNode: widget.focusNode,
                    controller: widget.controller,
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontSize: FontSize.large.fontSize,
                      color: FontColor.primary.color,
                    ),
                    maxLength: 500,
                    buildCounter: (context, {required currentLength, required isFocused, maxLength}) =>
                        null,
                    decoration: InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING)),
                      suffix: SizedBox(width: Dimensions.MEDIUM_ICON_SIZE),
                      filled: true,
                      fillColor: AppColors.textField,
                      contentPadding: EdgeInsets.only(
                        top: Dimensions.SLIM_NORMAL_MARGIN,
                        bottom: Dimensions.SLIM_NORMAL_MARGIN,
                        left: Dimensions.NORMAL_MARGIN,
                        right: Dimensions.SLIM_MARGIN,
                      ),
                    ),
                    onSubmitted: (_) {
                      if((imageToUpload.isNotBlank || 
                        audioToUpload.isNotBlank ||
                        pdfToUpload.isNotBlank) && 
                        widget.controller.text.isBlank
                      ) {
                        AppMethods.showToast(context, message: AppLanguage.mustAddTextToSend);
                      }
                      _createAndSendChatMessage(userInfo);
                    },
                    onChanged: (content) {
                      if (content.isEmpty) {
                        AppPreferences.removeChatUnsendMessageContent(widget.propModel.chatId);
                      } else {
                        AppPreferences.setChatUnsendMessageContent(widget.propModel.chatId, content);
                      }
                      _cheackForPatternUpdate();
                        WidgetsBinding.instance.addPostFrameCallback((_) { 
                        final contextSize = _inputKey.currentContext?.size;
                        if (contextSize != null) {
                          widget.onChangeHeight!(contextSize);
                        }
                      });
                    },
                  )
                );
              },
              downloadMethod: DownloadMethod.stream),
            Space(spacing: Spacing.small),
          ],
        )),
        MessagesufixInputIcon(
          focusNode: widget.focusNode,
          isMuraChat: widget.propModel.isMuraChat,
          controller: widget.controller, 
          audioToUpload: audioToUpload,
          record: _record, 
          database: database,
          userModel: userModel,
          chatType: widget.propModel.chatType, 
          chatId: widget.propModel.chatId, 
          seriesCount: () => seriesCount,
          textFieldHeight: _inputKey.getTextFieldHeight, 
          timeNotifier: _timeNotifier,
          onReordingComplete: (audioPath) => setState(() => audioToUpload = audioPath),
          onSeriesChange: (series) => setState(() => seriesCount = series),
          onRecorging: (isRecording) => setState(() => _isRecording = isRecording))
        ]
        )
        ]));
  }

  Widget get _attachmentWidget => Container(
      margin: EdgeInsets.symmetric(horizontal: 5.0),
      padding: EdgeInsets.symmetric(vertical: 5.0, horizontal: 2.5),
      decoration: BoxDecoration(
          color: AppColors.white, borderRadius: BorderRadiusExtension.thickBorderRadius),
      child: Row(
        children: [
          GestureDetector(
            onTap: () async {
              final imageFile = await AppMethods.importCameraImage();
              if (imageFile != null) {
                setState(() {
                  imageToUpload = imageFile.path;
                  isAttachmentOpen = false;
                });

                AppMethods.showToast(context, message: AppLanguage.imageAttached);
                WidgetsBinding.instance.addPostFrameCallback((_) { 
                  FocusScope.of(context).requestFocus(widget.focusNode);
                });

                if (pdfToUpload.isNotEmpty) {
                  setState(() {
                    pdfToUpload = '';
                  });
                }
              }
            },
            child: Icon(
              Icons.camera_alt_rounded,
              color: AppColors.mainAccent,
            ),
          ),
          Space(spacing: Spacing.normal),
          GestureDetector(
            onTap: () async {
              final pdfFile = await AppMethods.importPdfFile();
              if (pdfFile != null) {
                setState(() {
                  pdfToUpload = pdfFile.path;
                  isAttachmentOpen = false;
                });

                AppMethods.showToast(context, message: AppLanguage.pdfAttached);
                WidgetsBinding.instance.addPostFrameCallback((_) { 
                  FocusScope.of(context).requestFocus(widget.focusNode);
                });

                if (imageToUpload.isNotEmpty) {
                  setState(() {
                    imageToUpload = '';
                  });
                }
              }
            },
            child: Icon(
              Icons.picture_as_pdf,
              color: AppColors.mainAccent,
            ),
          ),
        ],
      ),
    );

  Widget get _audioRecordingDisplayCard => GlassContainer(
        opacity: 1,
        noGradient: true,
        alternateColor: AppColors.responseCard,
        margin: EdgeInsets.only(
            left: Dimensions.SLIM_MARGIN,
            right: Dimensions.SLIM_MARGIN,
            top: Dimensions.SLIM_MARGIN),
        padding: EdgeInsets.all(Dimensions.SLIM_NORMAL_MARGIN),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextDisplay(
                text: (_isRecording) ? AppLanguage.recordingVnote : AppLanguage.vnoteRecorded,
                fontColor: FontColor.white),
            ValueListenableBuilder<Duration>(
              valueListenable: _timeNotifier,
              builder: (context, value, child) => TextDisplay(
                  text: value.formatDuration,
                  fontWeight: FontWeight.w500,
                  fontSize: FontSize.large,
                  fontColor: FontColor.white),
            ),
          ],
        ),
      );

  _createAndSendChatMessage(UserInfo userInfo) async {
    if (widget.controller.text.isNotBlank) {
      final imagePath = imageToUpload;
      final audioPath = audioToUpload;
      final pdfPath = pdfToUpload;
      final content = widget.controller.text;
      setState(() {
        widget.controller.text = "";
        imageToUpload = "";
        audioToUpload = "";
        pdfToUpload = "";
      });
      AppPreferences.removeChatUnsendMessageContent(widget.propModel.chatId);
      // if it is a editable message content then update the message
      if (widget.isEditable.value && widget.selectedChatMessage.value != null) {
        ChatMessage selectedChatMessage = widget.selectedChatMessage.value!;
        if (content != selectedChatMessage.content) {
          selectedChatMessage.content = content;
          selectedChatMessage.isEdited = true;
          selectedChatMessage.updatedatetime = DateTime.now();
          if (widget.propModel.chatType.isSeshOrProgram) {
            await database.updateSeshProgramChatMessage(chatId: widget.propModel.chatId, message: selectedChatMessage.toMap(), messageId: selectedChatMessage.id ?? "");
          } else {
            await database.updateChatMessage(chatId: widget.propModel.chatId, message: selectedChatMessage.toMap(), messageId: selectedChatMessage.id ?? "");     
          }
        }
        widget.isEditable.value = false;
        widget.selectedChatMessage.value = null;
        return;
      }

      // else create a new message and send it to the database
      String? imageUrl = "";
      String? audioFileURL = "";
      String? pdfFileURL = "";
      final message = ChatMessage(
          id: "",
          taggedMembers: widget.taggedMembers ?? [],
          author: widget.currentUser,
          content: content,
          replyChatId: widget.replyChatMessage.value?.id,
          isSend: false,
          image: imagePath,
          pdfDocument: pdfPath,
          audio: audioPath,
          name: "${userModel.firstName} ${userModel.lastName}",
          datetime: TimeStamp.now());
      
      await _uploadChatMessage(message, userInfo);

      if (imagePath.isNotEmpty) {
        imageUrl = await Storage.uploadChatImage(
            userId: widget.currentUser, filename: imagePath, chatId: widget.propModel.chatId);
        if (imageUrl == null) {
          message.isSend = false;
          message.hasError = true;
          await _updateChatMessage(message, userInfo);
          return;
        }     
        message.image = imageUrl;
      }
      if (pdfPath.isNotBlank) {
        pdfFileURL = await Storage.uploadChatDocument(
            userId: widget.currentUser, filename: pdfPath, chatId: widget.propModel.chatId); 
        if (pdfFileURL == null) {
          message.isSend = false;
          message.hasError = true;
          await _updateChatMessage(message, userInfo);
          return;
        }
        message.pdfDocument = pdfFileURL;
      }
      if (audioPath.isNotBlank) {
        audioFileURL = await Storage.uploadChatAudio(
            userId: widget.currentUser, filename: audioPath, chatId: widget.propModel.chatId);
        message.audioDuration =
          (audioFileURL?.isNotEmpty ?? false) ? (30 - _timeNotifier.value.inSeconds) : null;
        if (audioFileURL == null) {
          message.isSend = false;
          message.hasError = true;
          await _updateChatMessage(message, userInfo);
          return;
        }
        message.audio = audioFileURL;
      }
    
      message.isSend = true;
      message.hasError = false;
      await _updateChatMessage(message, userInfo);
    }
  }
  
  _uploadChatMessage(ChatMessage message, UserInfo userInfo) async {
    if (message.content.isNotBlank) {
      await _uploadAndUpdateChats(message, userInfo);
      if(widget.isFilter.value) widget.closeFilter();
      widget.replyChatMessage.value = null;
      widget.cleanTaggedMembers!();
    }
  }

  Future<void> _uploadAndUpdateChats(ChatMessage message, UserInfo userInfo) async {
    String chatId = widget.propModel.chatId;
    if (!widget.propModel.chatType.isSeshOrProgram) {
      await database.uploadChatMessage(
          chatId: chatId,
          message: message.toMap(),
          onDone: (docId) {
            message.id = docId;
            _addVnoteDeleteMessage(message);
            widget.onSend?.call(message);
            database.updateChatLastMessage(
              chatId: chatId,
              message: message.toMap(),
              participantsIds: widget.participantIds,
              filters: widget.filterTag,
              currentUser: userInfo);
          });
    } else {
      await database.uploadSeshProgramChatMessage(
        chatId: chatId,
        message: message.toMap(),
        onDone: (docId) {
          message.id = docId;
          _addVnoteDeleteMessage(message);
          widget.onSend?.call(message);
        });
    }
        
  }
  Future<void> _addVnoteDeleteMessage(ChatMessage message) async {
    if (message.audio?.isEmpty ?? true) return;
    SavedScheduledMessages savedMessage = SavedScheduledMessages(
      author: ":?<~>?:",
      chatMessage: message,
      isVnote: true,
      savedOrScheduledIn: widget.propModel.chatType,
      chatId: widget.propModel.chatId,
      scheduledDate: DateTime.now().add(Duration(hours: 20)));
    AppMethods.showToast(context, message: AppLanguage.vnoteDeletedIn24Hrs);
    await database.uploadUsersNewSavedMessage(savedMessage.toMap());
  }
  Future<void> _updateChatMessage(ChatMessage message, UserInfo userInfo) async {
    String chatId = widget.propModel.chatId;
    if (!widget.propModel.chatType.isSeshOrProgram) {
      await database.updateChatMessage(chatId: chatId, message: message.toMap(), messageId: message.id ?? "");
      database.updateChatLastMessage(
        chatId: chatId,
        message: message.toMap(),
        participantsIds: widget.participantIds,
        filters: widget.filterTag,
        currentUser: userInfo);
    } else {
      await database.updateSeshProgramChatMessage(chatId: chatId, message: message.toMap(), messageId: message.id ?? "");
    }
  }
  _cheackForPatternUpdate() {
    final content = widget.controller.text;
    String lastText = (content.length > 6) ? content.substring(content.length - 6) : content;

    var start = String.fromCharCode(9312);
    var end = String.fromCharCode(9332);
    RegExp seriesRegex = RegExp(r'\n[./>#~-] [a-zA-Z0-9]');
    RegExp firstRegex = RegExp('\n [$start-$end] \$');

    if (seriesCount == 1 && firstRegex.hasMatch(lastText)) {
      widget.controller.value = TextEditingValue(
        text: '${content.substring(0, content.length - 3)}$punctuator ',
        selection: TextSelection.collapsed(offset: content.length - 1),
      );
      seriesCount = 0;
    }
    if (seriesCount == 0 && seriesRegex.hasMatch(lastText)) {
      RegExp punctuationRegex = RegExp(r'\n[./>#~-] ');
      punctuator = lastText[3];
      seriesCount++;
      String seriesStart = String.fromCharCode(9311 + seriesCount);
      var newtext = content.replaceAll(punctuationRegex, '\n $seriesStart ');
      widget.controller.value = TextEditingValue(
        text: newtext,
        selection: TextSelection.collapsed(offset: newtext.length),
      );
    }
  }
}
