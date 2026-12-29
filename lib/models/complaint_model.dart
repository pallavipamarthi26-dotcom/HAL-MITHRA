import 'user_model.dart';

/// Represents a complaint or dispute submitted by a user and reviewed by Admin.
class ComplaintModel {
  final String id;
  final String userId;
  final String userName;
  final String userRole;
  final String subject;
  final String description;
  final String status; // Open, In Review, Resolved
  final String adminRemarks;
  final DateTime createdAt;

  const ComplaintModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userRole,
    required this.subject,
    required this.description,
    this.status = 'Open',
    this.adminRemarks = '',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userRole': userRole,
      'subject': subject,
      'description': description,
      'status': status,
      'adminRemarks': adminRemarks,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ComplaintModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return ComplaintModel(
      id: (id ?? map['id'] ?? '').toString(),
      userId: (map['userId'] ?? '').toString(),
      userName: (map['userName'] ?? 'User').toString(),
      userRole: (map['userRole'] ?? 'farmer').toString(),
      subject: (map['subject'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      status: (map['status'] ?? 'Open').toString(),
      adminRemarks: (map['adminRemarks'] ?? '').toString(),
      createdAt: parseDateTime(map['createdAt']) ?? DateTime.now(),
    );
  }

  ComplaintModel copyWith({
    String? status,
    String? adminRemarks,
  }) {
    return ComplaintModel(
      id: id,
      userId: userId,
      userName: userName,
      userRole: userRole,
      subject: subject,
      description: description,
      status: status ?? this.status,
      adminRemarks: adminRemarks ?? this.adminRemarks,
      createdAt: createdAt,
    );
  }
}
