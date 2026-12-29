import 'user_model.dart';

/// Represents a machinery rental booking requested by a farmer.
class BookingModel {
  final String id;
  final String machineryId;
  final String machineryName;
  final String machineryCategory;
  final String farmerId;
  final String farmerName;
  final String farmerPhone;
  final String vendorId;
  final String vendorName;
  final DateTime startDate;
  final DateTime endDate;
  final String farmerLocation;
  final String agriculturalActivity;
  final String notes;
  final String status; // Pending, Accepted, Rejected, In Progress, Completed, Cancelled
  final double estimatedCost;
  final double pricePerDay;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const BookingModel({
    required this.id,
    required this.machineryId,
    required this.machineryName,
    required this.machineryCategory,
    required this.farmerId,
    required this.farmerName,
    required this.farmerPhone,
    required this.vendorId,
    required this.vendorName,
    required this.startDate,
    required this.endDate,
    required this.farmerLocation,
    required this.agriculturalActivity,
    this.notes = '',
    required this.status,
    required this.estimatedCost,
    required this.pricePerDay,
    required this.createdAt,
    this.updatedAt,
  });

  int get totalDays {
    final diff = endDate.difference(startDate).inDays + 1;
    return diff < 1 ? 1 : diff;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'machineryId': machineryId,
      'machineryName': machineryName,
      'machineryCategory': machineryCategory,
      'farmerId': farmerId,
      'farmerName': farmerName,
      'farmerPhone': farmerPhone,
      'vendorId': vendorId,
      'vendorName': vendorName,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'farmerLocation': farmerLocation,
      'agriculturalActivity': agriculturalActivity,
      'notes': notes,
      'status': status,
      'estimatedCost': estimatedCost,
      'pricePerDay': pricePerDay,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': (updatedAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory BookingModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return BookingModel(
      id: (id ?? map['id'] ?? '').toString(),
      machineryId: (map['machineryId'] ?? '').toString(),
      machineryName: (map['machineryName'] ?? '').toString(),
      machineryCategory: (map['machineryCategory'] ?? '').toString(),
      farmerId: (map['farmerId'] ?? '').toString(),
      farmerName: (map['farmerName'] ?? '').toString(),
      farmerPhone: (map['farmerPhone'] ?? '').toString(),
      vendorId: (map['vendorId'] ?? '').toString(),
      vendorName: (map['vendorName'] ?? '').toString(),
      startDate: parseDateTime(map['startDate']) ?? DateTime.now(),
      endDate: parseDateTime(map['endDate']) ?? DateTime.now(),
      farmerLocation: (map['farmerLocation'] ?? '').toString(),
      agriculturalActivity: (map['agriculturalActivity'] ?? '').toString(),
      notes: (map['notes'] ?? '').toString(),
      status: (map['status'] ?? 'Pending').toString(),
      estimatedCost: (map['estimatedCost'] is num)
          ? (map['estimatedCost'] as num).toDouble()
          : double.tryParse(map['estimatedCost']?.toString() ?? '') ?? 0.0,
      pricePerDay: (map['pricePerDay'] is num)
          ? (map['pricePerDay'] as num).toDouble()
          : double.tryParse(map['pricePerDay']?.toString() ?? '') ?? 0.0,
      createdAt: parseDateTime(map['createdAt']) ?? DateTime.now(),
      updatedAt: parseDateTime(map['updatedAt']),
    );
  }

  BookingModel copyWith({
    String? status,
    DateTime? updatedAt,
  }) {
    return BookingModel(
      id: id,
      machineryId: machineryId,
      machineryName: machineryName,
      machineryCategory: machineryCategory,
      farmerId: farmerId,
      farmerName: farmerName,
      farmerPhone: farmerPhone,
      vendorId: vendorId,
      vendorName: vendorName,
      startDate: startDate,
      endDate: endDate,
      farmerLocation: farmerLocation,
      agriculturalActivity: agriculturalActivity,
      notes: notes,
      status: status ?? this.status,
      estimatedCost: estimatedCost,
      pricePerDay: pricePerDay,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
