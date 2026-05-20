import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:heycyan_companion/core/theme/app_theme.dart';
import 'package:heycyan_companion/core/widgets/glass_card.dart';
import 'package:heycyan_companion/core/widgets/premium_button.dart';
import 'package:heycyan_companion/features/device/models/glasses_device.dart';
import 'package:heycyan_companion/features/device/providers/connection_provider.dart';

class DeviceDetailsSheet extends ConsumerWidget {
  final GlassesDevice device;

  const DeviceDetailsSheet({super.key, required this.device});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectionState = ref.watch(connectionProvider);
    final isCurrentlyConnected = connectionState.isConnected && connectionState.connectedDevice?.id == device.id;
    final isConnecting = connectionState.isConnecting && connectionState.connectedDevice?.id == device.id;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F121C).withOpacity(0.95) : Colors.white.withOpacity(0.98),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        border: Border(
          top: BorderSide(
            color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
            width: 1.5,
          ),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle indicator
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Header info
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      device.name,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Model: ${device.modelName}",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.purpleAccent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.purpleAccent.withOpacity(0.3), width: 0.8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.developer_board_rounded, color: AppTheme.purpleAccent, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        device.firmwareVersion,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.purpleAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Hardware Specs
            Text(
              "HARDWARE SPECIFICATIONS",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                fontSize: 11,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
            ),
            const SizedBox(height: 12),
            
            // Grid of physical mock specs
            Row(
              children: [
                Expanded(
                  child: _buildSpecCard(
                    context, 
                    icon: Icons.camera_rounded, 
                    title: "Optics Engine", 
                    value: "CyanLens HD 4K, 12MP",
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSpecCard(
                    context, 
                    icon: Icons.hearing_rounded, 
                    title: "Audio System", 
                    value: "Spatial Bone Conduction",
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildSpecCard(
                    context, 
                    icon: Icons.bluetooth_audio_rounded, 
                    title: "Connectivity", 
                    value: "BLE 5.2 + Wi-Fi 6",
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSpecCard(
                    context, 
                    icon: Icons.flash_on_rounded, 
                    title: "Battery life", 
                    value: "Simulated ${device.batteryLevel}% (~${(device.batteryLevel * 0.08).toStringAsFixed(1)} hrs)",
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Primary control button (Connect / Disconnect / Close)
            if (isCurrentlyConnected) ...[
              PremiumButton(
                text: "DISCONNECT DEVICE",
                color: Colors.redAccent,
                icon: Icons.power_settings_new_rounded,
                onPressed: () {
                  ref.read(connectionProvider.notifier).disconnectDevice();
                  Navigator.pop(context);
                },
              ),
            ] else ...[
              PremiumButton(
                text: isConnecting ? "CONNECTING..." : "ESTABLISH CONNECTION",
                isLoading: isConnecting,
                icon: Icons.bluetooth_connected_rounded,
                onPressed: isConnecting ? null : () async {
                  // Trigger connection
                  Navigator.pop(context);
                  await ref.read(connectionProvider.notifier).connectDevice(device);
                },
              ),
            ],
            const SizedBox(height: 12),
            PremiumButton(
              text: "CLOSE DETAIL PANEL",
              color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06),
              gradient: const LinearGradient(colors: [Colors.transparent, Colors.transparent]),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GlassCard(
      padding: const EdgeInsets.all(12),
      borderRadius: 16,
      borderOpacity: 0.05,
      color: isDark ? const Color(0xFF1B2030).withOpacity(0.4) : const Color(0xFFE8ECF5).withOpacity(0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.purpleAccent, size: 20),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white38 : Colors.black38,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white.withOpacity(0.9) : Colors.black87,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
