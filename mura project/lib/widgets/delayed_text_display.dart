import 'dart:async';

import 'package:flutter/material.dart';

class DelayedListBuilder extends StatefulWidget {
  const DelayedListBuilder({required this.period, super.key, required this.builder});
  final Duration period;
  final Widget Function(int index) builder;

  @override
  State<DelayedListBuilder> createState() => _DelayedListBuilderState();
}

class _DelayedListBuilderState extends State<DelayedListBuilder> {
  late Timer timer;
  int i = 0;

  @override
  initState() {
    super.initState();
    timer = Timer.periodic(
      widget.period,
      (Timer t) => setState(() => i++),
    );
  }

  @override
  dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(i);
  }
}
