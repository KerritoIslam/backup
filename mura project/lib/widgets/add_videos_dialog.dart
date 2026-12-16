import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/checkbox.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/widgets/youtube_video_player/youtube_video_player.dart';

class AddVideosDialog extends StatefulWidget {
  const AddVideosDialog({super.key, 
    required this.onVideoTap, 
    required this.linkedVideos, 
    required this.videosListFuture,
    this.onCreateProgramSPU = false,
    required this.currentUserInfo
  });

  final Function(String) onVideoTap;
  final List<String> linkedVideos;
  final Future videosListFuture;
  final bool onCreateProgramSPU;
  final UserInfo currentUserInfo;
  @override
  State<AddVideosDialog> createState() => _AddVideosDialogState();
}

class _AddVideosDialogState extends State<AddVideosDialog> {
  List<int> selected = [];

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: widget.videosListFuture,
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (!snapshot.hasData) {
          return  LoadingIndicator();
        } else {
          final documentList = (snapshot.data as QuerySnapshot).docs;
          if (documentList.isEmpty) return widget.onCreateProgramSPU ? _youHaventUploadedAVideo : Container();
          List<Map<String, dynamic>> documentMaps = [];
          for (var element in documentList) {
              final elementData = (element.data() ?? {}) as Map<String, dynamic>;
              elementData[AppConstants.id] = element.id;
              documentMaps.add(elementData);
          }
          List<Video> videosList = documentMaps.map((vid) => Video.fromMap(vid)).toList();

          List<String> videoIds = widget.linkedVideos.map((e) => e).toList();
          for (int x = 0; x < videosList.length; x++) {
            if (videoIds.contains(videosList[x].id)) selected.add(x);
          }

          return GridView.builder(
            itemCount: videosList.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
            ),
            itemBuilder: (context, index) {
              return Row(
                children: [ 
                  MuraCheckbox(
                      checked: selected.contains(index),
                      onChanged: () {
                        widget.onVideoTap(videosList[index].id!);
                        setState(() {
                          if (selected.contains(index))
                            {
                          selected.removeWhere((e) => e == index);
                          } else
                            {
                          selected.add(index);
                        }
                        });
                      },
                      type: CheckboxType.square),
                  YTVideoPlayer(
                    currentUserInfo: widget.currentUserInfo,
                    sourceUrl: videosList[index].sourceUrl,
                    videoSource: MediaSourceType.web,
                    width: MediaQuery.of(context).size.width / 3,
                    height: MediaQuery.of(context).size.width / 3,
                  ),
                ]
              );
            },
          );  
        }  
      }
    );
  }

  Widget get _youHaventUploadedAVideo {
    return Column(
      children: const [
        Space(spacing: Spacing.xxxlarge,),
        Space(spacing: Spacing.xxxlarge,),
        Space(spacing: Spacing.xxxlarge,),
        TextDisplay(
          text: AppLanguage.youHaventUploadedAVideo,
          fontColor: FontColor.deepBlue,
          fontSize: FontSize.large,
          fontWeight: FontWeight.bold,
        ),
        Spacer()
      ],
    );
  }
}