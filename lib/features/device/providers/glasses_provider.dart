import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heycyan_companion/features/device/services/glasses_service.dart';
import 'package:heycyan_companion/features/device/services/mock_glasses_service.dart';
import 'package:heycyan_companion/features/device/services/real_glasses_service.dart';

/// Provides the correct GlassesService implementation:
/// - RealGlassesService on Android when BLE is available + SDK initialises
/// - MockGlassesService everywhere else (iOS, emulator, no BLE hardware)
///
/// The app auto-falls back to mock when no real glasses are detected,
/// so the APK runs end-to-end on any standard Android phone.
final glassesServiceProvider = Provider<GlassesService>((ref) {
  // Non-Android platforms always use mock
  if (!Platform.isAndroid) {
    return MockGlassesService();
  }

  // On Android, attempt real SDK; the RealGlassesService will throw
  // SDK_UNAVAILABLE if BLE is off or the SDK init fails, and individual
  // callers (scanner/connection providers) handle that by falling back.
  //
  // Eagerly return RealGlassesService — it degrades gracefully.
  final service = RealGlassesService();

  ref.onDispose(() {
    service.stopScanning();
  });

  return service;
});

/// Separate fallback provider — always returns the mock.
/// Used as a fallback when RealGlassesService reports SDK_UNAVAILABLE.
final mockGlassesServiceProvider = Provider<GlassesService>((ref) {
  final service = MockGlassesService();
  ref.onDispose(() {
    service.stopScanning();
  });
  return service;
});
