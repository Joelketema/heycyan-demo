import 'dart:async';
import 'dart:math';
import 'package:heycyan_companion/features/device/models/glasses_device.dart';
import 'package:heycyan_companion/features/device/services/glass_client.dart';

/// MockGlassClient — simulates HeyCyan smart glasses behavior for hardware-less testing.
class MockGlassClient implements GlassClient {
  final List<GlassesDevice> _mockDatabase = [
    const GlassesDevice(
      id: "CYAN_SPECTACLE_ALPHA",
      name: "Cyan Spectacles Alpha",
      rssi: -52,
      batteryLevel: 88,
      connectionStatus: GlassesConnectionStatus.disconnected,
      modelName: "Horizon Alpha (HA-1)",
      firmwareVersion: "v1.2.0",
    ),
    const GlassesDevice(
      id: "HEYCYAN_AURA_V2",
      name: "Cyan Aura V2",
      rssi: -71,
      batteryLevel: 62,
      connectionStatus: GlassesConnectionStatus.disconnected,
      modelName: "Aura Premium (AP-2)",
      firmwareVersion: "v2.0.4",
    ),
    const GlassesDevice(
      id: "NEON_HORIZON_PROTO",
      name: "Neon Horizon Proto",
      rssi: -87,
      batteryLevel: 41,
      connectionStatus: GlassesConnectionStatus.disconnected,
      modelName: "Horizon Proto (HP-X)",
      firmwareVersion: "v0.9-Beta",
    ),
  ];

  // Primary image: bundled asset (works offline / on any phone)
  // Fallbacks: Unsplash POV photos for variety when network available
  final List<String> _povMockImages = [
    "assets/images/sample_pov.jpg",   // Bundled — always works
    "https://images.unsplash.com/photo-1509198397868-475647b2a1e5?q=80&w=1000&auto=format&fit=crop",
    "https://images.unsplash.com/photo-1506157786151-b8491531f063?q=80&w=1000&auto=format&fit=crop",
    "https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?q=80&w=1000&auto=format&fit=crop",
  ];

  int _imagePointer = 0;
  bool _isScanning = false;
  StreamController<List<GlassesDevice>>? _scanController;
  Timer? _scanTimer;

  // Track failed attempts for "NEON_HORIZON_PROTO" to support retry flow
  final Map<String, int> _connectionAttempts = {};

  @override
  Stream<List<GlassesDevice>> scan() {
    _stopActiveTimers();
    _isScanning = true;
    _scanController = StreamController<List<GlassesDevice>>.broadcast();

    final discovered = <GlassesDevice>[];
    int step = 0;

    // Simulate standard BT scanning with dynamic discovery steps
    _scanTimer = Timer.periodic(const Duration(milliseconds: 1000), (timer) {
      if (!_isScanning || _scanController == null || _scanController!.isClosed) {
        timer.cancel();
        return;
      }

      if (step < _mockDatabase.length) {
        discovered.add(_mockDatabase[step]);
        _scanController!.add(List.from(discovered));
        step++;
      } else {
        // Keep updating RSSI slightly to show active life
        final rng = Random();
        for (var i = 0; i < discovered.length; i++) {
          final oldDevice = discovered[i];
          if (oldDevice.connectionStatus == GlassesConnectionStatus.disconnected) {
            // Jitter RSSI between -3 and +3
            final jitter = rng.nextInt(7) - 3;
            discovered[i] = oldDevice.copyWith(
              rssi: (oldDevice.rssi + jitter).clamp(-95, -30),
            );
          }
        }
        _scanController!.add(List.from(discovered));
      }
    });

    return _scanController!.stream;
  }

  @override
  void stopScan() {
    _isScanning = false;
    _stopActiveTimers();
    _scanController?.close();
  }

  @override
  Future<GlassesDevice> connect(GlassesDevice device) async {
    // 1. Simulate handshaking latency
    await Future.delayed(const Duration(milliseconds: 2000));

    // 2. Custom device connection policies
    if (device.id == "NEON_HORIZON_PROTO") {
      final attempts = _connectionAttempts[device.id] ?? 0;
      if (attempts < 1) {
        // Fail the first time to let the user exercise the retry flow
        _connectionAttempts[device.id] = attempts + 1;
        throw TimeoutException("Bluetooth handshake timed out. High electromagnetic noise detected.");
      }
    }

    // Success
    return device.copyWith(
      connectionStatus: GlassesConnectionStatus.connected,
    );
  }

  @override
  Future<GlassesDevice> disconnect(GlassesDevice device) async {
    // Simulate disconnection delay
    await Future.delayed(const Duration(milliseconds: 1000));
    return device.copyWith(
      connectionStatus: GlassesConnectionStatus.disconnected,
    );
  }

  @override
  Future<String> takePicture() async {
    // 1. Mock physical smart glasses image processing and sync transmission latency
    await Future.delayed(const Duration(milliseconds: 1800));

    // 2. Select next image in index
    final imageUrl = _povMockImages[_imagePointer];
    _imagePointer = (_imagePointer + 1) % _povMockImages.length;

    return imageUrl;
  }

  void _stopActiveTimers() {
    _scanTimer?.cancel();
    _scanTimer = null;
  }
}
