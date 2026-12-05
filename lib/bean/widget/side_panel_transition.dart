import 'package:flutter/material.dart';
import 'package:kazumi/theme/apple_design.dart';

class SidePanelTransition extends StatelessWidget {
  const SidePanelTransition({
    super.key,
    required this.animation,
    required this.child,
  });

  static const duration = Duration(milliseconds: 220);

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (AppleMotion.reduceMotion(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(animation.drive(CurveTween(curve: Curves.easeOutCubic))),
      child: child,
    );
  }
}
