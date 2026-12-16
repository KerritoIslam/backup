// import 'dart:collection';
// import 'dart:math';

import 'package:flutter/material.dart';
// import 'package:smile_flutter_3/smile_flutter_3.dart';

import '../../models/user_model.dart';

class VerifyID extends StatefulWidget {
  const VerifyID({super.key});
//   final String userId;
// required this.userId
  @override
  State<VerifyID> createState() => _VerifyIDState();
}

class _VerifyIDState extends State<VerifyID> {
  late UserModel userModel;
  var fullNameCheck = "";
  var dobCheck = "";
  var userAddressCheck = "";
  var userGenderCheck = "";
  var sdkFullName = "";
  var sdkDOB = "";
  var sdkAddress = "";
  var sdkGender = "";
  var isFullNameVerified = false;
  var isAddressVerified = false;
  var isDOBVerified = false;
  var isGenderVerified = false;
  final bool _isLoading = false;
  TextEditingController nameController = TextEditingController();
  TextEditingController genderController = TextEditingController();
  TextEditingController dobController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  Map<String, bool> verifyStatus = {
    'address': false,
    'dob': false,
    'fullName': false,
    'gender': false
  };
  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    return Stack(
    children: [
       Scaffold(
        appBar: AppBar(
            // You can leave this empty or remove it if you don't want an app bar
            ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              OutlinedButton(
                  onPressed: () async {
                    //Selfie Capture
                    // var userFullName = "${userModel.lastName} ${userModel.firstName} ${userModel.middleInitial}";
                    // fullNameCheck = userFullName;
                    // var userdob = userModel.dateOfBirth;
                    // String formattedDateCheck = userdob.toString().split(' ')[0];
                    // dobCheck = formattedDateCheck.toString();
                    // var userAddress = userModel.basedInCity;
                    // userAddressCheck = userAddress;
                    // var userGender = userModel.gender;
                    // userGenderCheck = userGender.toString();

                    // var rng = Random();
                    // var randomJobID = rng.nextInt(1000);
                    // var userIdInfo = HashMap<String, String>();
                    // userIdInfo["country"] = "US"; //String Alpha-2 country code
                    // userIdInfo["id_type"] = "";
                    // userIdInfo["allow_re_enroll"] = "true"; //==> will allow reuse of user ids
                    // userIdInfo["use_enrolled_image"] =
                    //     "false"; // ==> will allow to update enrolled selfie

                    // var partnerParams = HashMap<String, String>();
                    // partnerParams["user_id"] = userModel.userId;
                    // var jobID = userModel.userId + randomJobID.toString();
                    // partnerParams["job_id"] = jobID;
                    // partnerParams["job_type"] = "6";
                    // var result = await SmileFlutter.captureSelfieAndIDCard("");
                    // var resultCode = result!["SID_RESULT_CODE"];
                    // var resultTag = result["SID_RESULT_TAG"];
                    // if (resultCode == -1) {
                    //   try {
                    //     _isLoading = true;
                    //     var submitResult = await SmileFlutter.submitJob(
                    //         resultTag, 6, false, "", partnerParams, userIdInfo, null);

                    //     Map<Object?, Object?> historyEntry = submitResult!['history'][0];

                    //     historyEntry['Result'];

                    //     Object? fullName = historyEntry['FullName'];
                    //     Object? dob = historyEntry['DOB'];
                    //     Object? gender = historyEntry['Gender'];
                    //     Object? address = historyEntry['Address'];

                    //     if (address.toString().contains(userAddress.toUpperCase())) {
                    //       verifyStatus.update('address', (v) {
                    //         return true;
                    //       });
                    //     } else {
                    //       addressController.text = userAddress;
                    //     }
                    //     sdkAddress = address.toString();
                    //     if (gender.toString() == userGender!.toUpperCase()) {
                    //       verifyStatus.update('gender', (v) {
                    //         return true;
                    //       });
                    //     } else {
                    //       genderController.text = userGender;
                    //     }
                    //     sdkGender = gender.toString();
                    //     if (fullName.toString() == userFullName.toUpperCase()) {
                    //       verifyStatus.update('fullName', (v) {
                    //         return true;
                    //       });
                    //     } else {
                    //       nameController.text = userFullName;
                    //     }
                    //     sdkFullName = fullName.toString();
                    //     String formattedDate = userdob.toString().split(' ')[0];
                    //     if (dob.toString() == formattedDate) {
                    //       verifyStatus.update('dob', (v) {
                    //         return true;
                    //       });
                    //     } else {
                    //       dobController.text = userdob.toString().split(' ')[0];
                    //     }
                    //     _isLoading = false;
                    //     sdkDOB = dob.toString();
                    //     openDialog();
                    //   } catch (e) {
                    //     debugPrint("Error in verify_id: $e");
                    //   }
                    // }
                  },
                  child: Text("Start")),
              OutlinedButton(
                  onPressed: () async {
                    openDialog();
                  },
                  child: Text("Test Button"))
            ],
          ),
        )),
                      if (_isLoading)
          const Opacity(
            opacity: 0.8,
            child: ModalBarrier(dismissible: false, color: Colors.black),
          ),
        if (_isLoading)
          const Center(
            child: CircularProgressIndicator(),
          ),
        ]);
  }

  Future openDialog() => showDialog(
      context: context,
      builder: (context) => AlertDialog(
            title: Text("Identifying Information Check"),
            content: SizedBox(
              height: 260,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(8.0), // You can adjust the padding as needed
                    child: Row(
                      children: [
                        verifyStatus['fullName'] == true
                            ? Text(fullNameCheck)
                            : Expanded(
        child: TextField(style: TextStyle(color: Colors.red),
          controller: nameController,

        ),
      ),
                        Spacer(),
                        Text(sdkFullName),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(8.0), // You can adjust the padding as needed
                    child: Row(
                      children: [
                        verifyStatus['gender'] == true
                            ? Text(userGenderCheck)
                            : Expanded(child: TextField(
                              style: TextStyle(color: Colors.red),
                                controller: genderController,
                              ),),
                        Spacer(),
                        Text(sdkGender),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(8.0), // You can adjust the padding as needed
                    child: Row(
                      children: [
                        verifyStatus['dob'] == true
                            ? Text(dobCheck)
                            : Expanded( child: TextField(style: TextStyle(color: Colors.red),
                                controller: dobController,
                              ),),
                        Spacer(),
                        Text(sdkDOB),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(8.0), // You can adjust the padding as needed
                    child: Row(
                      children: [
                        verifyStatus['address'] == true
                            ? Text(userAddressCheck)
                            : Expanded(child: TextField(style: TextStyle(color: Colors.red),
                                controller: addressController,

                              ),),
                        Spacer(),
                        Text(sdkAddress),
                      ],
                    ),
                  ),
                ],
              ),
             
            ),
            actions: [
              TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text("SUBMIT"))
            ],
          ));
}
