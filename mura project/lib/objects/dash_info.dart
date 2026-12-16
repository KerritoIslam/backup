
import 'package:mura/miscellaneous/constants/app_constants.dart';

class DashInfo {
  DashInfo({
    this.philosophy = "",
    this.introVideo = "",
    this.identityVerificationPhoto = "",
    this.licenseCertProofPhotos
  }){
    licenseCertProofPhotos = licenseCertProofPhotos ?? [];
  }

  String philosophy;
  String introVideo;
  String identityVerificationPhoto;
  List<String>? licenseCertProofPhotos;

  factory DashInfo.fromMap(Map<String, dynamic> json) {
    final licenseCertProofPhotosList = (json[AppConstants.licenseCertProofPhotos] ?? []) as List;
    return DashInfo(
      philosophy: json[AppConstants.philosophy] ?? "",
      introVideo: json[AppConstants.introVideo] ?? "",
      identityVerificationPhoto: json[AppConstants.identityVerificationPhoto] ?? "",
      licenseCertProofPhotos: licenseCertProofPhotosList.map((e) => e.toString()).toList()
    );
  }

}