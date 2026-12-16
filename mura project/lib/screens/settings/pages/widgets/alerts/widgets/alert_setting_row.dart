import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/text_display.dart';

class AlertSettingRow extends StatefulWidget {
  const AlertSettingRow(
      {super.key, required this.title, this.isFollowersSettings = false});
  final String title;
  final bool isFollowersSettings;

  @override
  State<AlertSettingRow> createState() => _AlertSettingRowState();
}

class _AlertSettingRowState extends State<AlertSettingRow> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: !widget.isFollowersSettings ? 1 : 3,
            child: TextDisplay(
              text: widget.title,
              fontColor: FontColor.black,
              fontWeight: FontWeight.normal,
              fontSize: FontSize.normalPlus,
            ),
          ),
          Expanded(
              flex: !widget.isFollowersSettings ? 1 : 5,
              child: Padding(
                padding: const EdgeInsets.only(right: 15.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AlertSettingInput(
                      isDefaultSelected: false,
                      isDisabled: false,
                    ),
                    AlertSettingInput(
                      isDefaultSelected: true,
                      isDisabled: false,
                    ),
                    AlertSettingInput(
                      isDefaultSelected: false,
                      isDisabled: true,
                    ),
                    if (widget.isFollowersSettings)
                      AlertSettingInput(
                        isDefaultSelected: true,
                        isDisabled: true,
                      ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class AlertSettingInput extends StatefulWidget {
  const AlertSettingInput({
    super.key,
    required this.isDefaultSelected,
    required this.isDisabled,
  });
  final bool isDefaultSelected;
  final bool isDisabled;

  @override
  State<AlertSettingInput> createState() => _AlertSettingInputState();
}

class _AlertSettingInputState extends State<AlertSettingInput> {
  late bool isSelected;
  @override
  void initState() {
    super.initState();
    isSelected = widget.isDefaultSelected;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (!widget.isDisabled) {
          setState(() {
            isSelected = !isSelected;
          });
        }
      },
      child: Container(
        width: 35,
        height: 30,
        decoration: BoxDecoration(
          color: AppColors.transparent,
          border: Border.all(
            color: widget.isDisabled
                ? AppColors.feintDark
                : isSelected
                    ? AppColors.deepBlue
                    : AppColors.white,
            width: 4,
          ),
          borderRadius: BorderRadius.circular(6.0),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: Container(
            width: isSelected ? 25 : 0,
            height: isSelected ? 20 : 0,
            decoration: BoxDecoration(
              color: isSelected
                  ? widget.isDisabled
                      ? AppColors.feintDark
                      : AppColors.deepBlue
                  : AppColors.transparent,
              borderRadius: BorderRadius.circular(6.0),
            ),
          ),
        ),
      ),
    );
  }
}
