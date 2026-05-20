import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:heycyan_companion/core/widgets/animated_background.dart';
import 'package:heycyan_companion/core/widgets/glass_card.dart';
import 'package:heycyan_companion/core/widgets/premium_button.dart';
import 'package:heycyan_companion/features/camera/presentation/widgets/glass_shutter_button.dart';
import 'package:heycyan_companion/features/camera/providers/camera_provider.dart';
import 'package:heycyan_companion/features/device/providers/connection_provider.dart';

class CameraScreen extends ConsumerWidget {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectionState = ref.watch(connectionProvider);
    final cameraState = ref.watch(cameraProvider);
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    // Guard: no device connected
    if (!connectionState.isConnected) {
      return _buildDisconnectedState(context);
    }

    final activeDevice = connectionState.connectedDevice!;

    // Navigate to full-screen viewer when a photo is captured
    ref.listen<CameraState>(cameraProvider, (prev, next) {
      if (prev?.status == CameraCaptureStatus.capturing &&
          next.status == CameraCaptureStatus.success &&
          next.capturedImage != null) {
        context.push('/photo', extra: next.capturedImage!);
      }
    });

    return AnimatedBackground(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Header — device name + back
            _buildHeader(context, ref, activeDevice),
            const SizedBox(height: 16),

            // Connected status banner
            _buildConnectedBanner(context, activeDevice.name),
            const SizedBox(height: 20),

            // Viewfinder
            Expanded(
              child: AspectRatio(
                aspectRatio: 0.78,
                child: GlassCard(
                  padding: EdgeInsets.zero,
                  borderRadius: 28,
                  borderOpacity: 0.15,
                  customBorder: Border.all(
                    color: primaryColor.withOpacity(0.2),
                    width: 1.5,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      _buildViewfinderContent(context, cameraState),
                      _buildHUDOverlay(context, activeDevice),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Take Picture shutter button
            Padding(
              padding: const EdgeInsets.only(bottom: 36.0),
              child: Column(
                children: [
                  GlassShutterButton(
                    isCapturing: cameraState.isCapturing,
                    onPressed: () {
                      ref.read(cameraProvider.notifier).capturePhoto();
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    cameraState.isCapturing
                        ? "CAPTURING..."
                        : "TAP TO TAKE PICTURE",
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      color: cameraState.isCapturing
                          ? primaryColor
                          : Colors.black38,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, dynamic device) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.only(top: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              ref.read(cameraProvider.notifier).clearCapture();
              context.pop();
            },
            child: Row(
              children: [
                Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: theme.colorScheme.secondary,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  "Devices",
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            borderRadius: 12,
            color: primaryColor.withOpacity(0.06),
            borderOpacity: 0.08,
            child: Row(
              children: [
                Icon(Icons.lens_blur_rounded,
                    color: primaryColor, size: 15),
                const SizedBox(width: 6),
                Text(
                  device.name,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectedBanner(BuildContext context, String deviceName) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      borderRadius: 16,
      color: primaryColor.withOpacity(0.08),
      borderOpacity: 0.15,
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: primaryColor,
            ),
          ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1200.ms),
          const SizedBox(width: 12),
          Text(
            "Connected to $deviceName",
            style: GoogleFonts.outfit(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewfinderContent(BuildContext context, CameraState state) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    if (state.isCapturing) {
      return Container(
        color: Colors.black.withOpacity(0.6),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(
                  strokeWidth: 3.0,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(primaryColor),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "CAPTURING PHOTO...",
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: primaryColor,
                ),
              ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1000.ms),
            ],
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.black.withOpacity(0.02),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.camera_enhance_rounded,
              color: Colors.black12,
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(
              "VIEWFINDER READY",
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: Colors.black38,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Press the shutter to take a photo",
              style: TextStyle(
                fontSize: 12,
                color: Colors.black38,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHUDOverlay(BuildContext context, dynamic device) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    final textStyle = GoogleFonts.outfit(
      fontSize: 10,
      fontWeight: FontWeight.bold,
      color: theme.colorScheme.secondary.withOpacity(0.7),
      letterSpacing: 1.5,
    );

    return Positioned.fill(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top HUD row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle, color: primaryColor),
                    ).animate(onPlay: (c) => c.repeat()).fade(duration: 1000.ms),
                    const SizedBox(width: 6),
                    Text("LIVE POV", style: textStyle),
                  ],
                ),
                Text("4K • 60 FPS", style: textStyle),
              ],
            ),
            // Crosshair
            SizedBox(
              width: 60,
              height: 60,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                      width: 12, height: 1,
                      color: primaryColor.withOpacity(0.6)),
                  Container(
                      width: 1, height: 12,
                      color: primaryColor.withOpacity(0.6)),
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: primaryColor.withOpacity(0.2), width: 1),
                    ),
                  ),
                ],
              ),
            ),
            // Bottom HUD row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("F/2.2 • ISO 100", style: textStyle),
                Row(
                  children: [
                    Icon(Icons.battery_4_bar_rounded,
                        color: primaryColor, size: 14),
                    const SizedBox(width: 4),
                    Text("${device.batteryLevel}% BATT", style: textStyle),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDisconnectedState(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.camera_enhance_outlined,
                    size: 52,
                    color: primaryColor),
                const SizedBox(height: 20),
                Text(
                  "DISCONNECTED",
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: theme.colorScheme.secondary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Please scan and connect to glasses first.",
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 28),
                PremiumButton(
                  text: "CONNECT TO GLASSES",
                  icon: Icons.bluetooth_connected_rounded,
                  onPressed: () => context.go('/scan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
