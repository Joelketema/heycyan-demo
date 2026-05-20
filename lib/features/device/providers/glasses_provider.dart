import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heycyan_companion/features/device/services/glasses_service.dart';
import 'package:heycyan_companion/features/device/services/mock_glasses_service.dart';

// Register our Mock Service under the abstract contract
final glassesServiceProvider = Provider<GlassesService>((ref) {
  final service = MockGlassesService();
  // Ensure the service stops background scans when provider is disposed
  ref.onDispose(() {
    service.stopScanning();
  });
  return service;
});
