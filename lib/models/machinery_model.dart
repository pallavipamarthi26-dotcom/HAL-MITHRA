import 'user_model.dart';

/// Represents an agricultural machine listed by a Vendor or CHC.
class MachineryModel {
  final String id;
  final String vendorId;
  final String vendorName;
  final String organizationName;
  final String name;
  final String category;
  final String model;
  final String description;
  final String specifications;
  final List<String> suitableActivities;
  final double pricePerHour;
  final double pricePerDay;
  final String village;
  final String district;
  final String state;
  final bool isAvailable;
  final bool isApproved;
  final String imageUrl;
  final String deviceId; // Linked ESP8266 NodeMCU device ID (optional)
  final DateTime createdAt;

  const MachineryModel({
    required this.id,
    required this.vendorId,
    required this.vendorName,
    this.organizationName = '',
    required this.name,
    required this.category,
    required this.model,
    required this.description,
    this.specifications = '',
    this.suitableActivities = const [],
    required this.pricePerHour,
    required this.pricePerDay,
    required this.village,
    required this.district,
    this.state = '',
    this.isAvailable = true,
    this.isApproved = true,
    this.imageUrl = '',
    this.deviceId = '',
    required this.createdAt,
  });

  String get locationText {
    final parts = [village, district, state]
        .where((s) => s.trim().isNotEmpty)
        .toList();
    return parts.isEmpty ? 'Location not specified' : parts.join(', ');
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vendorId': vendorId,
      'vendorName': vendorName,
      'organizationName': organizationName,
      'name': name,
      'category': category,
      'model': model,
      'description': description,
      'specifications': specifications,
      'suitableActivities': suitableActivities,
      'pricePerHour': pricePerHour,
      'pricePerDay': pricePerDay,
      'village': village,
      'district': district,
      'state': state,
      'isAvailable': isAvailable,
      'isApproved': isApproved,
      'imageUrl': imageUrl,
      'deviceId': deviceId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MachineryModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final activitiesRaw = map['suitableActivities'];
    final activities = activitiesRaw is List
        ? activitiesRaw.map((e) => e.toString()).toList()
        : <String>[];

    return MachineryModel(
      id: (id ?? map['id'] ?? '').toString(),
      vendorId: (map['vendorId'] ?? '').toString(),
      vendorName: (map['vendorName'] ?? 'Vendor').toString(),
      organizationName: (map['organizationName'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      category: (map['category'] ?? 'Other Agricultural Equipment').toString(),
      model: (map['model'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      specifications: (map['specifications'] ?? '').toString(),
      suitableActivities: activities,
      pricePerHour: _toDouble(map['pricePerHour']),
      pricePerDay: _toDouble(map['pricePerDay']),
      village: (map['village'] ?? '').toString(),
      district: (map['district'] ?? '').toString(),
      state: (map['state'] ?? '').toString(),
      isAvailable: map['isAvailable'] != false,
      isApproved: map['isApproved'] != false,
      imageUrl: (map['imageUrl'] ?? '').toString(),
      deviceId: (map['deviceId'] ?? '').toString(),
      createdAt: parseDateTime(map['createdAt']) ?? DateTime.now(),
    );
  }

  MachineryModel copyWith({
    String? name,
    String? category,
    String? model,
    String? description,
    String? specifications,
    List<String>? suitableActivities,
    double? pricePerHour,
    double? pricePerDay,
    String? village,
    String? district,
    String? state,
    bool? isAvailable,
    bool? isApproved,
    String? imageUrl,
    String? deviceId,
  }) {
    return MachineryModel(
      id: id,
      vendorId: vendorId,
      vendorName: vendorName,
      organizationName: organizationName,
      name: name ?? this.name,
      category: category ?? this.category,
      model: model ?? this.model,
      description: description ?? this.description,
      specifications: specifications ?? this.specifications,
      suitableActivities: suitableActivities ?? this.suitableActivities,
      pricePerHour: pricePerHour ?? this.pricePerHour,
      pricePerDay: pricePerDay ?? this.pricePerDay,
      village: village ?? this.village,
      district: district ?? this.district,
      state: state ?? this.state,
      isAvailable: isAvailable ?? this.isAvailable,
      isApproved: isApproved ?? this.isApproved,
      imageUrl: imageUrl ?? this.imageUrl,
      deviceId: deviceId ?? this.deviceId,
      createdAt: createdAt,
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }
}
