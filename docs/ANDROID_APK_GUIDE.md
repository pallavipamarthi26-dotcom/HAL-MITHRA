# Future Android APK Generation Guide

The initial HALA-MITRA release targets **Flutter Web (Google Chrome)** so you do not need Android Studio right now.

When you are ready to create an Android APK for phones:

1. Install **Android Studio** and the **Android SDK** (plus accept licenses: `flutter doctor --android-licenses`).
2. Inside `d:\HalMithra`, enable the Android platform if it has not been added yet:
   ```powershell
   flutter create --platforms=android .
   ```
3. Re-run Firebase configuration to add Android credentials:
   ```powershell
   flutterfire configure
   ```
4. Test on a physical Android phone or emulator:
   ```powershell
   flutter run
   ```
5. Build a release APK:
   ```powershell
   flutter build apk --release
   ```
   The APK file will be generated at:
   `build/app/outputs/flutter-apk/app-release.apk`
