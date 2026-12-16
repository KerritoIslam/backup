import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/address_finder/widget/location_input.dart';
import 'package:mura/widgets/space.dart';

class SelectedLocation extends StatefulWidget {
  const SelectedLocation(
      {super.key,
      this.isBasicInfo = false,
      this.userInfo,
      this.clearLocation,
      required this.place,
      required this.onStar,
      required this.goToLocation,
      required this.removeStar});
  final bool isBasicInfo;
  final Place place;
  final UserInfo? userInfo;
  final Function()? clearLocation;
  final Function() onStar;
  final Function() removeStar;
  final Function() goToLocation;

  @override
  State<SelectedLocation> createState() => _SelectedLocationState();
}

class _SelectedLocationState extends State<SelectedLocation> {
  @override
  Widget build(BuildContext context) {
    late bool isStarred;
    if (!widget.isBasicInfo) {
      isStarred = widget.userInfo!.starredLocations!
          .any((e) => widget.place.placeId == e.placeId);
    } else {
      isStarred = false;
    }
    return Container(
      height: 55,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if(widget.isBasicInfo)
            GestureDetector(
              onTap: () {
                widget.clearLocation!();
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: AppColors.red,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(10),
                    bottomLeft: Radius.circular(10),
                  ),
                ),
                child: Icon(
                  Icons.arrow_back_sharp,
                  color: AppColors.white,
                ),
              ),
            ),
          if(widget.isBasicInfo)
            Space(
              spacing: Spacing.normal,
            ),
          if (!widget.isBasicInfo)
            IconButton(
                onPressed: () {
                  if (isStarred) {
                    widget.removeStar();
                  } else {
                    widget.onStar();
                  }
                },
                icon: Icon(
                  isStarred ? Icons.star : Icons.star_border,
                  color: AppColors.secondaryAccent,
                )),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 10.0),
                child: Text(
                  widget.place.description,
                  textAlign: TextAlign.left,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              widget.goToLocation();
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: AppColors.blue,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                ),
              ),
              child: Icon(
                Icons.arrow_forward_sharp,
                color: AppColors.white,
              ),
            ),
          )
        ],
      ),
    );
  }
}
