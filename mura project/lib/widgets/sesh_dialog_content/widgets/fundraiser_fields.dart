import 'package:flutter/material.dart';
import 'package:mura/extensions/formatters/currency_string_formatter.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/screens/seek/functions/currency.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/input_fields/dialog_input_field.dart';
import '../../../screens/seek/widgets/info_key.dart';

class FundraiserFields extends StatefulWidget {
  const FundraiserFields({
    super.key,
    required this.sesh,
    required this.welcomeMessageInput,
    required this.onChangedSesh
  });

  final Sesh sesh;
  final Widget welcomeMessageInput;
  final Function(Sesh) onChangedSesh;

  @override
  State<FundraiserFields> createState() => _FundraiserFieldsState();
}

class _FundraiserFieldsState extends State<FundraiserFields> {
  TextEditingController purposeController = TextEditingController();
  FocusNode purposeFocus = FocusNode();
  TextEditingController goalAmountController = TextEditingController();
  FocusNode goalAmountFocus = FocusNode();
  List<TextEditingController> suggestedDonationsControllers = [TextEditingController(), TextEditingController(), TextEditingController(), TextEditingController()];

  @override
  void initState() {
    super.initState();
    purposeController.text = widget.sesh.purpose ?? "";
    goalAmountController.text = widget.sesh.fundGoalAmount?.toString() ?? "";
    for(int x = 0; x < suggestedDonationsControllers.length; x++) {
      suggestedDonationsControllers[x].text = 
      widget.sesh.suggestedDonations != null && widget.sesh.suggestedDonations!.length > x
      ? widget.sesh.suggestedDonations![x].toString() : "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: const [
            InfoKey(AppLanguage.purpose),
          ]
        ),
        sp.Space(),
        DialogInputField(
          height: MediaQuery.of(context).size.height * .06, 
          controller: purposeController, 
          focus: purposeFocus, 
          title: AppLanguage.enterPurpose,
          type: DialogInputType.string,
          onChanged: (String value){
            widget.sesh.purpose = purposeController.text;
            widget.onChangedSesh(widget.sesh);
          }
        ),
        sp.Space(),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            InfoKey(AppLanguage.goalAmount),
            sp.Space(),
            Expanded(
              child: DialogInputField(
                height: MediaQuery.of(context).size.height * .06, 
                controller: goalAmountController, 
                focus: goalAmountFocus, 
                type: DialogInputType.double,
                prefix: Currency.currency,
                inputFormatters: [CurrencyFormatter(locale: Currency.locale)],
                onChanged: (String value){
                  widget.sesh.fundGoalAmount = double.tryParse(goalAmountController.text.replaceAll(",", ""));
                  widget.onChangedSesh(widget.sesh);
                }
              )
            )
          ]
        ),
        sp.Space(),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: const [
            InfoKey(AppLanguage.suggestedDonations),
          ]
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
            child: Container(
              alignment: Alignment.center,
              height: MediaQuery.of(context).size.height * .06,
              child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: suggestedDonationsControllers.length,
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index){
                    return  Padding(
                      padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
                      child: SizedBox(
                      width: MediaQuery.of(context).size.width * .2,
                      child: DialogInputField(
                        controller: suggestedDonationsControllers[index], 
                        type: DialogInputType.double,
                        prefix: Currency.currency,
                        fontSize: FontSize.normal.fontSize,
                        padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
                        inputFormatters: [CurrencyFormatter(locale: Currency.locale)],
                        onChanged: (String value) {
                          widget.sesh.suggestedDonations != null ? widget.sesh.suggestedDonations![index] = double.tryParse(suggestedDonationsControllers[index].text) : null;
                        }
                      )
                    ));
                  }
                )
            )
        )
          ],
        ),
        sp.Space(),
        widget.welcomeMessageInput
      ],
    );
  }
}