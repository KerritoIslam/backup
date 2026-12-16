import 'package:flutter/material.dart';

RichText buildGeneralProgramRichText(BuildContext context) {
  return RichText(
    textAlign: TextAlign.justify, // Set overall text alignment
    text: TextSpan(
      style: DefaultTextStyle.of(context).style,
      children: const <TextSpan>[
        TextSpan(text: 'Every villager on Múra gets to experience any program once before committing to it monthly. This is what we call FE. This allows you to determine whether a program or the specialist is the right fit for you.', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 16.5, color: Colors.black)),
        TextSpan(text: ' In group programs', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.5, color: Colors.black)),
        TextSpan(text: ', you have 30min after your first scheduled class ends to decide whether to remain or leave the program. If you remain you\'ll be charged for that month and every successive months until you select the leave button or until the program ends. If you leave before your first class + 30min, you won\'t be charged for the month. The benefit of skipping FE is to unlock resources like studys and/or videos linked to the program otherwise you’ll have to wait till your FE is used up to get access.', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 16.5, color: Colors.black)),
        TextSpan(text: ' In personal programs', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.5, color: Colors.black)),
        TextSpan(text: ', you cannot skip FE, and to complete it you’ll have to approve the plan the specialist designs for your desired goal. In both cases, before entry you’ll know if you still have FE by selecting the desired program and looking for a distinctive First Experience tag under highlights in the drop-down - always the first one.', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 16.5, color: Colors.black)),
      ],
    ),
    
  );
}