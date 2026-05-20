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
  void initState() {
    super.initState();
    // Smooth auto-transition to companion discovery scanner
    Future.delayed(const Duration(milliseconds: 2600), () {
      if (mounted) {
        context.go('/scan');
      }
    });
  }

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
              duration: 1200.ms,
              curve: Curves.elasticOut,
            )
            .then()
            .shimmer(duration: 1000.ms),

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
            .fade(duration: 800.ms)
            .slideY(begin: 0.2, end: 0, curve: Curves.easeOutCubic),

            const SizedBox(height: 6),

            Text(
              "VISION COMPANION",
              style: GoogleFonts.outfit(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
                color: AppTheme.purpleAccent,
              ),
            )
            .animate()
            .fade(delay: 400.ms, duration: 800.ms),
            
            const SizedBox(height: 120),
            
            // Minimalist hardware scanning indicator
            SizedBox(
              width: 140,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: const LinearProgressIndicator(
                  minHeight: 2,
                  backgroundColor: Colors.white10,
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.cyanAccent),
                ),
              ),
            )
            .animate()
            .fade(delay: 800.ms, duration: 600.ms),
          ],
        ),
      ),
    );
  }
}
