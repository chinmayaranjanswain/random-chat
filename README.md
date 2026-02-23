# Random Chat

A frictionless, proximity-based anonymous chat app built with Flutter and BLE (Bluetooth Low Energy).

## Features
- 🔵 **BLE Discovery Radar** — pulsing radar animation shows nearby device pings
- 🏠 **Lobby** — view and join nearby channels; accept/deny join requests as host
- 💬 **Ephemeral Chat** — 15-minute self-destructing sessions with no logs
- 👤 **Anonymous Identity** — auto-generated usernames like `NEON_RIDER_77`, no sign-up

## Project Structure

```
lib/
├── main.dart                      # App entry point
├── theme/
│   └── app_theme.dart             # Dark mode OLED theme, neon palette
├── models/
│   ├── channel_model.dart         # Channel data model
│   ├── message_model.dart         # Message data model
│   └── join_request_model.dart    # Join request model
├── services/
│   ├── identity_service.dart      # Random username generator
│   ├── ble_service.dart           # Mock BLE service (swap for real on hardware)
│   └── chat_timer_service.dart    # 15-minute countdown timer
├── providers/
│   └── app_provider.dart          # State management (ChangeNotifier)
├── screens/
│   ├── radar_screen.dart          # Screen 1: Discovery Radar
│   ├── lobby_screen.dart          # Screen 2: Lobby & Nearby Channels
│   ├── chat_screen.dart           # Screen 3: Ephemeral Chat Room
│   └── create_channel_screen.dart # Screen 4: Create a new channel
└── widgets/
    ├── radar_ring.dart            # Pulsing animated ring
    ├── channel_card.dart          # Nearby channel card
    ├── join_request_card.dart     # Incoming join request row
    ├── message_bubble.dart        # Chat message bubble
    └── typing_indicator.dart      # Animated 3-dot typing indicator
```

## Getting Started

### Prerequisites
- Flutter SDK >= 3.2.0
- Android SDK / Xcode for iOS

### Run (Emulator/Simulator)
```bash
cd random_chat
flutter pub get
flutter run
```

> **Note:** The app uses a **Mock BLE Service** for emulator/simulator testing.
> All channels, join requests, and messages are simulated.
> On a real device, swap `MockBleService` in `app_provider.dart` with a real
> `flutter_blue_plus` implementation.

### Real Device BLE
1. Ensure Bluetooth permissions are granted on launch.
2. Replace `MockBleService` in `providers/app_provider.dart` with the real BLE implementation using `flutter_blue_plus`.

## Permissions

### Android
- `BLUETOOTH_SCAN`, `BLUETOOTH_ADVERTISE`, `BLUETOOTH_CONNECT` (Android 12+)
- `BLUETOOTH`, `BLUETOOTH_ADMIN` (Android 11 and below)
- `ACCESS_FINE_LOCATION` (required for BLE scan on Android ≤ 11)

### iOS
- `NSBluetoothAlwaysUsageDescription`
- `NSBluetoothPeripheralUsageDescription`
- `NSLocationWhenInUseUsageDescription`

## Design
- **Theme:** OLED Black (`#080810`) background
- **Accents:** Electric Blue (`#4A9EFF`) + Neon Purple (`#8B5CF6`)
- **Fonts:** [Rajdhani](https://fonts.google.com/specimen/Rajdhani) (display) + [Inter](https://fonts.google.com/specimen/Inter) (body)
