import 'package:heycyan_companion/features/device/models/glasses_device.dart';

abstract class GlassesService {
  /// Start scanning for nearby HeyCyan Smart Glasses.
  /// Emits updated list of devices as they are discovered.
  Stream<List<GlassesDevice>> scanForDevices();

  /// Stop the active scanning process.
  void stopScanning();

  /// Connect to the designated smart glasses.
  Future<GlassesDevice> connect(GlassesDevice device);

  /// Disconnect the designated smart glasses.
  Future<GlassesDevice> disconnect(GlassesDevice device);

  /// Simulate triggering a high-definition image capture from the smart glasses.
  /// Returns a path or URL of the captured image.
  Future<String> capturePhoto();
}
