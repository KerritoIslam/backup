import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/credentials.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/bubble_tag.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.textKey,
    required this.textValue,
    this.isAgenda = false,
    this.largeText = false,
    this.noSemicolon = false,
    this.isTag = false,
    this.showcamera = false,
    this.program,
    this.certifitcations,
    this.bachDegrees,
    this.mastDegrees,
    this.phdDegrees,
    this.specialties,
  });

  final bool showcamera;
  final bool isTag;
  final String textKey;
  final List<String> textValue;
  final int showEllipsesLength = 30;
  final double iconSize = 10;
  final bool isAgenda;
  final bool largeText;
  final bool noSemicolon;
  final Program? program;
  final List<Certification>? certifitcations;
  final List<Degree>? bachDegrees;
  final List<Degree>? mastDegrees;
  final List<Degree>? phdDegrees;
  final List<Specialty>? specialties;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: isAgenda
          ? EdgeInsets.symmetric(vertical: Dimensions.THIN_MARGIN)
          : EdgeInsets.only(right: Dimensions.NORMAL_MARGIN),
      child: !isTag
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextDisplay(
                  text: textKey + (noSemicolon ? "" : ":"),
                  fontColor: isAgenda
                      ? FontColor.deepBlue
                      : FontColor.programCategory,
                  fontWeight: FontWeight.bold,
                  fontSize: largeText ? FontSize.normalPlus : FontSize.small,
                ),
                Space(),
                Expanded(
                  child: TextDisplay(
                    text: textValue.first,
                    fontSize: largeText ? FontSize.normal : FontSize.small,
                    fontWeight: FontWeight.bold,
                    overflow: isAgenda ? null : TextOverflow.ellipsis,
                    softWrap: isAgenda ? true : false,
                  ),
                ),
              ],
            )
          : Wrap(
              crossAxisAlignment: WrapCrossAlignment.start,
              spacing: 2.0, // Horizontal space between tags
              runSpacing: Dimensions.THIN_MARGIN,
              children: [
                TextDisplay(
                  text: textKey + (noSemicolon ? "" : ":"),
                  fontColor: isAgenda
                      ? FontColor.deepBlue
                      : FontColor.programCategory,
                  fontWeight: FontWeight.bold,
                  fontSize: largeText ? FontSize.normalPlus : FontSize.small,
                ),
                Space(),
                ...textValue.map((tag) {
                  return GestureDetector(
                    onTap: () {
                      if (certifitcations != null) {
                        for (Certification cert in certifitcations!) {
                          if (cert.acronym == tag) {
                            _showImageDialog(context, cert.certImage);
                          }
                        }
                      }
                      if (bachDegrees != null) {
                        for (Degree degree in bachDegrees!) {
                          if (degree.fullText.contains(tag)) {
                            _showImageDialog(context, degree.degreeImage);
                          }
                        }
                      }
                      if (mastDegrees != null) {
                        for (Degree degree in mastDegrees!) {
                          if (degree.fullText.contains(tag)) {
                            _showImageDialog(context, degree.degreeImage);
                          }
                        }
                      }
                      if (phdDegrees != null) {
                        for (Degree degree in phdDegrees!) {
                          if (degree.fullText.contains(tag)) {
                            _showImageDialog(context, degree.degreeImage);
                          }
                        }
                      }
                      if (specialties != null) {
                        for (Specialty specialty in specialties!) {
                          if (specialty.fullText.contains(tag) &&
                              specialty.fullText
                                  .toLowerCase()
                                  .contains(textKey.toLowerCase())) {
                            _showImageDialog(context, specialty.specialtyImage);
                          }
                        }
                      }
                    },
                    child: BubbleTag(
                      horizontalPadding: showcamera ? 0 : null,
                      verticalPadding: showcamera ? 0 : null,
                      stringWidget: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: showcamera ? 5 : 0),
                            child: TextDisplay(
                              text: tag,
                              fontColor: FontColor.programTitle,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (showcamera) ...[
                            Space(
                              spacing: Spacing.small,
                            ),
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 5,vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.deepBlue,
                                borderRadius: BorderRadius.only(
                                    topRight: Radius.circular(
                                        Dimensions.SMALL_CARD_ROUNDING),
                                    bottomRight: Radius.circular(
                                        Dimensions.SMALL_CARD_ROUNDING)),
                              ),
                              child: Icon(
                                Icons.control_camera_rounded,
                                color: AppColors.white,
                                size: 15,
                              ),
                            ),
                          ],
                        ],
                      ),
                      fontSize: largeText ? FontSize.normal : FontSize.small,
                      color: const Color.fromRGBO(177, 228, 252, 1),
                      useProgramTitleColor: true,
                    ),
                  );
                }),
              ],
            ),
    );
  }

  void _showImageDialog(BuildContext context, String url) => showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: InteractiveViewer(
            child: Image.network(
              url,
            ),
          ),
        );
      },
    );
  }
