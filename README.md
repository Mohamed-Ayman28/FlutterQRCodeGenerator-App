# QR Code Generator App

A polished Flutter app for creating QR codes from text or URLs, then saving or sharing the generated image in one tap.

## Features

- Generate QR codes from any plain text or URL.
- Live preview with a responsive two-panel layout on larger screens.
- Save QR codes as PNG images.
- Share QR codes directly from the app.
- Creative UI with gradients, cards, and mobile/desktop-friendly spacing.

## Tech Stack

- Flutter
- qr_flutter
- share_plus
- path_provider

## Getting Started

### Prerequisites

- Flutter SDK installed
- A connected device, emulator, or desktop target enabled

### Install dependencies

```bash
flutter pub get
```

### Run the app

```bash
flutter run
```

### Run tests

```bash
flutter test
```

### Static analysis

```bash
flutter analyze
```

## Usage

1. Open the app.
2. Enter text or a URL.
3. Review the live QR preview.
4. Tap Save QR Code to export the generated image.
5. Tap Share QR Code to send it to another app.

## Notes

- Saving uses platform-specific handling, so the exact save location depends on the device.
- The layout adapts to narrow and wide screens automatically.

## Project Structure

- [lib/main.dart](lib/main.dart) - App entry point and theme setup.
- [lib/screens/generate_qr_screen.dart](lib/screens/generate_qr_screen.dart) - QR generation, preview, save, and share UI.
- [lib/utils/qr_exporter](lib/utils/qr_exporter) - Platform-aware QR image export helpers.
