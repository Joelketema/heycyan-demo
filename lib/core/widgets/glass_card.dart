import 'dart:ui';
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
    this.borderRadius = 24.0,
    this.borderOpacity = 0.08,
    this.color,
    this.padding = const EdgeInsets.all(20),
    this.width,
    this.height,
    this.customBorder,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Choose high fidelity default glass background colors
    final baseColor = color ?? (isDark 
        ? const Color(0xFF161B2E).withOpacity(0.4) 
        : const Color(0xFFE8ECF5).withOpacity(0.5));

    final defaultBorder = Border.all(
      color: isDark 
          ? Colors.white.withOpacity(borderOpacity) 
          : Colors.black.withOpacity(borderOpacity),
      width: 1.5,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: BorderRadius.circular(borderRadius),
            border: customBorder ?? defaultBorder,
            boxShadow: [
              BoxShadow(
                color: isDark 
                    ? Colors.black.withOpacity(0.2) 
                    : Colors.black.withOpacity(0.04),
                blurRadius: 24,
                spreadRadius: -8,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
