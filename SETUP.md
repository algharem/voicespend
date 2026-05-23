# VoiceSpend Setup Guide

Complete setup instructions for developing and building VoiceSpend locally.

## System Requirements

- **OS**: Windows, macOS, or Linux
- **Flutter**: 3.0 or higher
- **Dart**: 3.0 or higher
- **Android SDK**: API level 21+
- **Java**: JDK 11 or higher

## Installation Steps

### 1. Install Flutter

**macOS:**
```bash
# Using Homebrew
brew install flutter

# Or download directly
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:`pwd`/flutter/bin"
```

**Windows:**
- Download from https://flutter.dev/docs/get-started/install/windows
- Add Flutter to PATH environment variable

**Linux:**
```bash
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:`pwd`/flutter/bin"
```

### 2. Verify Flutter Installation

```bash
flutter doctor

# Expected output should show:
# ✓ Flutter (Channel stable)
# ✓ Android toolchain
# ✓ Android Studio
```

### 3. Clone the Project

```bash
git clone <repository-url>
cd voicespend-app
```

### 4. Install Dependencies

```bash
flutter pub get
```

### 5. Generate Code

The project uses code generation for:
- **Hive** database adapters
- **Freezed** immutable models
- **Injectable** dependency injection
- **Build Runner** code generation

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 6. Generate Localizations

```bash
flutter gen-l10n
```

### 7. Run the App

```bash
flutter run
```

## Development Workflow

### Hot Reload
While the app is running, press `r` to hot reload:
```bash
r - Hot reload
R - Hot restart
q - Quit
```

### Build Commands

**Development Build:**
```bash
flutter run -d <device-id>
```

**Release Build:**
```bash
flutter run --release
```

**Debug APK:**
```bash
flutter build apk --debug
```

**Release APK:**
```bash
flutter build apk --release
```

**App Bundle (for Play Store):**
```bash
flutter build appbundle --release
```

## Project Structure Quick Reference

```
voicespend-app/
├── android/              # Android native code
├── lib/
│   ├── core/            # Core services and utilities
│   ├── data/            # Data layer (Hive, repositories)
│   ├── domain/          # Business logic (entities, usecases)
│   ├── features/        # Feature modules
│   ├── shared/          # Shared widgets and providers
│   └── main.dart        # Entry point
├── test/                # Unit tests
├── l10n/                # Localization files
├── assets/              # Images, animations
├── pubspec.yaml         # Dependencies
└── README.md            # Project documentation
```

## Key Dependencies Overview

- **riverpod**: State management
- **hive**: Local database
- **go_router**: Navigation
- **speech_to_text**: Voice recognition
- **fl_chart**: Charts and graphs
- **intl**: Localization
- **local_auth**: Biometric auth

For full dependency list, see `pubspec.yaml`

## Android Configuration

### Permissions

The app requires these Android permissions (configured in AndroidManifest.xml):
- RECORD_AUDIO - Microphone access
- INTERNET - Network access
- POST_NOTIFICATIONS - Push notifications
- READ/WRITE_EXTERNAL_STORAGE - File access
- USE_BIOMETRIC - Fingerprint authentication

### Min API Level

- **Minimum SDK**: API 21 (Android 5.0)
- **Target SDK**: API 34 (Android 14)
- **Compile SDK**: API 34

## Development Tips

### Clean Build

If you encounter build issues:
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Debugging

Enable verbose logging:
```bash
flutter run -v
```

### Device Management

List available devices:
```bash
flutter devices
```

Run on specific device:
```bash
flutter run -d <device-id>
```

## Testing

### Run Unit Tests

```bash
flutter test
```

### Run Specific Test

```bash
flutter test test/domain/usecases/add_expense_test.dart
```

### Watch Mode

```bash
flutter test --watch
```

## Common Issues

### Issue: "Flutter not found"
**Solution**: Add Flutter to your PATH environment variable

### Issue: "Android SDK not found"
**Solution**: Run `flutter doctor --android-licenses` and accept all licenses

### Issue: Hive adapters not generating
**Solution**: Run `flutter pub run build_runner build --delete-conflicting-outputs`

### Issue: Microphone permission denied
**Solution**: Grant RECORD_AUDIO permission in device Settings

## Signing Release Build

For Play Store deployment, you need to sign the APK:

1. **Create signing key:**
```bash
keytool -genkey -v -keystore ~/voicespend-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias voicespend
```

2. **Reference in android/key.properties:**
```properties
storeFile=/path/to/voicespend-key.jks
storePassword=your_password
keyPassword=your_password
keyAlias=voicespend
```

3. **Build signed APK:**
```bash
flutter build apk --release
```

## Performance Profiling

### Profile Release Build

```bash
flutter run --profile -v
```

### Capture Performance Data

```bash
flutter pub global activate devtools
devtools
```

Then visit http://localhost:9100

## Deployment Checklist

- [ ] Update version in `pubspec.yaml`
- [ ] Test on multiple Android devices
- [ ] Run `flutter test` - all tests pass
- [ ] Run `flutter analyze` - no errors
- [ ] Update CHANGELOG.md
- [ ] Create release tag
- [ ] Build signed APK/AAB
- [ ] Upload to Play Console

## Additional Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Riverpod Docs](https://riverpod.dev)
- [Hive Documentation](https://docs.hivedb.dev)
- [Go Router Guide](https://pub.dev/packages/go_router)

## Support

For issues during setup, please check:
1. Flutter version: `flutter --version`
2. Android SDK: `flutter doctor`
3. Dependencies: `flutter pub get`
4. Build files: Check `pubspec.lock` for dependency conflicts
