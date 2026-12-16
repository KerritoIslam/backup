import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/swipeable_overline.dart';

class SlidingPanel extends StatefulWidget {
  final Widget child;
  final double width;
  
  const SlidingPanel({
    Key? key,
    required this.child,
    this.width = 0.85, // Default to 85% of screen width
  }) : super(key: key);

  @override
  _SlidingPanelState createState() => _SlidingPanelState();
}

class _SlidingPanelState extends State<SlidingPanel> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late SpringSimulation _simulation;
  double _dragPosition = 1.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1500),
    );

    const springDescription = SpringDescription(
      mass: 1.5,         
      stiffness: 400,    
      damping: 20,       
    );

    _simulation = SpringSimulation(
      springDescription,
      0, 
      1, 
      0, 
    );
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    _dragPosition -= details.primaryDelta! * (MediaQuery.of(context).size.width * widget.width);
    _dragPosition = _dragPosition.clamp(0.0, 1.0);
    _controller.value = _dragPosition;
  }



  void _handleDragEnd(DragEndDetails details) {
    final double velocity = details.primaryVelocity!/ 100 ;
    

    if (_controller.value == 0.0) {
      _simulation = SpringSimulation(
        SpringDescription(
          mass: 1.0,         
          stiffness: 400,    
          damping: 20,       
        ),
        _controller.value,
        0.0,
        -velocity,
      );
      _controller.animateWith(_simulation);
    } else {
      _simulation = SpringSimulation(
        SpringDescription(
          mass: 1.0,         
          stiffness: 400,    
          damping: 20,       
        ),
        _controller.value,
        1.0,
        velocity,
      );
      _controller.animateWith(_simulation);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          right: 0,
          top: kToolbarHeight * 2.5,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(
                 (_controller.value * MediaQuery.of(context).size.width * Dimensions.TRACK_AS_TRAY_REL_WIDTH - 5 ) + 1,
                  0,
                ),
                child: GestureDetector(
                  onHorizontalDragUpdate: _handleDragUpdate,
                  onHorizontalDragEnd: _handleDragEnd,
                  child: Row(
                    children: [
                      VerticalWhiteBar(trayHeight: 100, onTap: () => setState((){})),
                      widget.child, 
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }


  

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
} 

class VerticalWhiteBar extends StatelessWidget {
  const VerticalWhiteBar({
    super.key,
    required this.trayHeight,
    required this.onTap,
  });

  final double trayHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
                  color: AppColors.transparent,
                  height: trayHeight,
                  alignment: Alignment.center,
                  child: SwipeableOverline(
      height: Dimensions.SWIPEABLE_CONTAINER_BAR_WIDTH_FACTOR * MediaQuery.of(context).size.width,
                      width: Dimensions.SWIPEABLE_CONTAINER_BAR_HEIGHT,
      onTap: onTap
    )
    );
  }
}