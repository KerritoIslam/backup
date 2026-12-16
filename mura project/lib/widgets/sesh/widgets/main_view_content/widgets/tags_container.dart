import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/bubble_tag.dart';

class TagsContainer extends StatelessWidget {
  const TagsContainer({super.key, required this.tags,required this.onTagClick});
  
  final Function(String value)? onTagClick;
  final List<String> tags;
  final double containerHeight = 20;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: containerHeight,
      child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: tags.length,
          itemBuilder: (context, index){
            return Padding(
                padding: EdgeInsets.only(right: Dimensions.SLIM_MARGIN),
                child: GestureDetector(
                  onTap: ()=> onTagClick?.call(tags[index]),
                  child: BubbleTag(
                      useWrap: false,
                      text: tags[index],
                      //fontWeight: FontWeight.w600,
                    //  fontSize: FontSize.xlarge,
                      useProgramTitleColor: true,
                      color: AppColors.sgTagCardColor,
                  ),
                )
            );
          }
      )
    );
  }
}