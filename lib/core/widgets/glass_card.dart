import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double blur;
  final double borderRadius;
  final double borderOpacity;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double? width;
  final double? height;
  final Border? customBorder;

  const GlassCard({
    super.key,
    required this.child,
    this.blur = 20.0,
    this.borderRadius = 16.0,
    this.borderOpacity = 0.08,
    this.color,
    this.padding = const EdgeInsets.all(20),
    this.width,
    this.height,
    this.customBorder,
  });

  @override
  Widget build(BuildContext context) {
    // Choose simple solid card color for clean light theme
    final baseColor = color ?? Colors.white;

    final defaultBorder = Border.all(
      color: Colors.black.withOpacity(0.06),
      width: 1.0,
    );

    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: customBorder ?? defaultBorder,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
