import 'package:flutter/material.dart';
import 'package:mura/extensions/formatters/currency_string_formatter.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/screens/seek/functions/currency.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/miscellaneous/constants/app_language.dart';
import '../../../screens/seek/widgets/info_key.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';

class EventFields extends StatefulWidget {
  const EventFields({
    super.key,
    required this.sesh,
    required this.onChangedSesh,
    required this.welcomeMessageInput
  });

  final Sesh sesh;
  final Function(Sesh) onChangedSesh;
  final Widget welcomeMessageInput;

  @override
  State<EventFields> createState() => _EventFieldsState();
}

class _EventFieldsState extends State<EventFields> {
  TextEditingController purposeController = TextEditingController();
  FocusNode purposeFocus = FocusNode();
  TextEditingController ticketPriceController = TextEditingController();
  FocusNode ticketPriceFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    purposeController.text = widget.sesh.purpose ?? "";
    ticketPriceController.text = widget.sesh.eventTicketPrice?.toString() ?? "";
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
            InfoKey(AppLanguage.ticketPrice),
            sp.Space(),
            Expanded(
              child: DialogInputField(
                height: MediaQuery.of(context).size.height * .06, 
                controller: ticketPriceController, 
                focus: ticketPriceFocus, 
                type: DialogInputType.double,
                prefix: Currency.currency,
                inputFormatters: [CurrencyFormatter(locale: Currency.locale)],
                onChanged: (String value){
                  widget.sesh.eventTicketPrice = double.tryParse(ticketPriceController.text.replaceAll(",", ""));
                  widget.onChangedSesh(widget.sesh);
                }
              )
            )
          ]
        ),
        sp.Space(),
        widget.welcomeMessageInput
      ],
    );
  }
}