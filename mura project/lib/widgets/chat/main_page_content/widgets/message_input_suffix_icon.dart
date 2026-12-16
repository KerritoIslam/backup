import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/utils/chat_types.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/saved_message_list.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class MessagesufixInputIcon extends StatefulWidget {
  const MessagesufixInputIcon(
      {super.key,
      required this.isMuraChat,
      required this.controller,
      required this.record,
      required this.chatType,
      required this.chatId,
      required this.textFieldHeight,
      required this.timeNotifier,
      required this.onRecorging,
      required this.onReordingComplete,
      required this.onSeriesChange,
      required this.database,
      required this.userModel,
      required this.seriesCount,
      required this.audioToUpload,
      required this.focusNode});

  final bool isMuraChat;
  final TextEditingController controller;
  final AudioRecorder record;
  final String audioToUpload;
  final ChatType chatType;
  final String chatId;
  final int Function() seriesCount;
  final double Function() textFieldHeight;
  final Database database;
  final UserModel userModel;
  final ValueNotifier<Duration> timeNotifier;
  final Function(bool isRecording) onRecorging;
  final Function(String audioPath) onReordingComplete;
  final Function(int series) onSeriesChange;
  final FocusNode focusNode;

  @override
  State<MessagesufixInputIcon> createState() => _MessagesufixInputIconState();
}

class _MessagesufixInputIconState extends State<MessagesufixInputIcon> {
  bool isRecording = false;
  String? audioPath;
  late Timer _timer;
  int seriesCount = 0;
  double textFieldHeight = 38.0;

  @override
  void initState() {
    getApplicationCacheDirectory().then((value) {
      audioPath = path.join(value.path, 'recordedAudio.m4a');
    });
    widget.controller.addListener(() {
      seriesCount = widget.seriesCount();
      Future.delayed(
        Duration(milliseconds: 200),
        () => setState(() {
          textFieldHeight = widget.textFieldHeight();
        }),
      );
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: Dimensions.MESSAGE_INPUT_HEIGHT),
      height: (widget.isMuraChat)
          ? textFieldHeight
          : (textFieldHeight < 70)
              ? null
              : textFieldHeight,
      width: Dimensions.MEDIUM_ICON_SIZE,
      margin: EdgeInsets.only(right: Dimensions.NORMAL_MARGIN),
      padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
      child: Column(
        mainAxisAlignment: (widget.isMuraChat)
            ? MainAxisAlignment.end
            : (textFieldHeight > 50)
                ? MainAxisAlignment.spaceBetween
                : MainAxisAlignment.center,
        children: [
          if (!widget.isMuraChat)
            (widget.controller.text.isNotBlank)
                ? TappableIcon(
                    Icons.history_toggle_off,
                    size: Dimensions.MEDIUM_ICON_SIZE,
                    color: AppColors.black,
                    onTap: _saveMessage,
                  )
                : GestureDetector(
                    onTap: () async {
                      if (isRecording) {
                        await _stopRecording();
                        WidgetsBinding.instance.addPostFrameCallback((_) { 
                          FocusScope.of(context).requestFocus(widget.focusNode);
                        });
                      } else if (widget.audioToUpload.isNotBlank) {
                        setState(() {
                          widget.timeNotifier.value = Duration(seconds: 30);
                          widget.onReordingComplete("");
                        });
                      } else {
                        await _startRecording();
                      }
                    },
                    child: Icon(Icons.mic,
                        size: Dimensions.MEDIUM_ICON_SIZE,
                        color: isRecording
                            ? AppColors.blue
                            : (widget.audioToUpload.isNotBlank)
                                ? AppColors.red
                                : AppColors.black)),
          if (textFieldHeight > 45)
            TappableIcon(
              Icons.keyboard_return,
              size: Dimensions.MEDIUM_ICON_SIZE,
              color: AppColors.black,
              onTap: _onReturnTap,
            ),
        ],
      ),
    );
  }

  _startRecording() async {
    if (!await widget.record.hasPermission()) return;
    await widget.record.start(RecordConfig(), path: audioPath ?? "");
    isRecording = true;
    widget.onRecorging(isRecording);
    _startTimer();
    setState(() {});
  }

  _stopRecording() async {
    String audioToUpload = await widget.record.stop() ?? '';
    isRecording = false;
    widget.onRecorging(isRecording);
    widget.onReordingComplete(audioToUpload);
    _stopTimer();
    setState(() {});
  }

  _startTimer() {
    widget.timeNotifier.value = Duration(seconds: 30);
    int maxLength = 30;
    return _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      widget.timeNotifier.value = Duration(seconds: maxLength - timer.tick);
      if (timer.tick >= 30) _stopRecording();
    });
  }

  _stopTimer() => _timer.cancel();

  _saveMessage() {
    if (widget.controller.text.isNotBlank) {
      String content = widget.controller.text;
      FocusScope.of(context).unfocus();
      setState(() {
        widget.controller.text = "";
      });
      AppPreferences.removeChatUnsendMessageContent(widget.chatId);
      
      SavedScheduledMessages message = SavedScheduledMessages(
        author: widget.userModel.userId,
        chatMessage: ChatMessage(
              author: widget.userModel.userId,
              content: content,
              datetime: DateTime.now(),
              name: "${widget.userModel.firstName} ${widget.userModel.lastName}"),
        savedOrScheduledIn: widget.chatType);

      widget.database.uploadUsersNewSavedMessage(message.toMap());
      _showSavedMessageList();
      AppMethods.showToast(context, message: AppLanguage.chatMessageSaved);
    }
  }

  _showSavedMessageList() => SlidingPopUp.slidingPopUpBottom(context,
      child: Expanded(
          child: SavedMessageList(
              chatId: widget.chatId,
              chatType: widget.chatType,
              controller: widget.controller)),
      height: SlidingPopUpHeight.almostFull,
      title: AppLanguage.sendLater);

  _onReturnTap() {
    var content = widget.controller.text;
    if (seriesCount > 0) {
      String lastText = content.substring(content.length - 6);
      var start = String.fromCharCode(9312);
      var end = String.fromCharCode(9332);
      RegExp seriesEndRegex = RegExp('\n [$start-$end] \$');
      if (seriesEndRegex.hasMatch(lastText)) {
        widget.controller.value = TextEditingValue(
          text: content.substring(0, content.length - 3),
          selection: TextSelection.collapsed(offset: content.length - 3),
        );
        seriesCount = 0;
        widget.onSeriesChange(seriesCount);
        return;
      }
      seriesCount++;
      widget.onSeriesChange(seriesCount);
      String seriesStart = String.fromCharCode(9311 + seriesCount);
      widget.controller.value = TextEditingValue(
        text: '$content\n $seriesStart ',
        selection: TextSelection.collapsed(offset: content.length + 4),
      );
    } else {
      widget.controller.value = TextEditingValue(
        text: '$content\n',
        selection: TextSelection.collapsed(offset: content.length + 1),
      );
    }
  }
}
