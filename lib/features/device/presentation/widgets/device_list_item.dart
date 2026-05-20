import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:heycyan_companion/core/widgets/glass_card.dart';
import 'package:heycyan_companion/features/device/models/glasses_device.dart';

class DeviceListItem extends StatefulWidget {
  final GlassesDevice device;
  final VoidCallback onTap;
  final VoidCallback? onInfoTap;

  const DeviceListItem({
    super.key,
    required this.device,
    required this.onTap,
    this.onInfoTap,
  });

  @override
  State<DeviceListItem> createState() => _DeviceListItemState();
}

class _DeviceListItemState extends State<DeviceListItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hoverController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    
    // Choose battery icon based on charge
    IconData batteryIcon;
    Color batteryColor;
    if (widget.device.batteryLevel >= 80) {
      batteryIcon = Icons.battery_full_rounded;
      batteryColor = primaryColor;
    } else if (widget.device.batteryLevel >= 40) {
      batteryIcon = Icons.battery_3_bar_rounded;
      batteryColor = primaryColor.withOpacity(0.8);
    } else if (widget.device.batteryLevel >= 15) {
      batteryIcon = Icons.battery_1_bar_rounded;
      batteryColor = Colors.orangeAccent;
    } else {
      batteryIcon = Icons.battery_alert_rounded;
      batteryColor = Colors.redAccent;
    }

    final isConnecting = widget.device.connectionStatus == GlassesConnectionStatus.connecting;

    return MouseRegion(
      onEnter: (_) => _hoverController.forward(),
      onExit: (_) => _hoverController.reverse(),
      child: GestureDetector(
        onTapDown: (_) => _hoverController.forward(),
        onTapUp: (_) => _hoverController.reverse(),
        onTapCancel: () => _hoverController.reverse(),
        onTap: widget.onTap,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14.0),
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              borderOpacity: isConnecting ? 0.3 : 0.08,
              customBorder: isConnecting
                  ? Border.all(color: primaryColor.withOpacity(0.4), width: 1.5)
                  : null,
              child: Row(
                children: [
                  // Clean Device Icon representation (no mesh gradients or glowing rings)
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primaryColor.withOpacity(0.06),
                      border: Border.all(
                        color: primaryColor.withOpacity(0.12),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.smart_toy_outlined,
                        color: widget.device.connectionStatus == GlassesConnectionStatus.connected
                            ? primaryColor
                            : theme.colorScheme.secondary,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Device Metadata details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.device.name,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            // Model code
                            Flexible(
                              child: Text(
                                widget.device.modelName,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 12,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Bullet divider
                            Text(
                              "•",
                              style: TextStyle(
                                color: Colors.black26,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Signal strength Label
                            Icon(
                              Icons.wifi_tethering_rounded,
                              size: 13,
                              color: Colors.black38,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.device.signalLabel,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  // Connection metrics / details toggle
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Battery display
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(batteryIcon, color: batteryColor, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            "${widget.device.batteryLevel}%",
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Connected status tag
                      _buildStatusBadge(context),
                    ],
                  ),
                  
                  if (widget.onInfoTap != null) ...[
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: widget.onInfoTap,
                      child: Icon(
                        Icons.info_outline_rounded,
                        color: Colors.black38,
                        size: 20,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ).animate().fade(duration: 400.ms).slideY(begin: 0.1, curve: Curves.easeOutCubic);
  }

  Widget _buildStatusBadge(BuildContext context) {
    final status = widget.device.connectionStatus;
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    switch (status) {
      case GlassesConnectionStatus.connecting:
        return SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
          ),
        );
      case GlassesConnectionStatus.connected:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: primaryColor.withOpacity(0.3), width: 0.8),
          ),
          child: Text(
            "CONNECTED",
            style: GoogleFonts.outfit(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: primaryColor,
              letterSpacing: 0.5,
            ),
          ),
        );
      case GlassesConnectionStatus.failed:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.redAccent.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.redAccent.withOpacity(0.3), width: 0.8),
          ),
          child: const Text(
            "FAILED",
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: Colors.redAccent,
              letterSpacing: 0.5,
            ),
          ),
        );
      default:
        // Render simple signal bar levels (1 to 4 bars)
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(4, (index) {
            final barActive = index < widget.device.signalBars;
            return Container(
              margin: const EdgeInsets.only(left: 2.0),
              width: 3.5,
              height: (index + 1) * 3.5,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(1),
                color: barActive
                    ? theme.colorScheme.secondary
                    : Colors.black12,
              ),
            );
          }),
        );
    }
  }
}
