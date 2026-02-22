import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class NeumorphicContainer extends StatelessWidget {
  final Widget child;
  final double padding;
  final bool isPressed;
  final BoxShape shape;

  const NeumorphicContainer({
    super.key, 
    required this.child, 
    this.padding = 20.0, 
    this.isPressed = false,
    this.shape = BoxShape.rectangle,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: AppColors.background,
        shape: shape,
        borderRadius: shape == BoxShape.circle ? null : BorderRadius.circular(20),
        boxShadow: isPressed ? [] : [
          const BoxShadow(
            color: AppColors.shadowDark,
            offset: Offset(8, 8),
            blurRadius: 15,
          ),
          const BoxShadow(
            color: AppColors.shadowLight,
            offset: Offset(-8, -8),
            blurRadius: 15,
          ),
        ],
      ),
      child: child,
    );
  }
}