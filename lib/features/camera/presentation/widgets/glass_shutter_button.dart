import 'package:flutter/material.dart';
import 'package:heycyan_companion/core/theme/app_theme.dart';

class GlassShutterButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final bool isCapturing;
  final double size;

  const GlassShutterButton({
    super.key,
    required this.onPressed,
    required this.isCapturing,
    this.size = 84.0,
  });

  @override
  State<GlassShutterButton> createState() => _GlassShutterButtonState();
}

class _GlassShutterButtonState extends State<GlassShutterButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.onPressed != null && !widget.isCapturing) {
      _pressController.forward();
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (widget.onPressed != null && !widget.isCapturing) {
      _pressController.reverse();
    }
  }

  void _onTapCancel() {
    _pressController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDisabled = widget.onPressed == null || widget.isCapturing;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.isCapturing ? null : widget.onPressed,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer Shutter border glowing ring
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDisabled 
                        ? (isDark ? Colors.white24 : Colors.black12) 
                        : AppTheme.cyanAccent.withOpacity(0.5),
                    width: 4,
                  ),
                ),
              ),
              
              // Scanning / capturing loading overlay (Outer rotating track)
              if (widget.isCapturing)
                const SizedBox(
                  width: 80,
                  height: 80,
                  child: CircularProgressIndicator(
                    strokeWidth: 4,
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.cyanAccent),
                  ),
                ),
                
              // Inner concentric capture pad
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: widget.isCapturing ? 40 : 64,
                height: widget.isCapturing ? 40 : 64,
                decoration: BoxDecoration(
                  shape: widget.isCapturing ? BoxShape.rectangle : BoxShape.circle,
                  borderRadius: widget.isCapturing ? BorderRadius.circular(10) : null,
                  gradient: isDisabled
                      ? null
                      : AppTheme.accentGradient,
                  color: isDisabled
                      ? (isDark ? Colors.white30 : Colors.black12)
                      : null,
                  boxShadow: isDisabled
                      ? []
                      : [
                          BoxShadow(
                            color: AppTheme.cyanAccent.withOpacity(0.3),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ],
                ),
                child: Center(
                  child: widget.isCapturing
                      ? const SizedBox()
                      : const Icon(
                          Icons.camera_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
