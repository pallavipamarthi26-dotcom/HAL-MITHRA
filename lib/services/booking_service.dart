import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/booking_model.dart';
import '../utils/app_constants.dart';
import 'database_service.dart';
import 'demo_data_service.dart';
import 'firebase_service.dart';

/// Manages machinery booking requests, status changes, and automatic
/// in-app notifications in both live Firestore and Demo Mode.
class BookingService extends ChangeNotifier {
  final List<BookingModel> _demoBookings = DemoDataService.initialBookings();

  bool get _useLive => FirebaseService.isInitialized;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<List<BookingModel>> getBookings({
    String? farmerId,
    String? vendorId,
  }) async {
    if (!_useLive) {
      var list = List<BookingModel>.from(_demoBookings);
      if (farmerId != null) {
        list = list.where((b) => b.farmerId == farmerId).toList();
      }
      if (vendorId != null) {
        list = list.where((b) => b.vendorId == vendorId).toList();
      }
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    }

    Query<Map<String, dynamic>> q = _db.collection(AppConstants.colBookings);
    if (farmerId != null) {
      q = q.where('farmerId', isEqualTo: farmerId);
    }
    if (vendorId != null) {
      q = q.where('vendorId', isEqualTo: vendorId);
    }
    final snap = await q.get();
    final list = snap.docs
        .map((d) => BookingModel.fromMap(d.data(), id: d.id))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> createBooking({
    required BookingModel booking,
    required DatabaseService databaseService,
  }) async {
    if (!_useLive) {
      final created = BookingModel(
        id: 'book_${DateTime.now().millisecondsSinceEpoch}',
        machineryId: booking.machineryId,
        machineryName: booking.machineryName,
        machineryCategory: booking.machineryCategory,
        farmerId: booking.farmerId,
        farmerName: booking.farmerName,
        farmerPhone: booking.farmerPhone,
        vendorId: booking.vendorId,
        vendorName: booking.vendorName,
        startDate: booking.startDate,
        endDate: booking.endDate,
        farmerLocation: booking.farmerLocation,
        agriculturalActivity: booking.agriculturalActivity,
        notes: booking.notes,
        status: AppConstants.statusPending,
        estimatedCost: booking.estimatedCost,
        pricePerDay: booking.pricePerDay,
        createdAt: DateTime.now(),
      );
      _demoBookings.insert(0, created);
    } else {
      final doc = _db.collection(AppConstants.colBookings).doc();
      final data = booking.toMap();
      data['id'] = doc.id;
      data['status'] = AppConstants.statusPending;
      data['createdAt'] = FieldValue.serverTimestamp();
      data['updatedAt'] = FieldValue.serverTimestamp();
      await doc.set(data);
    }

    // Notify the vendor of the incoming request.
    await databaseService.createNotification(
      userId: booking.vendorId,
      title: 'New Booking Request',
      message:
          '${booking.farmerName} requested ${booking.machineryName} for ${booking.agriculturalActivity}.',
      type: 'booking',
    );
    notifyListeners();
  }

  Future<void> updateBookingStatus({
    required BookingModel booking,
    required String newStatus,
    required DatabaseService databaseService,
  }) async {
    if (!_useLive) {
      final idx = _demoBookings.indexWhere((b) => b.id == booking.id);
      if (idx != -1) {
        _demoBookings[idx] = _demoBookings[idx].copyWith(
          status: newStatus,
          updatedAt: DateTime.now(),
        );
      }
    } else {
      await _db.collection(AppConstants.colBookings).doc(booking.id).update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    // Notify the farmer about booking status updates.
    await databaseService.createNotification(
      userId: booking.farmerId,
      title: 'Booking $newStatus',
      message:
          'Your booking for ${booking.machineryName} is now marked as "$newStatus".',
      type: 'status',
    );
    notifyListeners();
  }
}
