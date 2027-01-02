const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const { defineSecret } = require('firebase-functions/params');
const logger = require('firebase-functions/logger');
const admin = require('firebase-admin');
const nodemailer = require('nodemailer');

admin.initializeApp();
const db = admin.firestore();

// Store SMTP / email provider credentials securely in Firebase Secret Manager
// (never in Flutter frontend code or Git).
const smtpHost = defineSecret('SMTP_HOST');
const smtpPort = defineSecret('SMTP_PORT');
const smtpUser = defineSecret('SMTP_USER');
const smtpPass = defineSecret('SMTP_PASS');
const smtpFrom = defineSecret('SMTP_FROM');

/**
 * Formats an ISO date or Firestore Timestamp into YYYY-MM-DD for the email.
 */
function formatDate(value) {
  if (!value) return 'Not specified';
  const date = typeof value.toDate === 'function' ? value.toDate() : new Date(value);
  if (Number.isNaN(date.getTime())) return String(value);
  return date.toISOString().split('T')[0];
}

/**
 * Sends a single email notification to the respective machinery owner/vendor
 * whenever a new booking document is created in `bookings/{bookingId}`.
 */
exports.sendVendorBookingEmail = onDocumentCreated(
  {
    document: 'bookings/{bookingId}',
    secrets: [smtpHost, smtpPort, smtpUser, smtpPass, smtpFrom],
    retry: true,
    region: 'asia-south1',
  },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) {
      logger.warn('No booking snapshot found in event.');
      return;
    }

    const bookingId = event.params.bookingId;
    const booking = snapshot.data();

    // 1. Idempotency check: prevent duplicate emails for the same bookingId.
    const logRef = db.collection('email_logs').doc(bookingId);
    const shouldSend = await db.runTransaction(async (tx) => {
      const logDoc = await tx.get(logRef);
      if (logDoc.exists && logDoc.data().status === 'sent') {
        return false;
      }
      tx.set(
        logRef,
        {
          bookingId,
          status: 'processing',
          attempts: admin.firestore.FieldValue.increment(1),
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true }
      );
      return true;
    });

    if (!shouldSend) {
      logger.info(`Email already sent for booking ${bookingId}; skipping.`);
      return;
    }

    try {
      // 2. Resolve vendorId from booking or machinery document.
      let vendorId = (booking.vendorId || '').trim();
      if (!vendorId && booking.machineryId) {
        const machDoc = await db
          .collection('machinery')
          .doc(booking.machineryId)
          .get();
        if (machDoc.exists) {
          vendorId = (machDoc.data().vendorId || '').trim();
        }
      }

      if (!vendorId) {
        throw new Error(`Missing vendorId for booking ${bookingId}`);
      }

      // 3. Look up only the relevant vendor's email address.
      let vendorEmail = '';
      const userDoc = await db.collection('users').doc(vendorId).get();
      if (userDoc.exists && userDoc.data().email) {
        vendorEmail = String(userDoc.data().email).trim();
      } else {
        const vendorDoc = await db.collection('vendors').doc(vendorId).get();
        if (vendorDoc.exists && vendorDoc.data().email) {
          vendorEmail = String(vendorDoc.data().email).trim();
        }
      }

      if (!vendorEmail) {
        throw new Error(`No email found for vendor ${vendorId}`);
      }

      // 4. Build booking details & email body.
      const startStr = formatDate(booking.startDate);
      const endStr = formatDate(booking.endDate);
      const rentalDate = startStr === endStr ? startStr : `${startStr} to ${endStr}`;

      const startMs = new Date(startStr).getTime();
      const endMs = new Date(endStr).getTime();
      const days =
        !Number.isNaN(startMs) && !Number.isNaN(endMs)
          ? Math.max(1, Math.round((endMs - startMs) / 86400000) + 1)
          : 1;
      const duration = `${days} day${days > 1 ? 's' : ''}`;

      const port = Number(smtpPort.value() || 587);
      const transporter = nodemailer.createTransport({
        host: smtpHost.value(),
        port,
        secure: port === 465,
        auth: {
          user: smtpUser.value(),
          pass: smtpPass.value(),
        },
      });

      const textBody = [
        'Dear Vendor,',
        '',
        'You have received a new machinery booking request through HALA-MITRA.',
        '',
        'Booking Details:',
        '',
        `Farmer Name: ${booking.farmerName || 'N/A'}`,
        `Farmer Phone: ${booking.farmerPhone || 'N/A'}`,
        `Machinery Name: ${booking.machineryName || 'N/A'}`,
        `Rental Date: ${rentalDate}`,
        `Rental Duration: ${duration}`,
        `Location: ${booking.farmerLocation || 'N/A'}`,
        `Booking ID: ${bookingId}`,
        '',
        'Please log in to your HALA-MITRA Vendor Dashboard to accept or reject this booking request.',
        '',
        'Thank you,',
        'HALA-MITRA Team.',
      ].join('\n');

      await transporter.sendMail({
        from: smtpFrom.value() || smtpUser.value(),
        to: vendorEmail,
        subject: 'New Machinery Booking Request – HALA-MITRA',
        text: textBody,
      });

      // 5. Record delivery status safely.
      await logRef.set(
        {
          bookingId,
          vendorId,
          sentTo: vendorEmail,
          status: 'sent',
          sentAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true }
      );

      await snapshot.ref.set(
        {
          emailNotification: {
            status: 'sent',
            sentTo: vendorEmail,
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
        },
        { merge: true }
      );

      logger.info(`Booking notification email sent to ${vendorEmail} for ${bookingId}`);
    } catch (err) {
      logger.error(`Failed to send vendor email for booking ${bookingId}:`, err);
      await logRef.set(
        {
          bookingId,
          status: 'failed',
          error: err.message || String(err),
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true }
      );
      await snapshot.ref.set(
        {
          emailNotification: {
            status: 'failed',
            error: err.message || String(err),
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
        },
        { merge: true }
      );
      // Re-throw so Cloud Functions retry policy can safely retry transient failures.
      throw err;
    }
  }
);
