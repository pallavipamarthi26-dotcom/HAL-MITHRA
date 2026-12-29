# Firebase Setup Guide for HALA-MITRA

Follow these simple steps to connect HALA-MITRA to your own **free Firebase Spark plan** project.

## Step 1: Create a Firebase Project
1. Go to <https://console.firebase.google.com/>
2. Click **Add project** and name it `hala-mitra` (or any name you prefer).
3. You can disable Google Analytics for simplicity, then click **Create project**.

## Step 2: Enable Authentication
1. In the left menu, open **Build → Authentication → Get started**.
2. Click **Sign-in method → Email/Password → Enable → Save**.
3. *(Optional later)* Enable **Phone** if you want OTP login.

## Step 3: Create Cloud Firestore Database
1. Open **Build → Firestore Database → Create database**.
2. Select **Start in production mode** and choose a nearby region (e.g., `asia-south1 (Mumbai)`).
3. Deploy the secure rules from this project's `firestore.rules` file (Step 6).

## Step 4: Enable Firebase Storage
1. Open **Build → Storage → Get started**.
2. Start in production mode and choose the same region.

## Step 5: Connect Flutter to Firebase
Install Firebase CLI and FlutterFire CLI (one-time setup):

```powershell
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
```

Inside `d:\HalMithra`, run:

```powershell
flutterfire configure
```

Select your `hala-mitra` project and choose **web** (and `android` later when you build the APK).
This automatically replaces the placeholders inside `lib/firebase_options.dart`.

Once real keys are inside `lib/firebase_options.dart`, HALA-MITRA automatically leaves **Demo Mode** and connects to live Firebase!

## Step 6: Deploy Security Rules
```powershell
firebase deploy --only firestore:rules,storage
```

## Step 7: Create Your First Administrator Account Securely
Users **cannot** register themselves as Admin inside the app (for security).
To make your own account an Admin:
1. Register normally or create a user in **Firebase Console → Authentication → Add user**.
2. Copy that user's **UID**.
3. In **Firestore Database → `users` collection**, create a document with ID = that UID and fields:
   - `uid`: `<your-uid>`
   - `fullName`: `HALA-MITRA Admin`
   - `email`: `<your-admin-email>`
   - `phone`: `<your-phone>`
   - `role`: `admin`
   - `isVerified`: `true`
   - `isActive`: `true`
4. *(Recommended for production)* Also set a Firebase Custom Claim `admin: true` using the Firebase Admin SDK from a secure server/laptop script.

## Step 8: Deploy to Firebase Hosting (Free)
```powershell
flutter build web
firebase deploy --only hosting
```
