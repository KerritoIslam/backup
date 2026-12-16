import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/social_links.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/widgets/social_row/edit_social_link/link_edit_row.dart';
import 'package:mura/screens/profile/widgets/social_row/social_card/social_card_object.dart';
import 'package:mura/widgets/buttons.dart';

import '../../../../../miscellaneous/AppMethods.dart';
import '../../../../../miscellaneous/constants/app_language.dart';
import '../../../../../widgets/sliding_pop_ups.dart';

void launchEditSocialLinksDialog(context,
    {required UserInfo userInfo, required Function(SocialLinks) onSave}) {
  double rowHeight = MediaQuery.of(context).size.height * .05;
  SlidingPopUp.slidingPopUpBottom(context,
      title: AppLanguage.socialLinks,
      height: SlidingPopUpHeight.mediumPlus,
      child: Expanded(
        child: EditSocialLinksDialog(
            userInfo: userInfo, rowHeight: rowHeight, onSave: onSave),
      ));
}

class EditSocialLinksDialog extends StatefulWidget {
  const EditSocialLinksDialog(
      {super.key,
      required this.userInfo,
      required this.rowHeight,
      required this.onSave});

  final UserInfo userInfo;
  final double rowHeight;
  final Function(SocialLinks) onSave;

  @override
  State<EditSocialLinksDialog> createState() => _EditSocialLinksDialogState();
}

class _EditSocialLinksDialogState extends State<EditSocialLinksDialog> {
  List<SocialCardObject>? socialCardObjects;
  bool _hasError = false;

  @override
  void initState() {
    socialCardObjects = SocialCardObject.socialCardObjects(widget.userInfo);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * .65,
          child: Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ListView.builder(
                        shrinkWrap: true,
                        itemCount: socialCardObjects!.length,
                        itemBuilder: (BuildContext context, int index) =>
                            LinkEditRow(
                                hasError: _hasError,
                                onErrorChanged: (bool error) {
                                  setState(() {
                                    _hasError = error;
                                  });
                                },
                                rowHeight: widget.rowHeight,
                                socialCardObjects: socialCardObjects!,
                                index: index,
                                onChanged: (String text) =>
                                    socialCardObjects![index].link = text)),
                    SizedBox(
                      height: 50,
                      width: MediaQuery.of(context).size.width * 0.8,
                      child: SaveButton(onTap: () {
                        if (!_hasError) {
                          widget.onSave(SocialLinks(
                            website: socialCardObjects![0].link,
                            linkedIn: socialCardObjects![1].link,
                            instagram: socialCardObjects![2].link,
                            facebook: socialCardObjects![3].link,
                            wikipedia: socialCardObjects![4].link,
                            twitter: socialCardObjects![5].link,
                            tikTok: socialCardObjects![6].link,
                            youTube: socialCardObjects![7].link,
                          ));
                          Navigator.pop(context);
                        } else {
                          AppMethods.showToast(context,
                              message: AppLanguage.unAcceptableLink);
                        }
                      }),
                    )
                  ])),
        ),
      ),
    );
  }
}
