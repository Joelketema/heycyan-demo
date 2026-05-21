import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heycyan_companion/features/device/services/glass_client.dart';
import 'package:heycyan_companion/features/device/services/mock_glass_client.dart';
import 'package:heycyan_companion/features/device/services/real_glass_client.dart';

/// Provides the correct GlassClient implementation:
/// - RealGlassClient on Android when BLE is available + SDK initialises
/// - MockGlassClient everywhere else (iOS, emulator, no BLE hardware)
///
/// The app auto-falls back to mock when no real glasses are detected,
/// so the APK runs end-to-end on any standard Android phone.
final glassClientProvider = Provider<GlassClient>((ref) {
  // Non-Android platforms always use mock
  if (!Platform.isAndroid) {
    return MockGlassClient();
  }

  // On Android, attempt real SDK; the RealGlassClient will throw
  // SDK_UNAVAILABLE if BLE is off or the SDK init fails, and individual
  // callers (scanner/connection providers) handle that by falling back.
  //
  // Eagerly return RealGlassClient — it degrades gracefully.
  final service = RealGlassClient();

  ref.onDispose(() {
    service.stopScan();
  });

  return service;
});

/// Separate fallback provider — always returns the mock.
/// Used as a fallback when RealGlassClient reports SDK_UNAVAILABLE.
final mockGlassClientProvider = Provider<GlassClient>((ref) {
  final service = MockGlassClient();
  ref.onDispose(() {
    service.stopScan();
  });
  return service;
});
