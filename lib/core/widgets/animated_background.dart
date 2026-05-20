import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:heycyan_companion/core/theme/app_theme.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;

  const AnimatedBackground({super.key, required this.child});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Ultra-slow looping animation for ambient background feel
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradients = isDark ? AppTheme.darkMeshGradients : AppTheme.lightMeshGradients;

    return Scaffold(
      body: Stack(
        children: [
          // Base Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradients,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Animated Blobs
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final val = _controller.value * 2 * math.pi;
              return Stack(
                children: [
                  // Cyan Blob (top left orbiting)
                  Positioned(
                    top: -100 + math.sin(val) * 80,
                    left: -100 + math.cos(val) * 80,
                    child: _buildBlob(
                      color: AppTheme.cyanAccent.withOpacity(isDark ? 0.22 : 0.35),
                      size: 350,
                    ),
                  ),
                  // Purple Blob (bottom right orbiting)
                  Positioned(
                    bottom: -150 + math.cos(val + math.pi) * 90,
                    right: -150 + math.sin(val + math.pi) * 90,
                    child: _buildBlob(
                      color: AppTheme.purpleAccent.withOpacity(isDark ? 0.18 : 0.3),
                      size: 400,
                    ),
                  ),
                  // Center Accent Blob (moves slowly left-right)
                  Positioned(
                    top: MediaQuery.of(context).size.height * 0.4 + math.sin(val * 2) * 50,
                    left: MediaQuery.of(context).size.width * 0.1 + math.cos(val) * 60,
                    child: _buildBlob(
                      color: AppTheme.purpleAccent.withOpacity(isDark ? 0.08 : 0.15),
                      size: 300,
                    ),
                  ),
                ],
              );
            },
          ),
          // Noise Overlay or very light dark vignette
          Container(
            color: isDark 
                ? Colors.black.withOpacity(0.15) 
                : Colors.white.withOpacity(0.1),
          ),
          // The Actual Content
          SafeArea(
            child: widget.child,
          ),
        ],
      ),
    );
  }

  Widget _buildBlob({required Color color, required double size}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color,
            color.withOpacity(0.0),
          ],
        ),
      ),
    );
  }
}
