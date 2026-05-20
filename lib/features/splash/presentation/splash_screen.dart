import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:heycyan_companion/core/theme/app_theme.dart';
import 'package:heycyan_companion/core/widgets/animated_background.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBackground(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Glowing Hardware Aperture Logo
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.accentGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.cyanAccent.withOpacity(0.35),
                    blurRadius: 40,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.darkBg,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.blur_on_rounded,
                      color: AppTheme.cyanAccent,
                      size: 44,
                    ),
                  ),
                ),
              ),
            )
            .animate()
            .scale(
              begin: const Offset(0.7, 0.7),
              end: const Offset(1.0, 1.0),
              duration: 1000.ms,
              curve: Curves.elasticOut,
            ),

            const SizedBox(height: 32),

            // Expanding Minimal Branding Text
            Text(
              "HEYCYAN",
              style: GoogleFonts.outfit(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 8,
              ),
            )
            .animate()
            .fade(duration: 700.ms)
            .slideY(begin: 0.2, end: 0, curve: Curves.easeOutCubic),

            const SizedBox(height: 6),

            Text(
              "SMART GLASSES",
              style: GoogleFonts.outfit(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
                color: AppTheme.purpleAccent,
              ),
            )
            .animate()
            .fade(delay: 300.ms, duration: 700.ms),

            const SizedBox(height: 80),

            // Single CONNECT button — as required by the task
            _ConnectButton(
              onPressed: () => context.go('/scan'),
            )
            .animate()
            .fade(delay: 600.ms, duration: 600.ms)
            .slideY(begin: 0.3, end: 0, curve: Curves.easeOutCubic),
          ],
        ),
      ),
    );
  }
}

class _ConnectButton extends StatefulWidget {
  final VoidCallback onPressed;
  const _ConnectButton({required this.onPressed});

  @override
  State<_ConnectButton> createState() => _ConnectButtonState();
}

class _ConnectButtonState extends State<_ConnectButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onPressed,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                colors: [AppTheme.cyanAccent, Color(0xFF006F80)],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.cyanAccent.withOpacity(
                    0.25 + 0.2 * _pulseController.value,
                  ),
                  blurRadius: 30 + 20 * _pulseController.value,
                  spreadRadius: 4 + 4 * _pulseController.value,
                ),
              ],
            ),
            child: child,
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.bluetooth_searching_rounded,
              color: Colors.white,
              size: 36,
            ),
            const SizedBox(height: 8),
            Text(
              "CONNECT",
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
