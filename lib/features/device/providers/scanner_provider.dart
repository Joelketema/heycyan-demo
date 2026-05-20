import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heycyan_companion/features/device/models/glasses_device.dart';
import 'package:heycyan_companion/features/device/providers/glasses_provider.dart';
import 'package:heycyan_companion/features/device/services/glasses_service.dart';

class ScannerState {
  final bool isScanning;
  final List<GlassesDevice> devices;
  final String? errorMessage;

  const ScannerState({
    this.isScanning = false,
    this.devices = const [],
    this.errorMessage,
  });

  ScannerState copyWith({
    bool? isScanning,
    List<GlassesDevice>? devices,
    String? errorMessage,
  }) {
    return ScannerState(
      isScanning: isScanning ?? this.isScanning,
      devices: devices ?? this.devices,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

final scannerProvider =
    StateNotifierProvider<ScannerNotifier, ScannerState>((ref) {
  final primaryService = ref.watch(glassesServiceProvider);
  final fallbackService = ref.watch(mockGlassesServiceProvider);
  return ScannerNotifier(primaryService, fallbackService);
});

class ScannerNotifier extends StateNotifier<ScannerState> {
  final GlassesService _primary;
  final GlassesService _fallback;
  StreamSubscription<List<GlassesDevice>>? _subscription;
  late GlassesService _active;

  ScannerNotifier(this._primary, this._fallback)
      : super(const ScannerState()) {
    _active = _primary;
  }

  void startScan() {
    state = state.copyWith(isScanning: true, devices: [], errorMessage: null);
    _subscription?.cancel();
    _active = _primary;
    _listenTo(_active);
  }

  void _listenTo(GlassesService service) {
    _subscription = service.scanForDevices().listen(
      (discoveredDevices) {
        state = state.copyWith(devices: discoveredDevices);
      },
      onError: (err) {
        final msg = err.toString();
        if (msg.contains('SDK_UNAVAILABLE') && service != _fallback) {
          // Real SDK not available — silently fall back to mock
          _active = _fallback;
          _listenTo(_fallback);
        } else {
          state = state.copyWith(isScanning: false, errorMessage: msg);
        }
      },
    );
  }

  void stopScan() {
    _active.stopScanning();
    _subscription?.cancel();
    _subscription = null;
    state = state.copyWith(isScanning: false);
  }

  @override
  void dispose() {
    stopScan();
    super.dispose();
  }
}
