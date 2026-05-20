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

final scannerProvider = StateNotifierProvider<ScannerNotifier, ScannerState>((ref) {
  final glassesService = ref.watch(glassesServiceProvider);
  return ScannerNotifier(glassesService);
});

class ScannerNotifier extends StateNotifier<ScannerState> {
  final GlassesService _glassesService;
  StreamSubscription<List<GlassesDevice>>? _subscription;

  ScannerNotifier(this._glassesService) : super(const ScannerState());

  void startScan() {
    state = state.copyWith(
      isScanning: true,
      devices: [],
      errorMessage: null,
    );

    _subscription?.cancel();
    _subscription = _glassesService.scanForDevices().listen(
      (discoveredDevices) {
        state = state.copyWith(
          devices: discoveredDevices,
        );
      },
      onError: (err) {
        state = state.copyWith(
          isScanning: false,
          errorMessage: err.toString(),
        );
      },
    );
  }

  void stopScan() {
    _glassesService.stopScanning();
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
