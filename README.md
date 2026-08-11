# Shake Flashlight

A professional Flutter application that allows users to toggle their device's flashlight by simply shaking the phone. The application features a modern dark-themed UI with persistent configuration and background operation support on Android.

## Overview

Shake Flashlight is designed for quick access to the torch without needing to unlock the screen or navigate through menus. It utilizes the device's accelerometer to detect shake gestures and triggers the camera's flash. The app includes a foreground service to ensure reliable shake detection even when the application is not actively in focus.

## Features

- **Shake to Toggle**: Instantly turn the flashlight ON or OFF with a physical shake gesture.
- **Background Operation**: Works in the background via a persistent Foreground Service (Android).
- **Configurable Sensitivity**: adjustable shake intensity threshold through a dedicated slider.
- **Persistent State**: Remembers your service status (Active/Inactive) and sensitivity settings across app restarts.
- **Modern UI**: Dark-themed interface with neon accents, glowing animations, and glassmorphism design elements.
- **Splash Screen**: Branded entry experience.
- **In-App Feedback**: Built-in rating dialog for user feedback.

## How It Works

1. **Activation**: The user taps the central power button to enable the "Shake System".
2. **Permission**: The app requests Camera (for flash) and Notification (for background service) permissions.
3. **Background Service**: On Android, a foreground service starts, showing a persistent notification to keep the accelerometer listener active.
4. **Detection**: The accelerometer monitors device movement. When the acceleration magnitude exceeds the user-defined threshold, it toggles the torch state.
5. **Flashlight Control**: Uses the native `CameraManager` API to control the torch mode.

## Tech Stack

- **Framework**: [Flutter](https://flutter.dev/)
- **Language**: Dart (UI & Logic), Kotlin (Native Android Implementation)
- **State Management**: [Provider](https://pub.dev/packages/provider)
- **Local Storage**: [shared_preferences](https://pub.dev/packages/shared_preferences)
- **Native Communication**: MethodChannel

## Dependencies

- `provider`: Manages application state and service lifecycle.
- `shared_preferences`: Persists user settings and service state.
- `permission_handler`: Handles runtime permission requests for Camera and Notifications.
- `google_fonts`: Provides custom typography.
- `flutter_launcher_icons`: Used for generating app icons.

## Project Structure

```text
lib/
├── main.dart                # Application entry point & Provider setup
├── screens/
│   ├── shakeTorchScreen.dart # Main UI with Power button and Slider
│   ├── splash_Screen.dart    # App splash screen
│   └── service/
│       ├── ShakeTorchController.dart    # Business logic & State management
│       └── ShakeTorchNativeService.dart # MethodChannel bridge
├── utils/
│   ├── colors_utils.dart    # Theme color constants
│   └── screenSizeUtils.dart # Responsive UI utilities
└── widgets/
    └── text_widget.dart     # Reusable text components

android/app/src/main/kotlin/com/example/shake_torch/
├── MainActivity.kt          # MethodChannel handler
└── ShakeTorchService.kt     # Native Android Foreground Service & Sensor logic
```

## Shake Detection

The shake detection is implemented natively on Android to ensure performance and background reliability:
- **Sensor**: Uses `Sensor.TYPE_ACCELEROMETER`.
- **Logic**: Calculates the vector magnitude of X, Y, and Z acceleration.
- **Threshold**: Dynamically mapped from the Flutter UI (10.5 to 18.0 m/s²).
- **Cooldown**: 900ms debounce time to prevent accidental rapid toggling.

## Flashlight Control

Flashlight control is handled via the Android `CameraManager`:
- Toggles `setTorchMode` for the back camera.
- Automatically identifies the back camera with flash capabilities.
- Ensures the torch is turned off when the service is destroyed.

## Permissions

The application requires the following permissions:
- **Camera**: Required to access and control the flashlight hardware.
- **Notifications**: Required to display the foreground service notification (Android 13+).
- **Foreground Service**: Required to keep shake detection active in the background.

## Android Configuration

- **Min SDK**: 21 (or as defined by Flutter environment)
- **Compile SDK**: 35 (latest)
- **Namespace**: `com.cgit.shakeflashlight`
- **Foreground Service Type**: `camera`

## Application Flow

1. **Launch**: Splash screen appears for 2 seconds.
2. **Setup**: App checks for persistent settings and requests necessary permissions.
3. **Control**: 
   - Tap **Power Button** to Start/Stop the shake detection service.
   - Adjust **Sensitivity Slider** to change how hard you need to shake the phone.
4. **Usage**: Once active ("SYSTEM ACTIVE"), shake the device to toggle the light.

## Installation

1. Clone the repository.
2. Ensure you have Flutter installed and configured.
3. Run `flutter pub get` to install dependencies.
4. Connect an Android device (Physical device recommended for sensor/flashlight testing).

## Running the Application

```bash
flutter pub get
flutter run
```

## Build

To build the application for release:

```bash
flutter build apk --release
flutter build appbundle --release
```

## Troubleshooting

- **Shake not working**: Ensure the system is "ACTIVE" (Blue glow) and permissions are granted.
- **Background stops**: Ensure battery optimization is disabled for the app on some Android devices to prevent the OS from killing the foreground service.
- **Flashlight not turning on**: Check if another application is using the camera.

## Limitations

- **Platform Support**: Shake detection and flashlight control are currently implemented for **Android only** via native Kotlin code.
- **Hardware Requirement**: Requires a device with an accelerometer and a camera flash.
