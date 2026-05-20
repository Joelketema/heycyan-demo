import 'dart:async';
import 'package:flutter/services.dart';
import 'package:heycyan_companion/features/device/models/glasses_device.dart';
import 'package:heycyan_companion/features/device/services/glasses_service.dart';

/// RealGlassesService — calls the actual HeyCyan glasses SDK via MethodChannel.
///
/// The native bridge is GlassesPlugin.kt which wraps glasses_sdk_20250723_v01.aar
/// (from https://github.com/FerSaiyan/Alternative-HeyCyan-App-and-SDK).
///
/// If any SDK call throws a PlatformException with code "SDK_UNAVAILABLE",
/// the GlassesProvider will automatically fall back to MockGlassesService.
class RealGlassesService implements GlassesService {
  static const _channel = MethodChannel('heycyan/glasses');

  // Scan stream controller
  StreamController<List<GlassesDevice>>? _scanController;
  bool _isScanning = false;


  // ------------------------------------------------------------------
  // Static helper — check if the real SDK is usable on this device
  // ------------------------------------------------------------------
  static Future<bool> isAvailable() async {
    try {
      final result = await _channel.invokeMethod<bool>('checkBleAvailable');
      return result == true;
    } on PlatformException {
      return false;
    }
  }

  // ------------------------------------------------------------------
  // scanForDevices — triggers SDK BLE scan; returns mock-shaped stream
  //
  // The SDK's callback-based scan is bridged by polling the native layer.
  // Without real hardware the native call throws SDK_UNAVAILABLE,
  // and the GlassesProvider catches that to swap in the mock.
  // ------------------------------------------------------------------
  @override
  Stream<List<GlassesDevice>> scanForDevices() {
    _scanController = StreamController<List<GlassesDevice>>.broadcast();
    _isScanning = true;

    _startNativeScan();

    return _scanController!.stream;
  }

  Future<void> _startNativeScan() async {
    try {
      await _channel.invokeMethod('scan');
      // The real SDK is async-callback based; in a full implementation we'd
      // set up an EventChannel for discovered peripherals.
      // For this demo, we emit an empty list and let the native callbacks
      // populate once connected to real hardware.
      if (_isScanning && !(_scanController?.isClosed ?? true)) {
        _scanController?.add([]);
      }
    } on PlatformException catch (e) {
      _scanController?.addError(
        Exception('${e.code}: ${e.message}'),
      );
    }
  }

  @override
  void stopScanning() {
    _isScanning = false;
    _channel.invokeMethod('stopScan').catchError((_) {});
    _scanController?.close();
    _scanController = null;
  }

  // ------------------------------------------------------------------
  // connect
  // ------------------------------------------------------------------
  @override
  Future<GlassesDevice> connect(GlassesDevice device) async {
    try {
      await _channel.invokeMethod('connect', {'deviceId': device.id});
      return device.copyWith(
        connectionStatus: GlassesConnectionStatus.connected,
      );
    } on PlatformException catch (e) {
      // Include the code so callers can detect SDK_UNAVAILABLE / CONNECT_FAILED
      throw Exception('${e.code}: ${e.message}');
    }
  }

  // ------------------------------------------------------------------
  // disconnect
  // ------------------------------------------------------------------
  @override
  Future<GlassesDevice> disconnect(GlassesDevice device) async {
    try {
      await _channel.invokeMethod('disconnect');
    } on PlatformException {
      // Ignore disconnect errors — always clear local state
    }
    return device.copyWith(connectionStatus: GlassesConnectionStatus.disconnected);
  }

  // ------------------------------------------------------------------
  // capturePhoto — triggers QCOperatorDeviceModePhoto on the SDK
  // Returns a local file path from the SDK, or throws on failure.
  // ------------------------------------------------------------------
  @override
  Future<String> capturePhoto() async {
    try {
      final result = await _channel.invokeMethod<String>('takePhoto');
      // SDK returns a local file path when hardware is present.
      // Fall back to bundled asset if the SDK returns null (no hardware).
      return result ?? 'assets/images/sample_pov.jpg';
    } on PlatformException catch (e) {
      throw Exception('${e.code}: ${e.message}');
    }
  }
}
