import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class SharedLoading extends StatefulWidget {
  const SharedLoading({super.key});

  @override
  State<SharedLoading> createState() => _SharedLoadingState();
}

class _SharedLoadingState extends State<SharedLoading> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo,
      body: Center(
        child: LoadingAnimationWidget.discreteCircle(
          color: Colors.white,
          size: 50,
        ),
      ),
    );
  }
}
