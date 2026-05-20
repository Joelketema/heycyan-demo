# HeyCyan Companion — Smart Glasses Demo App

A Flutter Android app that demonstrates scanning, connecting, and capturing a photo through **HeyCyan smart glasses** using a real SDK integration with a mock fallback.

---

## Quick Start

```bash
flutter pub get
flutter run                    # run on connected device / emulator
flutter build apk --release    # build installable APK
```

The APK will be at: `build/app/outputs/flutter-apk/app-release.apk`

---

## User Flow

1. **Launch screen** — tap the **CONNECT** button
2. **Scan screen** — app scans for nearby glasses (2–3 mock devices appear)
3. **Tap a device** — app connects, shows _"Connected to \<name\>"_
4. **Tap the shutter** — photo is captured and displayed **full-screen**
5. **Back button** — returns to the camera screen to take another photo

---

## SDK Used

**[FerSaiyan/Alternative-HeyCyan-App-and-SDK](https://github.com/FerSaiyan/Alternative-HeyCyan-App-and-SDK)**

- The Android AAR (`glasses_sdk_20250723_v01.aar`) is located at `android/app/libs/`
- It exposes `QCCentralManager` (BLE scan/connect) and `QCSDKCmdCreator` (device commands including photo capture)
- This is a community SDK, not the official HeyCyan SDK (the official one is not publicly distributed)

---

## Architecture

```
GlassesService (abstract interface)
├── RealGlassesService   — calls glasses_sdk.aar via MethodChannel("heycyan/glasses")
└── MockGlassesService   — 3 fake devices, simulated delays, bundled sample image
```

**Clean separation**: Zero SDK calls inside UI widgets. All hardware interaction goes through `GlassesService` → Riverpod providers → UI.

**Auto-fallback**: On startup (Android only), the app tries `RealGlassesService`. If BLE is off or no glasses found, it silently switches to `MockGlassesService`. The APK runs end-to-end on any phone without modifications.

---

## What is Real vs Mocked

| Feature | Real (hardware present) | Mocked (no hardware) |
|---|---|---|
| BLE scan | `QCCentralManager.shared().scan()` | Fake RSSI-jittered device list |
| Connect | `QCCentralManager.shared().connect(peripheral)` | 2-second simulated delay |
| Take photo | `QCSDKCmdCreator.setDeviceMode(QCOperatorDeviceModePhoto)` | Bundled `assets/images/sample_pov.jpg` |
| Photo download | SDK returns local file path | Alternates through Unsplash POV photos |
| Connection failure | Real BLE error propagated | First attempt on "Neon Proto" intentionally fails (tests retry flow) |

---

## Minimum Requirements

- **Android**: API 24 (Android 7.0) or higher
- **Bluetooth LE** support on device

## Permissions Required

```xml
BLUETOOTH_SCAN        (API 31+)
BLUETOOTH_CONNECT     (API 31+)
BLUETOOTH             (API < 31 legacy)
BLUETOOTH_ADMIN       (API < 31 legacy)
ACCESS_FINE_LOCATION  (required for BLE scan on all API levels)
```

---

## Assumptions (without hardware)

1. **SDK class names**: The AAR's internal package structure is assumed to be `com.glasses.sdk.*` (inferred from CyanBridge Kotlin source). The bridge uses reflection so it degrades gracefully if the exact class path differs.

2. **Photo retrieval**: The `setDeviceMode(QCOperatorDeviceModePhoto)` call triggers the glasses shutter. We assume the SDK returns a local file path via callback. Without hardware this was not verifiable, so the Dart fallback returns the bundled asset.

3. **BLE service UUID**: `0000ffe0-0000-1000-8000-00805f9b34fb` — standard HeyCyan device UUID from community documentation.

4. **Connection**: `QCCentralManager.connect(BluetoothDevice)` is called with the `BluetoothDevice` obtained from `BluetoothAdapter.getRemoteDevice(id)`.

---

## Build Instructions

```bash
# Debug (fastest)
flutter build apk --debug

# Release (what evaluators should use)
flutter build apk --release

# Install directly on connected phone
flutter install
```

> The release build is signed with the debug keystore by default (sufficient for sideloading).

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3.x / Dart |
| State management | Riverpod 2.x |
| Navigation | GoRouter |
| Animations | flutter_animate |
| Fonts | Google Fonts (Outfit) |
| Native bridge | Flutter MethodChannel |
| Hardware SDK | glasses_sdk_20250723_v01.aar |
