import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';

class EditIcon extends StatelessWidget {
  const EditIcon({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.width * .1,
      child: FloatingActionButton(
        onPressed: onPressed,
        child: Icon(Icons.edit, size: 25, color: AppColors.white),
      ),
    );
  }
}
