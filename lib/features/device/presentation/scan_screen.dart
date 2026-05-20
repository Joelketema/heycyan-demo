import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:heycyan_companion/core/theme/app_theme.dart';
import 'package:heycyan_companion/core/theme/theme_provider.dart';
import 'package:heycyan_companion/core/widgets/animated_background.dart';
import 'package:heycyan_companion/core/widgets/glass_card.dart';
import 'package:heycyan_companion/core/widgets/premium_button.dart';
import 'package:heycyan_companion/features/device/models/glasses_device.dart';
import 'package:heycyan_companion/features/device/presentation/device_details_sheet.dart';
import 'package:heycyan_companion/features/device/presentation/widgets/device_list_item.dart';
import 'package:heycyan_companion/features/device/presentation/widgets/radar_scanner.dart';
import 'package:heycyan_companion/features/device/providers/connection_provider.dart';
import 'package:heycyan_companion/features/device/providers/scanner_provider.dart';

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  @override
  void initState() {
    super.initState();
    // Auto-trigger scanning on enter to make the flow fluid
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(scannerProvider.notifier).startScan();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scannerState = ref.watch(scannerProvider);
    final connectionState = ref.watch(connectionProvider);

    // Watch connection success to auto-navigate
    _listenToConnectionChanges();

    return AnimatedBackground(
      child: Stack(
        children: [
          // Background layout scroll/view
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 1. Futuristic Header with Brand and Theme Toggle
                _buildHeader(context),
                const SizedBox(height: 20),

                // 2. Active connection status ribbon
                _buildConnectionRibbon(context, connectionState),
                const SizedBox(height: 30),

                // 3. Scanner area containing Sonar Radar & Discoveries
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        if (scannerState.devices.isEmpty && scannerState.isScanning) ...[
                          const SizedBox(height: 40),
                          RadarScanner(isScanning: scannerState.isScanning),
                          const SizedBox(height: 30),
                          Text(
                            "SCANNING CYBER-NETWORKS...",
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 3,
                              color: AppTheme.cyanAccent,
                            ),
                          ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1500.ms),
                          const SizedBox(height: 8),
                          Text(
                            "Searching for nearby HeyCyan hardware. Make sure Bluetooth is enabled.",
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 60),
                        ] else if (scannerState.devices.isEmpty && !scannerState.isScanning) ...[
                          const SizedBox(height: 60),
                          Icon(
                            Icons.bluetooth_disabled_rounded,
                            size: 64,
                            color: isDark ? Colors.white30 : Colors.black26,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            "SCANNING IS OFFLINE",
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Tap the button below to seek and pairing companion glasses.",
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 80),
                        ] else ...[
                          // Display a minimized neat sonar sweep radar on top of the list
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              RadarScanner(isScanning: scannerState.isScanning),
                              const SizedBox(width: 24),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "HARDWARE FOUND",
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 2,
                                        fontSize: 11,
                                        color: AppTheme.cyanAccent,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      "Discovered ${scannerState.devices.length} dynamic smart wearable systems nearby.",
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ).animate().fade().scale(duration: 300.ms),
                          const SizedBox(height: 32),

                          // List of devices discovered
                          Text(
                            "SELECT COMPANION DEVICE TO LINK",
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                              fontSize: 10,
                              color: isDark ? Colors.white38 : Colors.black38,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: scannerState.devices.length,
                            itemBuilder: (context, index) {
                              final device = scannerState.devices[index];
                              return DeviceListItem(
                                device: device,
                                onTap: () {
                                  _connectToDevice(device);
                                },
                                onInfoTap: () {
                                  _showDeviceDetails(device);
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                        ],
                      ],
                    ),
                  ),
                ),

                // 4. Bottom Control Bar (Scan Toggle / Go to camera if connected)
                Padding(
                  padding: const EdgeInsets.only(bottom: 24.0, top: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: PremiumButton(
                          text: scannerState.isScanning ? "TERMINATE SCAN" : "START HARDWARE SCAN",
                          icon: scannerState.isScanning ? Icons.stop_rounded : Icons.radar_rounded,
                          color: scannerState.isScanning ? Colors.redAccent.withOpacity(0.8) : null,
                          onPressed: () {
                            if (scannerState.isScanning) {
                              ref.read(scannerProvider.notifier).stopScan();
                            } else {
                              ref.read(scannerProvider.notifier).startScan();
                            }
                          },
                        ),
                      ),
                      if (connectionState.isConnected) ...[
                        const SizedBox(width: 12),
                        Container(
                          height: 56,
                          width: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppTheme.accentGradient,
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.purpleAccent.withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.photo_camera_rounded, color: Colors.white),
                            onPressed: () {
                              context.push('/camera');
                            },
                          ),
                        ).animate().scale(curve: Curves.elasticOut),
                      ]
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 5. Asynchronous Connecting Overlay Loader
          if (connectionState.isConnecting)
            _buildConnectingOverlay(context, connectionState.connectedDevice),

          // 6. Asynchronous Connection Failed / Retry Overlay
          if (connectionState.isFailed)
            _buildFailedOverlay(context, connectionState),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Padding(
      padding: const EdgeInsets.only(top: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.accentGradient,
                ),
                child: const Center(
                  child: Icon(
                    Icons.blur_on_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "HEYCYAN",
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  Text(
                    "COMPANION APP",
                    style: GoogleFonts.outfit(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: AppTheme.purpleAccent,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          // Theme Switch Toggle
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionRibbon(BuildContext context, GlassesConnectionState connection) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    if (connection.isConnected) {
      return GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        borderRadius: 16,
        color: AppTheme.cyanAccent.withOpacity(0.08),
        borderOpacity: 0.15,
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.cyanAccent,
              ),
            ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1000.ms),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Linked: ${connection.connectedDevice?.name}",
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.cyanAccent,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                context.push('/camera');
              },
              child: Row(
                children: [
                  Text(
                    "Open Camera",
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 12),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      return GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        borderRadius: 16,
        color: isDark ? Colors.white.withOpacity(0.02) : Colors.black.withOpacity(0.02),
        borderOpacity: 0.04,
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? Colors.white30 : Colors.black26,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              "Status: Ready to link hardware",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildConnectingOverlay(BuildContext context, GlassesDevice? device) {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: GlassCard(
            blur: 30,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 50,
                  height: 50,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.cyanAccent),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  "ESTABLISHING COMPANION LINK",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Configuring secure BLE sockets & authenticating credentials on ${device?.name ?? ' wearable hardware'}...",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFailedOverlay(BuildContext context, GlassesConnectionState connection) {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: GlassCard(
            blur: 30,
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.12),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.redAccent.withOpacity(0.3), width: 1.5),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.error_outline_rounded,
                      color: Colors.redAccent,
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "LINK FAILURE DETECTED",
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  connection.errorMessage ?? "An unexpected communication fault occurred during synchronization.",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: PremiumButton(
                        text: "CANCEL",
                        color: Colors.white.withOpacity(0.06),
                        gradient: const LinearGradient(colors: [Colors.transparent, Colors.transparent]),
                        onPressed: () {
                          ref.read(connectionProvider.notifier).clearError();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PremiumButton(
                        text: "RETRY LINK",
                        onPressed: () {
                          final device = connection.connectedDevice;
                          if (device != null) {
                            _connectToDevice(device);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _connectToDevice(GlassesDevice device) {
    ref.read(scannerProvider.notifier).stopScan();
    ref.read(connectionProvider.notifier).connectDevice(device);
  }

  void _showDeviceDetails(GlassesDevice device) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DeviceDetailsSheet(device: device),
    );
  }

  void _listenToConnectionChanges() {
    ref.listen<GlassesConnectionState>(connectionProvider, (prev, next) {
      if (next.status == GlassesConnectionStatus.connected) {
        // Show success animation/feedback
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            content: GlassCard(
              color: AppTheme.cyanAccent.withOpacity(0.2),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              borderRadius: 16,
              borderOpacity: 0.25,
              customBorder: Border.all(color: AppTheme.cyanAccent.withOpacity(0.5), width: 1.5),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline_rounded, color: AppTheme.cyanAccent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Companion Link Configured Successfully!",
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
            duration: const Duration(milliseconds: 1800),
          ),
        );
        
        // Auto-navigate to camera screen
        Future.delayed(const Duration(milliseconds: 2000), () {
          if (mounted) {
            context.push('/camera');
          }
        });
      }
    });
  }
}
