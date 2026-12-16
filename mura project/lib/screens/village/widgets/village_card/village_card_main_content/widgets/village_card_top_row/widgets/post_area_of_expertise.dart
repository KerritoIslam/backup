import 'package:flutter/material.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/text_display.dart';

class PostAreaOfExpertise extends StatelessWidget {
  const PostAreaOfExpertise(
      {super.key, required this.userInfo, this.isBcast = false})
     ;

  final UserInfo userInfo;
  final bool isBcast;

  @override
  Widget build(BuildContext context) {
    // this is just a dummy data waiting for pull request to update the code.
    // final areaOfExpertise = [
    //   "Test",
    //   "teach",
    //   "something else",
    //   "idk",
    //   "Global Elit",
    //   "Grand Master"
    // ];
    return Expanded(
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width -70),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: (userInfo.areaOfSpecialty ?? [])
                .map<Widget>((specialty) => Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        TextDisplay(
                          text: specialty,
                          textAlign: TextAlign.start,
                          maxLines: 1,
                          fontWeight: FontWeight.w600,
                          fontSize: isBcast ? FontSize.small : FontSize.normal,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (userInfo.areaOfSpecialty!.last !=
                            specialty) // Don't add separator after the last item
                          Text(' | ',
                              style: TextStyle(
                                  fontSize: isBcast
                                      ? FontSize.small.fontSize
                                      : FontSize.normal.fontSize)),
                      ],
                    ))
                .toList(),
          ),
        ),
      ),
    );
  }
}
