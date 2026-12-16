import 'dart:convert';
import 'package:mura/widgets/youtube_video_player/youtube_video_player.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/video_study_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/dropdowns/folder_dropdown.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/dropdowns/program_dropdown.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/profile_video_dialog/validate_form.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/profile_video_dialog/widgets/description_input.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/profile_video_dialog/widgets/title_input.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/profile_video_dialog/widgets/video_url_input.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:http/http.dart' as http;

class ProfileVideoDialogContent extends StatefulWidget {
  const ProfileVideoDialogContent(
      {super.key,
      this.video,
      this.introVideo = false,
      required this.onDone,
      required this.userInfo});

  final Video? video;
  final Function(Video) onDone;
  final UserInfo? userInfo;
  final bool introVideo;

  @override
  State<ProfileVideoDialogContent> createState() => _ProfileVideoDialogContentState();
}

class _ProfileVideoDialogContentState extends State<ProfileVideoDialogContent> {
  late Future _future;
  bool _initialLoadComplete = false;
  // bool _selectedImage = false;
  Video videoState = Video(title: "", sourceUrl: "", aspectRatio: 16 / 9, datetime: null);
  bool isEdit = false;
  List<String> _originalSelectedProgramIds = [];
  List<String> _selectedProgramIds = [];
  final Map<String, String> _chatIdsOfPrograms = {};
  late Database database;
  late TextEditingController controller = TextEditingController();

  @override
  void initState() {
    if (widget.video != null) {
      videoState = widget.video!;
      isEdit = true;
    } else {
      videoState.id = "${DateTime.now().forID}${widget.userInfo!.userId}";
    }
    Database database = Database(userId: widget.userInfo?.userId ?? "");
    _future = database.downloadUserPrograms();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    return Expanded(
      child: Scaffold(
        backgroundColor: AppColors.transparent,
        body: Padding(
          padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
          child: Wrap(
            clipBehavior: Clip.none,
            alignment: WrapAlignment.center,
            children: [
              if (!widget.introVideo) ...[
                sp.Space(),
                Row(children: [
                  Expanded(
                      flex: 6,
                      child: ProfileVideoUploadTitleInput(
                          initialText: videoState.title,
                          onChanged: (String value) => setState(() => videoState.title = value))),
                  sp.Space(
                    spacing: sp.Spacing.small,
                  ),
                ]),
              ],
              sp.Space(),
              Row(children: [
                Expanded(
                  child: ProfileVideoUploadVideoLinkInput(
                      initialText: videoState.sourceUrl,
                      onChanged: (String value) =>
                          setState(() => videoState.sourceUrl = value.trim())),
                ),
                sp.Space(),
                Opacity(
                  opacity: videoState.sourceUrl.isEmpty ? AppConstants.disabledOpacity : 1,
                  child: BaseButton(
                    text: "Test",
                    height: 40,
                    width: 50,
                    onTap: () async {
                      if (videoState.sourceUrl.isNotEmpty) {
                        final response = await http.get(Uri.parse(
                            'https://www.youtube.com/oembed?url=${videoState.sourceUrl}&format=json'));

                        double aspectRatio = 16 / 9;

                        if (response.statusCode != 404) {
                          var metadata = jsonDecode(response.body) as Map<String, dynamic>;

                          List<dynamic> values = metadata.values.toList();

                          aspectRatio = values[5] / values[4];
                        }

                        // PodPlayerController _controller = PodPlayerController(
                        //     playVideoFrom: PlayVideoFrom.youtube(
                        //       'https://youtu.be/${videoState.sourceUrl.split("/").last}',
                        //     ),
                        //     podPlayerConfig: const PodPlayerConfig(
                        //         wakelockEnabled: false,
                        //         autoPlay: false,
                        //         isLooping: false,
                        //         videoQualityPriority: [1080, 720, 360]));

                        AppDialog.glassDialog(context,
                            content: RotatedBox(
                              quarterTurns: aspectRatio > 1 ? 1 : 0,
                              child: YTVideoPlayer(
                                isEdit: true,
                                sourceUrl: videoState.sourceUrl,
                                videoSource: MediaSourceType.web,
                                width: aspectRatio > 1
                                    ? MediaQuery.of(context).size.height
                                    : MediaQuery.of(context).size.width,
                                height: aspectRatio > 1
                                    ? MediaQuery.of(context).size.width
                                    : MediaQuery.of(context).size.width / aspectRatio,
                                onDoubleTap: () {
                                  Navigator.pop(context);
                                },
                                fullScreen: true,
                                video: widget.video,
                                currentUserInfo: widget.userInfo!,
                              ),
                            ),
                            fullScreen: true);
                      }
                    },
                  ),
                )
              ],),
              TextDisplay(
                text: AppLanguage.uploadVideoTip,
                textAlign: TextAlign.center,
              ),
              sp.Space(),
              if (!widget.introVideo) ...[
                ProfileVideoUploadDescriptionInput(
                  initialText: videoState.description,
                  onChanged: (String value) => setState(() => videoState.description = value),
                ),
                sp.Space(),
                Row(
                  children: [
                    Expanded(
                        child: ProfileVideoStudyFolderDropdown(
                      newStudyVideo: true,
                      userInfo: widget.userInfo,
                      videoStudy: videoState,
                      onChanged: ((dynamic updatedVideo) {
                        setState(() {
                          videoState = updatedVideo;
                        });
                      }),
                      profileVideoStudyType: ProfileVideoStudyType.video,
                    )),
                    Space(),
                    Expanded(
                        child: FutureBuilder(
                            future: _future,
                            builder: (context, snapshot) {
                              List<Program> programs = [];
                              if (snapshot.hasData) {
                                Map<String, Map<String, dynamic>> rawData =
                                    snapshot.data as Map<String, Map<String, dynamic>>;
                                rawData.forEach((key, value) {
                                  Program program = Program.fromMap(value);
                                  program.id = key;
                                  programs.add(program);
                                });
                                if (!_initialLoadComplete) {
                                  for (var program in programs) {
                                    _chatIdsOfPrograms[program.id!] = program.chatId ?? "";
                                  }
                                  _selectedProgramIds = programs
                                      .where(
                                          (program) => program.linkedVideos.contains(videoState.id))
                                      .map((program) => program.id!)
                                      .toList();
                                  _originalSelectedProgramIds = List.from(_selectedProgramIds);
                                  _initialLoadComplete = true;
                                }
                              }
                              return ProfileVideoProgramDropdown(
                                userInfo: widget.userInfo,
                                videoStudy: videoState,
                                programs: programs,
                                selectedProgramIds: _selectedProgramIds,
                                onChanged:
                                    ((VideoStudy updatedVideo, List<String> selectedProgramIds) {
                                  setState(() {
                                    videoState = updatedVideo as Video;
                                    _selectedProgramIds = selectedProgramIds;
                                  });
                                }),
                              );
                            },
                          ),
                    ),
                  ],
                ),
                sp.Space(),
              ],
              Padding(
                padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
                child: BaseButton(
                  width: double.infinity,
                  text: isEdit == true ? AppLanguage.update : AppLanguage.upload,
                  onTap: () async {
                    if (profileVideoValidate(videoState, _selectedProgramIds) != null) {
                      AppDialog.messageDialog(context,
                          message: profileVideoValidate(videoState, _selectedProgramIds)!);
                    } else {
                      final response = await http.get(Uri.parse(
                          'https://www.youtube.com/oembed?url=${videoState.sourceUrl}&format=json'));
                
                      double aspectRatio = 16 / 9;
                
                      if (response.statusCode != 404) {
                        var metadata = jsonDecode(response.body) as Map<String, dynamic>;
                
                        List<dynamic> values = metadata.values.toList();
                
                        aspectRatio = values[5] / values[4];
                      }
                
                      videoState.aspectRatio = aspectRatio;
                
                      List<String> newProgramIds = _selectedProgramIds
                          .where((id) => !_originalSelectedProgramIds.contains(id))
                          .toList();
                      List<String> deletedProgramIds = _originalSelectedProgramIds
                          .where((id) => !_selectedProgramIds.contains(id))
                          .toList();
                      for (String id in newProgramIds) {
                        database.addVideoToProgram(
                            programId: id, videoId: videoState.id!, chatId: _chatIdsOfPrograms[id]!);
                      }
                      for (String id in deletedProgramIds) {
                        database.removeVideoFromProgram(programId: id, videoId: videoState.id!);
                      }
                      Navigator.pop(context);
                      widget.onDone(videoState);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
