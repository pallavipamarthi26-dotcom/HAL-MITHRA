/// Helper to safely convert Firestore Timestamp, DateTime, int, or ISO string
/// into a Dart [DateTime].
DateTime? parseDateTime(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  if (value is String) return DateTime.tryParse(value);
  // Handles cloud_firestore Timestamp without forcing a hard import here.
  try {
    final dynamic result = value.toDate();
    if (result is DateTime) return result;
  } catch (_) {}
  return null;
}

/// Represents a registered HALA-MITRA user (Farmer, Vendor, or Admin).
/// IMPORTANT: Plain-text passwords are NEVER stored in this model or Firestore.
class AppUser {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String role; // 'farmer', 'vendor', 'admin'
  final String village;
  final String district;
  final String state;
  final String organizationName; // For Vendors / CHCs
  final String address; // For Vendors / CHCs
  final bool isVerified; // Admin verifies vendors
  final bool isActive;
  final DateTime createdAt;

  const AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    this.village = '',
    this.district = '',
    this.state = '',
    this.organizationName = '',
    this.address = '',
    this.isVerified = false,
    this.isActive = true,
    required this.createdAt,
  });

  bool get isFarmer => role == 'farmer';
  bool get isVendor => role == 'vendor';
  bool get isAdmin => role == 'admin';

  String get locationText {
    final parts = [village, district, state]
        .where((s) => s.trim().isNotEmpty)
        .toList();
    return parts.isEmpty ? 'Not specified' : parts.join(', ');
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'role': role,
      'village': village,
      'district': district,
      'state': state,
      'organizationName': organizationName,
      'address': address,
      'isVerified': isVerified,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map, {String? id}) {
    return AppUser(
      uid: (id ?? map['uid'] ?? '').toString(),
      fullName: (map['fullName'] ?? map['name'] ?? map['vendorName'] ?? '')
          .toString(),
      email: (map['email'] ?? '').toString(),
      phone: (map['phone'] ?? map['mobile'] ?? '').toString(),
      role: (map['role'] ?? 'farmer').toString(),
      village: (map['village'] ?? '').toString(),
      district: (map['district'] ?? '').toString(),
      state: (map['state'] ?? '').toString(),
      organizationName: (map['organizationName'] ?? map['chcName'] ?? '')
          .toString(),
      address: (map['address'] ?? '').toString(),
      isVerified: map['isVerified'] == true,
      isActive: map['isActive'] != false,
      createdAt: parseDateTime(map['createdAt']) ?? DateTime.now(),
    );
  }

  AppUser copyWith({
    String? fullName,
    String? phone,
    String? village,
    String? district,
    String? state,
    String? organizationName,
    String? address,
    bool? isVerified,
    bool? isActive,
  }) {
    return AppUser(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      role: role,
      village: village ?? this.village,
      district: district ?? this.district,
      state: state ?? this.state,
      organizationName: organizationName ?? this.organizationName,
      address: address ?? this.address,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }
}
