import 'package:heycyan_companion/features/device/models/glasses_device.dart';

/// GlassClient interface wrapping the HeyCyan SDK calls.
abstract class GlassClient {
  /// Start scanning for nearby HeyCyan Smart Glasses.
  /// Emits updated list of devices as they are discovered.
  Stream<List<GlassesDevice>> scan();

  /// Stop the active scanning process.
  void stopScan();

  /// Connect to the designated smart glasses.
  Future<GlassesDevice> connect(GlassesDevice device);

  /// Disconnect the designated smart glasses.
  Future<GlassesDevice> disconnect(GlassesDevice device);

  /// Trigger a photo capture from the smart glasses.
  /// Returns a path or URL of the captured image.
  Future<String> takePicture();
}
