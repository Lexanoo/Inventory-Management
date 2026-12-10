# Building APK for Android

## Quick Build Commands

### 1. Release APK (Recommended for Distribution)
```bash
flutter build apk --release
```
This creates an optimized APK file at:
`build/app/outputs/flutter-apk/app-release.apk`

### 2. Debug APK (For Testing)
```bash
flutter build apk --debug
```
This creates a debug APK at:
`build/app/outputs/flutter-apk/app-debug.apk`

### 3. Split APK by ABI (Reduces APK Size)
```bash
flutter build apk --release --split-per-abi
```
This creates separate APKs for each architecture:
- `app-armeabi-v7a-release.apk` (32-bit ARM)
- `app-arm64-v8a-release.apk` (64-bit ARM)
- `app-x86_64-release.apk` (64-bit x86)

## Step-by-Step Instructions

### Prerequisites
1. Ensure Android SDK is installed and configured
2. Run `flutter doctor` to verify setup
3. Connect an Android device or start an emulator (optional, for testing)

### Build Release APK

1. **Open terminal in project directory**
   ```bash
   cd "E:\Inventory Management"
   ```

2. **Build the APK**
   ```bash
   flutter build apk --release
   ```

3. **Find your APK**
   - Location: `build/app/outputs/flutter-apk/app-release.apk`
   - This APK can be installed on any Android device

### Install APK on Device

**Option 1: Using ADB (Android Debug Bridge)**
```bash
flutter install
```

**Option 2: Manual Installation**
1. Transfer `app-release.apk` to your Android device
2. Enable "Install from Unknown Sources" in device settings
3. Tap the APK file to install

## Advanced Options

### Build with Specific Version
```bash
flutter build apk --release --build-name=1.0.0 --build-number=1
```

### Build for Specific Architecture
```bash
flutter build apk --release --target-platform android-arm64
```

### Build with Obfuscation (For Production)
```bash
flutter build apk --release --obfuscate --split-debug-info=./debug-info
```

## Troubleshooting

### Error: "Gradle build failed"
- Ensure Android SDK is properly installed
- Check `android/local.properties` has correct SDK path
- Run `flutter clean` and try again

### Error: "No devices found"
- For building APK, you don't need a connected device
- The APK will be built regardless

### APK Size Too Large
- Use `--split-per-abi` to create separate APKs per architecture
- Consider using App Bundle instead: `flutter build appbundle --release`

## Building App Bundle (For Google Play Store)

For publishing to Google Play Store, use App Bundle instead:
```bash
flutter build appbundle --release
```
Output: `build/app/outputs/bundle/release/app-release.aab`

## Notes

- **Release APK**: Optimized, smaller size, no debugging
- **Debug APK**: Larger size, includes debugging tools
- **Split APK**: Multiple APKs for different device architectures (smaller individual files)
- **App Bundle**: Google Play's preferred format (automatically generates optimized APKs)

