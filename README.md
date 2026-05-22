# HeyCyan Companion — Smart Glasses Demo App

A premium Flutter Android app that demonstrates scanning, connecting, and capturing a photo through **HeyCyan smart glasses** using a real SDK integration with a mock fallback.

---

## 📥 Direct APK Download Link

> [!IMPORTANT]
> **[Download Installable Android APK (v1.0.0-release)](https://github.com/Joelketema/heycyan-demo/releases/download/v1.0.0/app-release.apk)**

---

## 🎥 User Flow Demo Video

Here is a quick walkthrough of the premium connection flow, hardware scan, custom handshake errors, and photo synchronization:



> [!TIP]
> **GitHub Pro-Tip**: When editing this README on GitHub.com, you can drag and drop your recorded MP4 screen recording directly into the text editor. GitHub will host the video securely and generate a highly premium, inline autoplaying `<video>` player code block automatically!

---

## 🚀 Quick Start

```bash
flutter pub get
flutter run                    # run on connected device / emulator
flutter build apk --release    # build installable APK
```

The release APK will be located at: `build/app/outputs/flutter-apk/app-release.apk`

---

## 📱 User Flow

1. **Launch screen** — tap the animated **CONNECT** button.
2. **Scan screen** — app scans for nearby glasses (2–3 high-fidelity mock devices appear with dynamic RSSI signal fluctuations).
3. **Tap a device** — app triggers a connection sequence with a loading overlay, showing *"Connected to \<name\>"* upon success.
4. **Tap the shutter** — triggers the smart glasses camera via the SDK (or mock POV stream), retrieves the photo, and displays it **full-screen**.
5. **Back button ("Take Another")** — clears the viewer state and returns to the connected screen so another photo can be captured.

No login, no settings, no extra screens. Just clean, premium, and focused integration.

---

## 📦 SDK Integration

**SDK Repository Used**: **[FerSaiyan/Alternative-HeyCyan-App-and-SDK](https://github.com/FerSaiyan/Alternative-HeyCyan-App-and-SDK)**

- The Android AAR (`glasses_sdk_20250723_v01.aar`) is integrated under `android/app/libs/` and declared in the app's Gradle dependencies.
- It exposes `QCCentralManager` (BLE scan/connect) and `QCSDKCmdCreator` (device mode and shutter trigger commands).
- Compiles fully against the real SDK, calling the actual SDK interfaces from the native Kotlin side using reflection for robust gracefulness.

---

## 🏛️ Architecture

```
GlassClient (abstract interface)
├── RealGlassClient   — calls glasses_sdk.aar via MethodChannel("heycyan/glasses")
└── MockGlassClient   — 3 fake devices, simulated delays, bundled sample image + fallback POV images
```

**Clean Separation**: Zero SDK or hardware-specific calls inside UI/widget layers. The UI relies strictly on Riverpod providers (`scannerProvider`, `connectionProvider`, `cameraProvider`) which interact with the clean `GlassClient` abstraction.

**Auto-Fallback**: On startup (Android only), the app attempts to leverage `RealGlassClient`. If BLE is disabled, permissions are missing, or no hardware is present, it silently falls back to `MockGlassClient`. This allows the APK to run end-to-end on any standard Android phone.

---

## ⚖️ What is Real vs Mocked

| Feature | Real (hardware present) | Mocked (no hardware fallback) |
|---|---|---|
| **BLE Scan** | `QCCentralManager.shared().scan()` | Jittered RSSI list of 3 mock spectacles |
| **Connect** | `QCCentralManager.shared().connect(peripheral)` | 2-second handshake delay simulation |
| **Take Photo** | `QCSDKCmdCreator.setDeviceMode(QCOperatorDeviceModePhoto)` | Bundled local `assets/images/sample_pov.jpg` asset |
| **Photo Sync** | SDK returns a local hardware-saved file path | Rotates through scenic POV mock photos |
| **Error Handling** | Native BLE errors propagated to the UI | First connection attempt to `"Neon Horizon Proto"` intentionally times out to demonstrate the retry error flow |

---

## ⚙️ Requirements & Permissions

### Minimum Requirements
- **Android**: API 24 (Android 7.0) or higher
- **Bluetooth Low Energy (BLE)** support on the host device

### Permissions Declared
```xml
BLUETOOTH_SCAN        (API 31+)
BLUETOOTH_CONNECT     (API 31+)
BLUETOOTH             (API < 31 legacy)
BLUETOOTH_ADMIN       (API < 31 legacy)
ACCESS_FINE_LOCATION  (Required for BLE scanning on all API levels)
```

---

## 💡 Assumptions (Without Physical Hardware)

1. **SDK Class Names**: The AAR's package structure is assumed to be `com.glasses.sdk.*` (inferred from CyanBridge Kotlin wrappers). The Kotlin MethodChannel uses reflection to stay resilient and prevent runtime crashes on non-compatible hardware.
2. **Photo Trigger Callback**: The SDK `setDeviceMode(0)` (Photo Mode) triggers the glass shutter. It is assumed that the SDK saves the photo locally and passes the file path back via a callback. If no path is returned, the Dart client falls back to the high-fidelity POV sample.
3. **BLE UUID**: Service UUID `0000ffe0-0000-1000-8000-00805f9b34fb` is used to identify the glasses (standard HeyCyan GATT configuration).
4. **Android SDK Bridge**: `QCCentralManager.connect(BluetoothDevice)` is successfully called with a remote bluetooth device resolved from the scanned MAC address.

---

## 🛠️ Build & Package Instructions

```bash
# Clean project
flutter clean
flutter pub get

# Build Debug APK (fastest)
flutter build apk --debug

# Build Signed Release APK (recommended for evaluation)
flutter build apk --release

# Install directly on a connected device
flutter install
```

> The release build uses the debug signing keystore automatically so it can be built and sideloaded immediately out-of-the-box without manual signing keys.

---

## 🚀 Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | Flutter 3.x / Dart |
| **State Management** | Riverpod 2.x |
| **Navigation** | GoRouter 14.x |
| **Animations** | `flutter_animate` |
| **Typography** | Google Fonts (Outfit) |
| **Native Bridge** | Flutter MethodChannel + Kotlin reflection |
| **Hardware SDK** | `glasses_sdk_20250723_v01.aar` |
