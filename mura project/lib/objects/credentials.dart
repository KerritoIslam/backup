import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Credentials {
  Credentials({this.certifications, this.degrees, this.specialties,this.residency,this.fellowship}) {
    certifications = certifications ?? [];
    degrees = degrees ?? [];
    specialties = specialties ?? [];
    residency = residency ?? [];
    fellowship = fellowship ?? [];
  }

  List<Certification>? certifications;
  List<Degree>? degrees;
  List<Specialty>? specialties;
  List<Residency>? residency;
  List<Fellowship>? fellowship;

  factory Credentials.fromMap(Map<String, dynamic> json) {
    List certList = json[AppConstants.certifications] ?? [];
    List degreeList = json[AppConstants.degrees] ?? [];
    List specialtyList = json[AppConstants.specialties] ?? [];
    List fellowshipList= json[AppConstants.fellowships] ?? [];
    List residencyList = json[AppConstants.residencies] ?? [];
    return Credentials(
      certifications: certList.map((cert) => Certification.fromMap(cert)).toList(),
      degrees: degreeList.map((deg) => Degree.fromMap(deg)).toList(),
      specialties: specialtyList.map((spec) => Specialty.fromMap(spec)).toList(),
      fellowship: fellowshipList.map((spec) => Fellowship.fromMap(spec)).toList(),
      residency: residencyList.map((spec) => Residency.fromMap(spec)).toList(),
    );
  }
  factory Credentials.fromSnapshot(DocumentSnapshot snapshot, {String userId = ""}) {
    final data = snapshot.data();
    final userInfo = data != null ? data as Map<String, dynamic> : null;
    if (userInfo == null) return Credentials();
    return Credentials.fromMap(userInfo);
  }

  Map<String, dynamic> toMap() => {
        AppConstants.certifications: certifications!.map((cert) => cert.toMap()).toList(),
        AppConstants.degrees: degrees!.map((deg) => deg.toMap()).toList(),
        AppConstants.specialties: specialties!.map((spec) => spec.toMap()).toList(),
        AppConstants.fellowships: fellowship!.map((fel) => fel.toMap()).toList(),
        AppConstants.residencies: residency!.map((res) => res.toMap()).toList()
      };
}

class Certification {
  final String acronym;
  final String fullText;
  final int year;
  final bool isVerified;
  final String certImage;

  Certification(
      {required this.acronym,
      required this.fullText,
      required this.year,
      required this.isVerified,
      required this.certImage});

  factory Certification.fromMap(Map<String, dynamic> map) {
    return Certification(
      acronym: map['acronym'] ?? '',
      fullText: map['fullText'] ?? '',
      year: map['year'] ?? 0,
      isVerified: map['isVerified'] ?? false,
      certImage: map['certImage'] ?? '',
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'acronym': acronym,
      'fullText': fullText,
      'year': year,
      'isVerified': isVerified,
      'certImage': certImage
    };
  }
}

class Degree {
  final String fullText;
  final int year;
  final bool isVerified;
  final String degreeImage;

  Degree(
      {required this.fullText,
      required this.year,
      required this.isVerified,
      required this.degreeImage});

  factory Degree.fromMap(Map<String, dynamic> map) {
    return Degree(
      fullText: map['fullText'] ?? '',
      year: map['year'] ?? 0,
      isVerified: map['isVerified'] ?? false,
      degreeImage: map['degreeImage'] ?? '',
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'fullText': fullText,
      'year': year,
      'isVerified': isVerified,
      'degreeImage': degreeImage
    };
  }
}

class Specialty {
  final String fullText;
  final int year;
  final bool isVerified;
  final String specialtyImage;

  Specialty(
      {required this.fullText,
      required this.year,
      required this.isVerified,
      required this.specialtyImage});

  factory Specialty.fromMap(Map<String, dynamic> map) {
    return Specialty(
      fullText: map['fullText'] ?? '',
      year: map['year'] ?? 0,
      isVerified: map['isVerified'] ?? false,
      specialtyImage: map['specialtyImage'] ?? '',
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'fullText': fullText,
      'year': year,
      'isVerified': isVerified,
      'specialtyImage': specialtyImage
    };
  }
}


class Fellowship {
  final String fullText;
  final int year;
  final bool isVerified;

  Fellowship(
      {required this.fullText,
      required this.year,
      required this.isVerified});

  factory Fellowship.fromMap(Map<String, dynamic> map) {
    return Fellowship(
      fullText: map['fullText'] ?? '',
      year: map['year'] ?? 0,
      isVerified: map['isVerified'] ?? false,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'fullText': fullText,
      'year': year,
      'isVerified': isVerified,
    };
  }
}

class Residency {
  final String fullText;
  final int year;
  final bool isVerified;

  Residency(
      {required this.fullText,
      required this.year,
      required this.isVerified});

  factory Residency.fromMap(Map<String, dynamic> map) {
    return Residency(
      fullText: map['fullText'] ?? '',
      year: map['year'] ?? 0,
      isVerified: map['isVerified'] ?? false,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'fullText': fullText,
      'year': year,
      'isVerified': isVerified,
    };
  }
}

