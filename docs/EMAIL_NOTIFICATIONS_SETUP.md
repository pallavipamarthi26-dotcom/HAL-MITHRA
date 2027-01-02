# Vendor Booking Email Notification Setup Guide

HALA-MITRA includes a server-side Firebase Cloud Function at `functions/index.js` (`sendVendorBookingEmail`) that automatically emails the **relevant machinery owner / vendor** whenever a new booking document is created in `bookings/{bookingId}`.

## Security & Reliability Guarantees
- **No credentials in Flutter:** SMTP / email API passwords are stored in **Firebase Secret Manager**, never in Dart code or Git.
- **No duplicate emails:** Uses a Firestore transaction on `email_logs/{bookingId}` so retries never send duplicate emails.
- **Non-blocking:** Farmers' booking requests save immediately to Firestore; email delivery happens asynchronously on the server.
- **Targeted delivery:** Looks up only the vendor associated with the booked machinery (`vendorId`).

---

## Important Note About Firebase Billing Plan
Deploying Firebase Cloud Functions (2nd Gen / Node.js 20) requires the **Firebase Blaze (Pay-as-you-go)** plan.
- Firebase provides a generous free tier within Blaze, **but** upgrading to Blaze is your decision — HALA-MITRA does not upgrade your plan automatically.
- If you stay on the **free Spark plan**, the Flutter web app, Authentication, Firestore, and in-app notifications continue to work without Cloud Functions.

---

## Setup Steps (When Ready to Deploy Cloud Functions)

### 1. Install Function Dependencies
```powershell
cd d:\HalMithra\functions
npm install
cd d:\HalMithra
```

### 2. Configure Email Provider Secrets (Example: Gmail App Password / Brevo / SendGrid SMTP)
Run these commands and paste each value when prompted:
```powershell
firebase functions:secrets:set SMTP_HOST
# Example: smtp.gmail.com (or smtp-relay.brevo.com)

firebase functions:secrets:set SMTP_PORT
# Example: 587

firebase functions:secrets:set SMTP_USER
# Example: your-sender@gmail.com

firebase functions:secrets:set SMTP_PASS
# Your 16-character Gmail App Password or SMTP key

firebase functions:secrets:set SMTP_FROM
# Example: HALA-MITRA <your-sender@gmail.com>
```

### 3. Deploy the Cloud Function
```powershell
firebase deploy --only functions
```
