import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';

class GenderIcons extends StatelessWidget {
  const GenderIcons({super.key, required this.sesh, required this.iconSize});

  final Sesh sesh;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width *
        Dimensions.SESHVIEW_DD_PARTITION_WIDTH_FACTOR,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [          
          if (sesh.forMen) Image.asset('assets/icons/fellas.png', height: iconSize,),
          if (sesh.forWomen) Image.asset('assets/icons/ladies.png', height: iconSize,),
        ]
      ),
    );
  }
}