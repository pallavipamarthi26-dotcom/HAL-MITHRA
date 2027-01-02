import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import '../models/complaint_model.dart';
import '../models/machinery_model.dart';
import '../models/maintenance_model.dart';
import '../models/notification_model.dart';
import '../models/sensor_model.dart';
import '../models/user_model.dart';
import '../utils/app_constants.dart';
import 'demo_data_service.dart';
import 'firebase_service.dart';

/// Unified data service for Cloud Firestore & Firebase Storage.
/// Automatically falls back to clearly labelled in-memory Demo Mode lists when
/// Firebase credentials have not been configured yet.
class DatabaseService extends ChangeNotifier {
  final List<AppUser> _demoUsers = DemoDataService.initialUsers();
  final List<MachineryModel> _demoMachinery = DemoDataService.initialMachinery();
  final List<MaintenanceModel> _demoMaintenance =
      DemoDataService.initialMaintenance();
  final List<AppNotification> _demoNotifications =
      DemoDataService.initialNotifications();
  final List<ComplaintModel> _demoComplaints =
      DemoDataService.initialComplaints();

  bool get _useLive => FirebaseService.isInitialized;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  // ---------------- MACHINERY ----------------

  Future<List<MachineryModel>> getMachinery({String? vendorId}) async {
    if (!_useLive) {
      if (vendorId == null) return List.unmodifiable(_demoMachinery);
      return _demoMachinery.where((m) => m.vendorId == vendorId).toList();
    }

    Query<Map<String, dynamic>> query = _db.collection(AppConstants.colMachinery);
    if (vendorId != null) {
      query = query.where('vendorId', isEqualTo: vendorId);
    }
    final snap = await query.get();
    return snap.docs
        .map((d) => MachineryModel.fromMap(d.data(), id: d.id))
        .toList();
  }

  /// Upload a machinery photograph to Firebase Storage (works on Web & mobile).
  /// Returns null when running in Demo Mode.
  Future<String?> uploadMachineryImage({
    required Uint8List bytes,
    required String fileName,
    required String vendorId,
  }) async {
    if (!_useLive) return null;
    final cleanName = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
    final ref = FirebaseStorage.instance
        .ref()
        .child('machinery_images/$vendorId/$cleanName');
    final task = await ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return task.ref.getDownloadURL();
  }

  Future<void> addMachinery(MachineryModel machinery) async {
    if (!_useLive) {
      final newItem = MachineryModel(
        id: 'mach_${DateTime.now().millisecondsSinceEpoch}',
        vendorId: machinery.vendorId,
        vendorName: machinery.vendorName,
        organizationName: machinery.organizationName,
        name: machinery.name,
        category: machinery.category,
        model: machinery.model,
        description: machinery.description,
        specifications: machinery.specifications,
        suitableActivities: machinery.suitableActivities,
        pricePerHour: machinery.pricePerHour,
        pricePerDay: machinery.pricePerDay,
        village: machinery.village,
        district: machinery.district,
        state: machinery.state,
        isAvailable: machinery.isAvailable,
        isApproved: machinery.isApproved,
        imageUrl: machinery.imageUrl,
        deviceId: machinery.deviceId,
        createdAt: DateTime.now(),
      );
      _demoMachinery.insert(0, newItem);
      notifyListeners();
      return;
    }

    final doc = _db.collection(AppConstants.colMachinery).doc();
    final data = machinery.toMap();
    data['id'] = doc.id;
    data['createdAt'] = FieldValue.serverTimestamp();
    await doc.set(data);
    notifyListeners();
  }

  Future<void> updateMachinery(MachineryModel machinery) async {
    if (!_useLive) {
      final idx = _demoMachinery.indexWhere((m) => m.id == machinery.id);
      if (idx != -1) {
        _demoMachinery[idx] = machinery;
        notifyListeners();
      }
      return;
    }
    final data = machinery.toMap();
    // Never allow changing document ownership via edit.
    data.remove('vendorId');
    data.remove('createdAt');
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _db
        .collection(AppConstants.colMachinery)
        .doc(machinery.id)
        .update(data);
    notifyListeners();
  }

  Future<void> updateMachineryApproval(String id, bool isApproved) async {
    if (!_useLive) {
      final idx = _demoMachinery.indexWhere((m) => m.id == id);
      if (idx != -1) {
        _demoMachinery[idx] =
            _demoMachinery[idx].copyWith(isApproved: isApproved);
        notifyListeners();
      }
      return;
    }
    await _db.collection(AppConstants.colMachinery).doc(id).update({
      'isApproved': isApproved,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    notifyListeners();
  }

  Future<void> updateMachineryAvailability(String id, bool isAvailable) async {
    if (!_useLive) {
      final idx = _demoMachinery.indexWhere((m) => m.id == id);
      if (idx != -1) {
        _demoMachinery[idx] =
            _demoMachinery[idx].copyWith(isAvailable: isAvailable);
        notifyListeners();
      }
      return;
    }
    await _db.collection(AppConstants.colMachinery).doc(id).update({
      'isAvailable': isAvailable,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    notifyListeners();
  }

  Future<void> deleteMachinery(String id) async {
    if (!_useLive) {
      _demoMachinery.removeWhere((m) => m.id == id);
      notifyListeners();
      return;
    }
    await _db.collection(AppConstants.colMachinery).doc(id).delete();
    notifyListeners();
  }

  // ---------------- USERS (ADMIN) ----------------

  Future<List<AppUser>> getAllUsers() async {
    if (!_useLive) return List.unmodifiable(_demoUsers);
    final snap = await _db.collection(AppConstants.colUsers).get();
    return snap.docs.map((d) => AppUser.fromMap(d.data(), id: d.id)).toList();
  }

  Future<void> setVendorVerified(String uid, bool verified) async {
    if (!_useLive) {
      final idx = _demoUsers.indexWhere((u) => u.uid == uid);
      if (idx != -1) {
        _demoUsers[idx] = _demoUsers[idx].copyWith(isVerified: verified);
        notifyListeners();
      }
      return;
    }
    await _db.collection(AppConstants.colUsers).doc(uid).update({
      'isVerified': verified,
    });
    await _db.collection(AppConstants.colVendors).doc(uid).set(
      {'isVerified': verified},
      SetOptions(merge: true),
    );
    notifyListeners();
  }

  Future<void> setUserActive(String uid, bool active) async {
    if (!_useLive) {
      final idx = _demoUsers.indexWhere((u) => u.uid == uid);
      if (idx != -1) {
        _demoUsers[idx] = _demoUsers[idx].copyWith(isActive: active);
        notifyListeners();
      }
      return;
    }
    await _db.collection(AppConstants.colUsers).doc(uid).update({
      'isActive': active,
    });
    notifyListeners();
  }

  // ---------------- MAINTENANCE ----------------

  Future<List<MaintenanceModel>> getMaintenanceRecords(
      {String? vendorId}) async {
    if (!_useLive) {
      if (vendorId == null) return List.unmodifiable(_demoMaintenance);
      return _demoMaintenance.where((r) => r.vendorId == vendorId).toList();
    }
    Query<Map<String, dynamic>> q = _db.collection(AppConstants.colMaintenance);
    if (vendorId != null) {
      q = q.where('vendorId', isEqualTo: vendorId);
    }
    final snap = await q.get();
    return snap.docs
        .map((d) => MaintenanceModel.fromMap(d.data(), id: d.id))
        .toList();
  }

  Future<void> addMaintenanceRecord(MaintenanceModel record) async {
    if (!_useLive) {
      _demoMaintenance.insert(
        0,
        MaintenanceModel(
          id: 'maint_${DateTime.now().millisecondsSinceEpoch}',
          vendorId: record.vendorId,
          machineryId: record.machineryId,
          machineryName: record.machineryName,
          serviceDate: record.serviceDate,
          details: record.details,
          condition: record.condition,
          nextServiceDate: record.nextServiceDate,
          createdAt: DateTime.now(),
        ),
      );
      notifyListeners();
      return;
    }
    final doc = _db.collection(AppConstants.colMaintenance).doc();
    final data = record.toMap();
    data['id'] = doc.id;
    data['createdAt'] = FieldValue.serverTimestamp();
    await doc.set(data);
    notifyListeners();
  }

  // ---------------- NOTIFICATIONS ----------------

  Future<List<AppNotification>> getNotifications(String userId) async {
    if (!_useLive) {
      return _demoNotifications
          .where((n) => n.userId == userId || n.userId == 'all')
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    final snap = await _db
        .collection(AppConstants.colNotifications)
        .where('userId', isEqualTo: userId)
        .get();
    final list = snap.docs
        .map((d) => AppNotification.fromMap(d.data(), id: d.id))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> createNotification({
    required String userId,
    required String title,
    required String message,
    String type = 'booking',
  }) async {
    if (!_useLive) {
      _demoNotifications.insert(
        0,
        AppNotification(
          id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
          userId: userId,
          title: title,
          message: message,
          type: type,
          isRead: false,
          createdAt: DateTime.now(),
        ),
      );
      notifyListeners();
      return;
    }
    final doc = _db.collection(AppConstants.colNotifications).doc();
    await doc.set({
      'id': doc.id,
      'userId': userId,
      'title': title,
      'message': message,
      'type': type,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    notifyListeners();
  }

  Future<void> markNotificationRead(String id) async {
    if (!_useLive) {
      final idx = _demoNotifications.indexWhere((n) => n.id == id);
      if (idx != -1) {
        _demoNotifications[idx] = _demoNotifications[idx].copyWith(isRead: true);
        notifyListeners();
      }
      return;
    }
    await _db
        .collection(AppConstants.colNotifications)
        .doc(id)
        .update({'isRead': true});
    notifyListeners();
  }

  // ---------------- COMPLAINTS ----------------

  Future<List<ComplaintModel>> getComplaints({String? userId}) async {
    if (!_useLive) {
      if (userId == null) return List.unmodifiable(_demoComplaints);
      return _demoComplaints.where((c) => c.userId == userId).toList();
    }
    Query<Map<String, dynamic>> q = _db.collection(AppConstants.colComplaints);
    if (userId != null) {
      q = q.where('userId', isEqualTo: userId);
    }
    final snap = await q.get();
    return snap.docs
        .map((d) => ComplaintModel.fromMap(d.data(), id: d.id))
        .toList();
  }

  Future<void> submitComplaint(ComplaintModel complaint) async {
    if (!_useLive) {
      _demoComplaints.insert(
        0,
        ComplaintModel(
          id: 'comp_${DateTime.now().millisecondsSinceEpoch}',
          userId: complaint.userId,
          userName: complaint.userName,
          userRole: complaint.userRole,
          subject: complaint.subject,
          description: complaint.description,
          status: 'Open',
          createdAt: DateTime.now(),
        ),
      );
      notifyListeners();
      return;
    }
    final doc = _db.collection(AppConstants.colComplaints).doc();
    final data = complaint.toMap();
    data['id'] = doc.id;
    data['createdAt'] = FieldValue.serverTimestamp();
    await doc.set(data);
    notifyListeners();
  }

  Future<void> updateComplaintStatus(
    String id,
    String status,
    String remarks,
  ) async {
    if (!_useLive) {
      final idx = _demoComplaints.indexWhere((c) => c.id == id);
      if (idx != -1) {
        _demoComplaints[idx] = _demoComplaints[idx].copyWith(
          status: status,
          adminRemarks: remarks,
        );
        notifyListeners();
      }
      return;
    }
    await _db.collection(AppConstants.colComplaints).doc(id).update({
      'status': status,
      'adminRemarks': remarks,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    notifyListeners();
  }

  // ---------------- GPS & SENSOR MONITORING ----------------

  /// Returns real Firestore sensor documents for registered, non-sample devices.
  /// When [vendorId] is provided, only devices belonging to that vendor (or
  /// associated with that vendor's machinery) are returned.
  Future<List<SensorDataModel>> getSensorReadings({
    String? vendorId,
  }) async {
    if (!_useLive) return const [];
    try {
      Query<Map<String, dynamic>> query =
          _db.collection(AppConstants.colSensorData);
      if (vendorId != null && vendorId.isNotEmpty) {
        query = query.where('vendorId', isEqualTo: vendorId);
      }
      final snap = await query.get();
      return snap.docs
          .map((d) => SensorDataModel.fromMap(d.data(), id: d.id))
          .where((d) =>
              !d.isSampleData &&
              d.isRegistered &&
              d.deviceId.isNotEmpty &&
              d.machineryId.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('Could not read live sensor_data: $e');
      return const [];
    }
  }

  /// Real-time stream of registered hardware telemetry from Cloud Firestore.
  /// Never emits fabricated/sample readings. Vendors receive only their own
  /// machinery readings.
  Stream<List<SensorDataModel>> streamSensorReadings({
    String? vendorId,
  }) {
    if (!_useLive) {
      return Stream.value(const <SensorDataModel>[]);
    }
    Query<Map<String, dynamic>> query =
        _db.collection(AppConstants.colSensorData);
    if (vendorId != null && vendorId.isNotEmpty) {
      query = query.where('vendorId', isEqualTo: vendorId);
    }
    return query.snapshots().map((snap) {
      return snap.docs
          .map((d) => SensorDataModel.fromMap(d.data(), id: d.id))
          .where((d) =>
              !d.isSampleData &&
              d.isRegistered &&
              d.deviceId.isNotEmpty &&
              d.machineryId.isNotEmpty)
          .toList();
    });
  }
}
