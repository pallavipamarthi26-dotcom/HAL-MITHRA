# HALA-MITRA
**Smart Agricultural Machinery Rental & Monitoring Platform**

A beginner-friendly **Flutter + Firebase** web application connecting farmers, machinery owners / Custom Hiring Centres (CHCs), and administrators with built-in IoT GPS & sensor monitoring readiness (ESP8266 NodeMCU + NEO-6M GPS + DHT22 + Vibration + Gyroscope + RTC + OLED).

---

## Quick Start (Run in Google Chrome)

Open the terminal inside `d:\HalMithra` and run:

```powershell
flutter pub get
flutter run -d chrome
```

To check for code errors:
```powershell
flutter analyze
```

To create a web build for Firebase Hosting:
```powershell
flutter build web
```

---

## Current Mode: Honest Demo Mode vs. Live Firebase Mode

- Before you add your Firebase project keys, HALA-MITRA automatically starts in **clearly labelled Demo Mode** with sample data so you can immediately demonstrate every screen (Home, Farmer, Vendor, Admin, and GPS Monitoring) to mentors and judges.
- Demo Mode **never** pretends to save real accounts or show live sensor values — an amber banner always identifies sample data.
- To enable real **Firebase Authentication**, **Cloud Firestore**, and **Firebase Storage**, follow [docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md).

---

## Project Folder Map

```
lib/
  main.dart                     # App startup, theme, and Provider setup
  firebase_options.dart         # Firebase config placeholder (update via flutterfire configure)
  utils/
    app_colors.dart             # Green, white & light-grey theme colours
    app_constants.dart          # Categories, roles, statuses, collection names
    app_localizations.dart      # English + Telugu translation helper
  models/
    user_model.dart             # Farmer, Vendor, Admin user model (never stores password!)
    machinery_model.dart        # Agricultural machine listing model
    booking_model.dart          # Rental booking model
    sensor_model.dart           # ESP8266 GPS + DHT22 + Vibration + Gyro reading model
    maintenance_model.dart      # Vendor service/maintenance log model
    notification_model.dart     # In-app notification model
    complaint_model.dart        # Complaint/dispute model
  services/
    firebase_service.dart       # Safe Firebase initialization
    demo_data_service.dart      # Clearly labelled sample data for Demo Mode
    auth_service.dart           # Firebase Auth login, registration, reset, logout
    database_service.dart       # Firestore CRUD + Firebase Storage image upload
    booking_service.dart        # Booking creation, status updates & notifications
  widgets/
    hala_mitra_logo.dart        # Tractor + leaf agricultural logo
    custom_button.dart          # Reusable green button with loading spinner
    custom_textfield.dart       # Reusable validated form input
    loading_widget.dart         # Loading & empty state widgets
    status_badge.dart           # Status pill badges & KPI StatCard
    demo_banner.dart            # Transparent Demo Mode indicator banner
    machinery_card.dart         # Responsive machinery listing card
    notifications_view.dart     # Shared notifications panel
  screens/
    home/home_screen.dart
    auth/
      login_screen.dart
      register_choice_screen.dart
      farmer_register_screen.dart
      vendor_register_screen.dart
      forgot_password_screen.dart
    farmer/
      farmer_dashboard_screen.dart
      machinery_detail_screen.dart
    vendor/
      vendor_dashboard_screen.dart
    admin/
      admin_dashboard_screen.dart
    monitoring/
      monitoring_dashboard_screen.dart
firestore.rules                 # Secure role-based Cloud Firestore rules
storage.rules                   # Secure Firebase Storage rules (5 MB image limit)
firebase.json                   # Firebase Hosting, Firestore & Storage config
docs/
  FIREBASE_SETUP.md             # Step-by-step Firebase setup & Admin creation guide
  ESP8266_INTEGRATION.md        # Hardware wiring/JSON guide & Arduino sample sketch
  ANDROID_APK_GUIDE.md          # Future Android APK generation instructions
```

---

## Common Beginner Errors & Fixes

| Error | Fix |
|---|---|
| `Waiting for another flutter command` | Close other terminals running Flutter, then retry. |
| `Package not found` | Run `flutter pub get` inside `d:\HalMithra`. |
| Map tiles do not appear | Make sure your computer has internet access (OpenStreetMap tiles load online). |
| `Firebase is not configured yet` | Follow `docs/FIREBASE_SETUP.md` and run `flutterfire configure`. |
| `permission-denied` in Firestore | Make sure you are signed in and deployed `firestore.rules`. |
