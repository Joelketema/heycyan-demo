enum GlassesConnectionStatus {
  disconnected,
  connecting,
  connected,
  disconnecting,
  failed,
}

class GlassesDevice {
  final String id;
  final String name;
  final int rssi; // Signal strength in dBm (e.g., -40 to -100)
  final int batteryLevel; // Battery percentage (0 to 100)
  final GlassesConnectionStatus connectionStatus;
  final String modelName;
  final String firmwareVersion;

  const GlassesDevice({
    required this.id,
    required this.name,
    required this.rssi,
    required this.batteryLevel,
    required this.connectionStatus,
    this.modelName = "Cyan Horizon X1",
    this.firmwareVersion = "v2.4.1",
  });

  // Helper to categorize signal strength
  int get signalBars {
    if (rssi >= -60) return 4; // Excellent
    if (rssi >= -75) return 3; // Good
    if (rssi >= -85) return 2; // Fair
    return 1; // Weak
  }

  String get signalLabel {
    if (rssi >= -60) return "Excellent";
    if (rssi >= -75) return "Good";
    if (rssi >= -85) return "Fair";
    return "Weak";
  }

  GlassesDevice copyWith({
    String? id,
    String? name,
    int? rssi,
    int? batteryLevel,
    GlassesConnectionStatus? connectionStatus,
    String? modelName,
    String? firmwareVersion,
  }) {
    return GlassesDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      rssi: rssi ?? this.rssi,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      modelName: modelName ?? this.modelName,
      firmwareVersion: firmwareVersion ?? this.firmwareVersion,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlassesDevice &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          rssi == other.rssi &&
          batteryLevel == other.batteryLevel &&
          connectionStatus == other.connectionStatus;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      rssi.hashCode ^
      batteryLevel.hashCode ^
      connectionStatus.hashCode;
}
