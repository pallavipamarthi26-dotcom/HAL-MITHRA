import 'user_model.dart';

/// Maintenance record logged by a vendor for a specific agricultural machine.
class MaintenanceModel {
  final String id;
  final String vendorId;
  final String machineryId;
  final String machineryName;
  final DateTime serviceDate;
  final String details;
  final String condition; // Excellent, Good, Needs Attention, Under Repair
  final DateTime nextServiceDate;
  final DateTime createdAt;

  const MaintenanceModel({
    required this.id,
    required this.vendorId,
    required this.machineryId,
    required this.machineryName,
    required this.serviceDate,
    required this.details,
    required this.condition,
    required this.nextServiceDate,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vendorId': vendorId,
      'machineryId': machineryId,
      'machineryName': machineryName,
      'serviceDate': serviceDate.toIso8601String(),
      'details': details,
      'condition': condition,
      'nextServiceDate': nextServiceDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MaintenanceModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return MaintenanceModel(
      id: (id ?? map['id'] ?? '').toString(),
      vendorId: (map['vendorId'] ?? '').toString(),
      machineryId: (map['machineryId'] ?? '').toString(),
      machineryName: (map['machineryName'] ?? '').toString(),
      serviceDate: parseDateTime(map['serviceDate']) ?? DateTime.now(),
      details: (map['details'] ?? '').toString(),
      condition: (map['condition'] ?? 'Good').toString(),
      nextServiceDate: parseDateTime(map['nextServiceDate']) ??
          DateTime.now().add(const Duration(days: 90)),
      createdAt: parseDateTime(map['createdAt']) ?? DateTime.now(),
    );
  }
}
