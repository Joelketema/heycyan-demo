import 'package:flutter/material.dart';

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
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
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
              // Outer Shutter border ring (No glows)
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDisabled 
                        ? Colors.black12 
                        : primaryColor.withOpacity(0.5),
                    width: 4,
                  ),
                ),
              ),
              
              // Scanning / capturing loading overlay (Outer rotating track)
              if (widget.isCapturing)
                SizedBox(
                  width: 80,
                  height: 80,
                  child: CircularProgressIndicator(
                    strokeWidth: 4,
                    valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                  ),
                ),
                
              // Inner concentric capture pad (no gradients, solid red)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: widget.isCapturing ? 40 : 64,
                height: widget.isCapturing ? 40 : 64,
                decoration: BoxDecoration(
                  shape: widget.isCapturing ? BoxShape.rectangle : BoxShape.circle,
                  borderRadius: widget.isCapturing ? BorderRadius.circular(10) : null,
                  color: isDisabled
                      ? Colors.black12
                      : primaryColor,
                  // Solid red look, no neon shadows or linear gradients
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
