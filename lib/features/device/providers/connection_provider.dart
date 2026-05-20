import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heycyan_companion/features/device/models/glasses_device.dart';
import 'package:heycyan_companion/features/device/providers/glasses_provider.dart';
import 'package:heycyan_companion/features/device/services/glasses_service.dart';

class GlassesConnectionState {
  final GlassesDevice? connectedDevice;
  final GlassesConnectionStatus status;
  final String? errorMessage;

  const GlassesConnectionState({
    this.connectedDevice,
    this.status = GlassesConnectionStatus.disconnected,
    this.errorMessage,
  });

  bool get isConnected => status == GlassesConnectionStatus.connected && connectedDevice != null;
  bool get isConnecting => status == GlassesConnectionStatus.connecting;
  bool get isFailed => status == GlassesConnectionStatus.failed;

  GlassesConnectionState copyWith({
    GlassesDevice? connectedDevice,
    GlassesConnectionStatus? status,
    String? errorMessage,
    bool clearDevice = false,
  }) {
    return GlassesConnectionState(
      connectedDevice: clearDevice ? null : (connectedDevice ?? this.connectedDevice),
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}

final connectionProvider = StateNotifierProvider<ConnectionNotifier, GlassesConnectionState>((ref) {
  final glassesService = ref.watch(glassesServiceProvider);
  return ConnectionNotifier(glassesService);
});

class ConnectionNotifier extends StateNotifier<GlassesConnectionState> {
  final GlassesService _glassesService;

  ConnectionNotifier(this._glassesService) : super(const GlassesConnectionState());

  Future<void> connectDevice(GlassesDevice device) async {
    state = state.copyWith(
      status: GlassesConnectionStatus.connecting,
      connectedDevice: device.copyWith(connectionStatus: GlassesConnectionStatus.connecting),
      errorMessage: null,
    );

    try {
      final updatedDevice = await _glassesService.connect(device);
      state = state.copyWith(
        status: GlassesConnectionStatus.connected,
        connectedDevice: updatedDevice,
      );
    } catch (e) {
      state = state.copyWith(
        status: GlassesConnectionStatus.failed,
        connectedDevice: device.copyWith(connectionStatus: GlassesConnectionStatus.failed),
        errorMessage: e.toString().replaceFirst("TimeoutException: ", ""),
      );
    }
  }

  Future<void> disconnectDevice() async {
    final currentDevice = state.connectedDevice;
    if (currentDevice == null) return;

    state = state.copyWith(
      status: GlassesConnectionStatus.disconnecting,
      connectedDevice: currentDevice.copyWith(connectionStatus: GlassesConnectionStatus.disconnecting),
    );

    try {
      await _glassesService.disconnect(currentDevice);
      state = const GlassesConnectionState();
    } catch (e) {
      // Force disconnect on local failure
      state = const GlassesConnectionState();
    }
  }

  void clearError() {
    state = state.copyWith(
      status: GlassesConnectionStatus.disconnected,
      clearDevice: true,
    );
  }
}
