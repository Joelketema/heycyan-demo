import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:heycyan_companion/core/theme/app_theme.dart';
import 'package:heycyan_companion/core/widgets/animated_background.dart';
import 'package:heycyan_companion/core/widgets/glass_card.dart';
import 'package:heycyan_companion/core/widgets/premium_button.dart';
import 'package:heycyan_companion/features/camera/presentation/widgets/glass_shutter_button.dart';
import 'package:heycyan_companion/features/camera/providers/camera_provider.dart';
import 'package:heycyan_companion/features/device/providers/connection_provider.dart';

class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> {
  // Configurable filter options for high-tech aesthetic
  final List<String> _filters = ["RAW", "CYBER-NEON", "INFRARED", "MONO"];
  int _activeFilterIndex = 0;
  bool _shutterFlashActive = false;

  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(connectionProvider);
    final cameraState = ref.watch(cameraProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Check if we are connected; if not, render an empty/error screen pointing back
    if (!connectionState.isConnected) {
      return _buildDisconnectedState(context);
    }

    final activeDevice = connectionState.connectedDevice!;

    // Watch for success state to trigger the shutter flash micro-animation
    ref.listen<CameraState>(cameraProvider, (prev, next) {
      if (prev?.status == CameraCaptureStatus.capturing && next.status == CameraCaptureStatus.success) {
        setState(() {
          _shutterFlashActive = true;
        });
        Future.delayed(const Duration(milliseconds: 150), () {
          if (mounted) {
            setState(() {
              _shutterFlashActive = false;
            });
          }
        });
      }
    });

    return AnimatedBackground(
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 1. Sleek Navigation Header with Connected Battery Indicator
                _buildHeader(context, activeDevice),
                const SizedBox(height: 16),

                // 2. High-Tech Camera Viewfinder
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 0.78, // Perfect mobile viewfinder scale
                    child: GlassCard(
                      padding: EdgeInsets.zero,
                      borderRadius: 28,
                      borderOpacity: 0.15,
                      customBorder: Border.all(color: AppTheme.purpleAccent.withOpacity(0.2), width: 1.5),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Viewfinder backdrop: shows capturing spinner, preview, or static grid
                          _buildViewfinderContent(context, cameraState),

                          // Viewfinder HUD Corner brackets and details
                          _buildHUDOverlay(context, activeDevice),
                          
                          // Simulated Shutter Flash effect (white fade screen)
                          if (_shutterFlashActive)
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(28),
                              ),
                            ).animate().fade(duration: 100.ms, begin: 0.8, end: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 3. Mini-Gallery of previously captured items
                _buildGalleryRow(context, cameraState),
                const SizedBox(height: 20),

                // 4. Shutter Controls and Filters Panel
                Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Filter toggle button
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _activeFilterIndex = (_activeFilterIndex + 1) % _filters.length;
                          });
                        },
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
                            border: Border.all(
                              color: isDark ? Colors.white10 : Colors.black12,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.filter_b_and_w_rounded,
                                color: AppTheme.purpleAccent,
                                size: 18,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _filters[_activeFilterIndex],
                                style: GoogleFonts.outfit(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white70 : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Large Concentric Glass Shutter Button
                      GlassShutterButton(
                        isCapturing: cameraState.isCapturing,
                        onPressed: () {
                          ref.read(cameraProvider.notifier).capturePhoto();
                        },
                      ),

                      // Gallery details list toggle
                      GestureDetector(
                        onTap: () {
                          _showGalleryOverview(context, cameraState);
                        },
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
                            border: Border.all(
                              color: isDark ? Colors.white10 : Colors.black12,
                              width: 1,
                            ),
                          ),
                          child: Icon(
                            Icons.photo_library_rounded,
                            color: AppTheme.cyanAccent,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 5. Slide-in Bottom Image Preview Sheet (when success triggers)
          if (cameraState.status == CameraCaptureStatus.success && cameraState.capturedImage != null)
            _buildCaptureSuccessSheet(context, cameraState.capturedImage!),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, dynamic device) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(top: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back / Scanner link button
          GestureDetector(
            onTap: () {
              // Ensure we stop/clear any active capture state
              ref.read(cameraProvider.notifier).clearCapture();
              context.pop();
            },
            child: Row(
              children: [
                Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: isDark ? Colors.white70 : Colors.black87,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  "Companion setup",
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ],
            ),
          ),

          // Connected device battery badge
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            borderRadius: 12,
            color: AppTheme.cyanAccent.withOpacity(0.06),
            borderOpacity: 0.08,
            child: Row(
              children: [
                Icon(
                  Icons.lens_blur_rounded,
                  color: AppTheme.cyanAccent,
                  size: 15,
                ),
                const SizedBox(width: 6),
                Text(
                  device.name,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisconnectedState(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.camera_enhance_outlined,
                  size: 52,
                  color: AppTheme.purpleAccent.withOpacity(0.8),
                ),
                const SizedBox(height: 20),
                Text(
                  "DISCONNECTED",
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Smart glasses hardware is offline. Please scan and connect to a companion wearable system first.",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 28),
                PremiumButton(
                  text: "CONNECT TO GLASSES",
                  icon: Icons.bluetooth_connected_rounded,
                  onPressed: () {
                    context.go('/scan');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildViewfinderContent(BuildContext context, CameraState cameraState) {
    if (cameraState.isCapturing) {
      return Container(
        color: Colors.black.withOpacity(0.6),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(
                  strokeWidth: 3.0,
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.cyanAccent),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "CAPTURING PHOTO...",
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: AppTheme.cyanAccent,
                ),
              ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1000.ms),
              const SizedBox(height: 4),
              Text(
                "Syncing spatial sensors & focal grids...",
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (cameraState.galleryImages.isNotEmpty) {
      // Viewfinder displays last captured photo as a modern static viewfinder stream
      return Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(28),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Image.network(
            cameraState.galleryImages.first,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                      : null,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.cyanAccent),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return _buildFallbackGrid(context);
            },
          ),
        ),
      );
    }

    return _buildFallbackGrid(context);
  }

  Widget _buildFallbackGrid(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: isDark ? const Color(0xFF0F121C).withOpacity(0.6) : Colors.white.withOpacity(0.4),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.camera_enhance_rounded,
              color: isDark ? Colors.white24 : Colors.black12,
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(
              "SHUTTER VIEWPORT READY",
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: isDark ? Colors.white30 : Colors.black38,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Press shutter button to take a simulated glasses photo",
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white30 : Colors.black38,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHUDOverlay(BuildContext context, dynamic device) {
    final textStyle = GoogleFonts.outfit(
      fontSize: 10,
      fontWeight: FontWeight.bold,
      color: Colors.white70,
      letterSpacing: 1.5,
    );

    return Positioned.fill(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top HUD details
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.redAccent),
                    ).animate(onPlay: (c) => c.repeat()).fade(duration: 1000.ms),
                    const SizedBox(width: 6),
                    Text("LIVE POV • ${_filters[_activeFilterIndex]}", style: textStyle),
                  ],
                ),
                Text("4K • 60 FPS", style: textStyle),
              ],
            ),

            // Center targeting reticle
            Center(
              child: SizedBox(
                width: 60,
                height: 60,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Thin crosshair lines
                    Container(
                      width: 12,
                      height: 1,
                      color: AppTheme.cyanAccent.withOpacity(0.6),
                    ),
                    Container(
                      width: 1,
                      height: 12,
                      color: AppTheme.cyanAccent.withOpacity(0.6),
                    ),
                    
                    // Circular outer HUD
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.cyanAccent.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom HUD details
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("F/2.2 • ISO 100", style: textStyle),
                Row(
                  children: [
                    Icon(Icons.battery_4_bar_rounded, color: AppTheme.cyanAccent, size: 14),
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

  Widget _buildGalleryRow(BuildContext context, CameraState state) {
    if (state.galleryImages.isEmpty) return const SizedBox(height: 52);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "GLASSES ROLL (${state.galleryImages.length})",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            fontSize: 10,
            color: isDark ? Colors.white38 : Colors.black38,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 56,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: state.galleryImages.length,
            itemBuilder: (context, index) {
              final imgUrl = state.galleryImages[index];
              return GestureDetector(
                onTap: () {
                  _showSinglePhotoViewer(context, imgUrl, index + 1, state.galleryImages.length);
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: index == 0 ? AppTheme.cyanAccent : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.5),
                    child: Image.network(
                      imgUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(color: Colors.grey);
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCaptureSuccessSheet(BuildContext context, String imageUrl) {
    return Container(
      color: Colors.black.withOpacity(0.5),
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: GlassCard(
          blur: 30,
          padding: const EdgeInsets.all(20),
          borderRadius: 24,
          borderOpacity: 0.15,
          customBorder: Border.all(color: AppTheme.cyanAccent.withOpacity(0.3), width: 1.5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Photo Thumbnail Header
              Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white24, width: 1),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.cloud_done_rounded, color: AppTheme.cyanAccent, size: 15),
                            const SizedBox(width: 6),
                            Text(
                              "PHOTO SYNCHRONIZED",
                              style: GoogleFonts.outfit(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                                color: AppTheme.cyanAccent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "CyanGlasses_POV_${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}.jpg",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          "Synced successfully from HeyCyan smart glasses storage.",
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Interaction Buttons
              Row(
                children: [
                  Expanded(
                    child: PremiumButton(
                      text: "DISMISS",
                      color: Colors.white.withOpacity(0.06),
                      gradient: const LinearGradient(colors: [Colors.transparent, Colors.transparent]),
                      onPressed: () {
                        ref.read(cameraProvider.notifier).clearCapture();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PremiumButton(
                      text: "SHARE POV",
                      icon: Icons.share_rounded,
                      onPressed: () {
                        ref.read(cameraProvider.notifier).clearCapture();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.transparent,
                            elevation: 0,
                            content: GlassCard(
                              color: AppTheme.purpleAccent.withOpacity(0.2),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                              borderRadius: 16,
                              borderOpacity: 0.25,
                              customBorder: Border.all(color: AppTheme.purpleAccent.withOpacity(0.5), width: 1.5),
                              child: Row(
                                children: [
                                  const Icon(Icons.share_rounded, color: AppTheme.purpleAccent),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      "Link copied to clipboard! Shared to spatial media.",
                                      style: GoogleFonts.outfit(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ).animate().slideY(begin: 0.4, curve: Curves.easeOutCubic),
    );
  }

  void _showSinglePhotoViewer(BuildContext context, String imageUrl, int current, int total) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.85),
      builder: (context) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Image viewport container
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: AspectRatio(
                      aspectRatio: 0.8,
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Label details
                  Text(
                    "Capture $current of $total",
                    style: GoogleFonts.outfit(
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Control bars
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      PremiumButton(
                        width: 140,
                        height: 48,
                        text: "CLOSE VIEW",
                        color: Colors.white10,
                        gradient: const LinearGradient(colors: [Colors.transparent, Colors.transparent]),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                      const SizedBox(width: 12),
                      PremiumButton(
                        width: 140,
                        height: 48,
                        text: "SHARE LINK",
                        icon: Icons.share_rounded,
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Mock share linkage triggered successfully!")),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showGalleryOverview(BuildContext context, CameraState state) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F121C).withOpacity(0.95) : Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(32),
              topRight: Radius.circular(32),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "GLASSES POV GALLERY",
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (state.galleryImages.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  alignment: Alignment.center,
                  child: Text(
                    "No POV images stored on smart glasses. Tap shutter to capture!",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: state.galleryImages.length,
                  itemBuilder: (context, index) {
                    final img = state.galleryImages[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        _showSinglePhotoViewer(context, img, index + 1, state.galleryImages.length);
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(img, fit: BoxFit.cover),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}
