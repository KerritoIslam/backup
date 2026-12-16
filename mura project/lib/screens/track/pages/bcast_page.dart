import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/track_data.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/storage.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/track_model.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/widgets/post_input.dart';

class BcastPage extends StatefulWidget {
  const BcastPage({super.key, required this.photo, required this.onPost, this.seshId, this.programId, this.isSeshOrProgramTrackingPage = false, this.bcastType});

  final bool photo;
  final Function onPost;
  final String? seshId;
  final String? programId;
  final bool isSeshOrProgramTrackingPage;
  final BcastType? bcastType;

  @override
  State<BcastPage> createState() => _BcastPageState();
}

class _BcastPageState extends State<BcastPage> {
  bool loading = false;
  FocusNode focusNode = FocusNode();
  TextEditingController controller = TextEditingController();
  late Database database;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    TrackModel trackModel = TrackModel.of(context);
    database = Database(userId: userModel.userId);
    double screenHeight = MediaQuery.of(context).size.height;
    return Padding(
            padding: EdgeInsets.only(left: Dimensions.NORMAL_MARGIN, right: Dimensions.NORMAL_MARGIN),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!widget.photo && trackModel.routeSnapshot != null)
                    Padding(
                        padding: EdgeInsets.only(bottom: Dimensions.NORMAL_MARGIN),
                        child: ClipRRect(
                            borderRadius: BorderRadius.circular(8.0),
                            child: Image.memory(
                                trackModel.routeSnapshot!,
                                fit: BoxFit.fill,
                                height: MediaQuery.of(context).viewInsets.bottom > 0 ? screenHeight * .4 : screenHeight * .7
                            )
                        )
                    ),
                  if (widget.photo && trackModel.bcastImage != null)
                    Padding(
                        padding: EdgeInsets.only(bottom: Dimensions.NORMAL_MARGIN),
                        child: ClipRRect(
                            borderRadius: BorderRadius.circular(8.0),
                            child:  Image.file(
                                trackModel.bcastImage!,
                                fit: BoxFit.fill,
                                height: MediaQuery.of(context).viewInsets.bottom > 0 ? screenHeight * .4 : screenHeight * .7
                            )
                        )
                    ),
                  PostInput(
                      focusNode: focusNode,
                      controller: controller,
                      showCamera: false,
                      ),
                  SizedBox(
                        height: Dimensions.NORMAL_MARGIN,
                      ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Spacer(),
                      if(widget.photo)...[
                          BaseButton(
                            text: AppLanguage.retake,
                            width: MediaQuery.of(context).size.width *.3,
                            onTap: (){
                              AppMethods.takeImage()
                              .then((File? value) => {
                                trackModel.bcastImage = value
                              });
                            },
                          ),
                          Spacer(),
                      ], 
                      loading ? 
                        BaseButton(
                          width: MediaQuery.of(context).size.width *.3,
                          child: CircularProgressIndicator(color: AppColors.white,)) :
                        BaseButton(
                          width: MediaQuery.of(context).size.width *.3,
                          color: controller.text.isNotEmpty ? AppColors.mainAccent :AppColors.disabledButton,
                          icon: !widget.photo? Icons.location_on_outlined : Icons.camera_alt_outlined,
                          onTap: ()  {
                            if(controller.text.isNotEmpty){
                              onBcast(trackModel, userModel, context);
                            }
                          },
                          text: AppLanguage.bcast,
                        ),            
                      Spacer(),
                    ],
                  )
                ]
            )
        );
  }

  Future<void> onBcast(TrackModel trackModel, UserModel userModel, BuildContext context) async {
      setState(() {
      loading = true;
    });
      late String photoPath;
    if (!widget.photo) {
      final Directory tempDir = await getTemporaryDirectory();
      String id = TimeStamp.now().forID;
      File fileToBeUploaded = await File('${tempDir.path}/$id.jpg').create();
      fileToBeUploaded = await fileToBeUploaded.writeAsBytes(trackModel.routeSnapshot!);
      photoPath = fileToBeUploaded.path;
    } else {
                          photoPath = trackModel.bcastImage!.path;
                        }
    final List<Map<String, dynamic>> media = [
      {
        AppConstants.type: AppConstants.image,
        AppConstants.source: photoPath
      }
    ];
    Storage.uploadVillageMedia(userId: userModel.userId, media: media)
      .then((value) async {
        // Determine bcast type and ids
        String? seshId = widget.seshId;
        String? programId = widget.programId;
        BcastType? bcastType = widget.bcastType;
        if (bcastType == null) {
        if (seshId != null) {
          bcastType = BcastType.sesh;
        } else if (programId != null) {
          bcastType = BcastType.program;
          }
        }
        if (bcastType == BcastType.sesh) {
          debugPrint('sesh 111222333');
        } else if (bcastType == BcastType.program) {
          debugPrint('program 111222333');
        }
        await database.uploadNewVillagePost(
          value: VillagePost(
            author: userModel.userId,
            content: controller.text,
            datetime: TimeStamp.now(),
              reports: [],
            likes: [],
            shares: [],
            media: value,
            responseEnabled: true,
            trackData: _trackData(trackModel),
            seshId: seshId,
            programId: programId,
            bcastType: bcastType,
          ).toMap()
          ..['postType'] = bcastType == BcastType.sesh ? 'sesh' : bcastType == BcastType.program ? 'program' : null,
        ).then((value) async {
          // --- Update group averages ONLY if from program/sesh tracking page ---
          if (widget.isSeshOrProgramTrackingPage) {
            if (bcastType == BcastType.sesh && seshId != null) {
              await database.updateGroupAveragesForSesh(seshId);
            } else if (bcastType == BcastType.program && programId != null) {
              await database.updateGroupAveragesForProgram(programId);
            }
          }
          // --- End update group averages ---
          setState(() {
            loading = true;
          });
          Navigator.pop(context);
          AppMethods.showToast(context, message: AppLanguage.bcastedToVillage);
          trackModel.clearTrack();
          widget.onPost();
        });
      }).catchError((e){
        setState(() {
          loading = true;
        });
        AppMethods.showToast(context, message: AppLanguage.errorOccurredPleaseRetry);
      });  
  }
  TrackData _trackData(TrackModel trackModel) {
    return TrackData(
      distance: trackModel.distance,
      duration: trackModel.timeElapsed,
      maxSpeed: trackModel.speed,
      maxElevation: trackModel.elevation,
      pace: trackModel.pace,
      calories: trackModel.calories,
      maxHeartRate: trackModel.heartRate,
      actionStep: trackModel.selectedStep!
    );
  }
}