# HeyCyan Companion

A premium Flutter-based companion application designed for the **Cyan Horizon X1** smart glasses. This app provides a seamless interface for device discovery, connection management, and real-time interaction with the glasses' hardware features.

---

## 🏗 Project Architecture

The project follows a **feature-first** modular architecture, ensuring scalability and a clean separation of concerns.

### 📁 Directory Breakdown

-   **`lib/core/`**: Shared infrastructure used across the entire application.
    -   `routing/`: Centralized navigation logic using `GoRouter`.
    -   `theme/`: High-fidelity light/dark theme configurations and custom color palettes.
    -   `widgets/`: Reusable, polished UI components (Glassmorphism, custom buttons).
-   **`lib/features/`**: Independent functional modules.
    -   `splash/`: Premium animated entry sequence.
    -   `device/`: Bluetooth scanning, device discovery, and connection state management.
    -   `camera/`: The main dashboard featuring POV live feed simulation and remote capture controls.
-   **`lib/features/<feature>/presentation/`**: UI layer (Screens and feature-specific widgets).
-   **`lib/features/<feature>/providers/`**: Business logic and state management using Riverpod.
-   **`lib/features/<feature>/services/`**: Infrastructure/External API communication (e.g., Bluetooth hardware interaction).

---

## ⚙️ How the Code Works

### 1. State Management (Riverpod)
The application uses **Riverpod** for robust, reactive state management.
-   **`connectionProvider`**: Orchestrates the global connection state of the smart glasses. It transitions through `disconnected`, `connecting`, `connected`, and `failed` states.
-   **`scannerProvider`**: Manages the stream of nearby devices discovered during a scan.
-   **`cameraProvider`**: Handles image capture logic and manages the gallery of POV photos.

### 2. Navigation (GoRouter)
Navigation is handled declaratively in `lib/core/routing/app_router.dart`. It includes:
-   **Custom Transitions**: Smooth fade and slide animations for a "futuristic" feel.
-   **Deep Linking**: Support for direct navigation to specific screens.

### 3. Device Interaction Layer
The `GlassesService` abstract class defines the contract for hardware interaction.
-   **`MockGlassesService`**: A sophisticated simulation of the glasses' behavior, including:
    -   Simulated Bluetooth scanning with RSSI (signal strength) jitter.
    -   Connection latency and intentional failure points (to test error handling/retry flows).
    -   A library of POV photography to simulate image capture.

### 4. UI/UX Philosophy
-   **Glassmorphism**: Extensive use of blurred backgrounds and translucent cards (`GlassCard`) to create a modern, high-tech aesthetic.
-   **Motion Design**: Utilizes `flutter_animate` for staggered entry animations and tactile feedback.
-   **Responsiveness**: Designed to scale gracefully across different mobile screen sizes.

---

## 🚀 Getting Started

### Prerequisites
-   Flutter SDK: `^3.12.0`
-   Dart SDK: `^3.0.0`

### Installation
1.  Clone the repository.
2.  Install dependencies:
    ```bash
    flutter pub get
    ```
3.  Run the application:
    ```bash
    flutter run
    ```

### Development Mode
The app currently uses `MockGlassesService` by default. To connect to real hardware, implement a new `GlassesService` (e.g., using `flutter_blue_plus`) and update the provider in `lib/features/device/providers/glasses_provider.dart`.

---

## 🛠 Tech Stack
-   **Language**: Dart
-   **Framework**: Flutter
-   **State Management**: Riverpod
-   **Navigation**: GoRouter
-   **Styling**: Vanilla CSS-like styling via Flutter `ThemeData`
-   **Fonts**: Google Fonts (Space Grotesk, etc.)
-   **Animations**: Flutter Animate
