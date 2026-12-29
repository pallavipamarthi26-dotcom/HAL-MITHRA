import 'package:flutter/material.dart';

/// Shared constant values used across HALA-MITRA.
class AppConstants {
  AppConstants._();

  static const String appName = 'HALA-MITRA';
  static const String tagline =
      'Smart Agricultural Machinery Rental & Monitoring Platform';

  // User roles
  static const String roleFarmer = 'farmer';
  static const String roleVendor = 'vendor';
  static const String roleAdmin = 'admin';

  // Machinery categories
  static const List<String> machineryCategories = [
    'Tractors',
    'Rotavators',
    'Cultivators',
    'Ploughs',
    'Seed Drills',
    'Harvesters',
    'Sprayers',
    'Other Agricultural Equipment',
  ];

  // Agricultural activities
  static const List<String> agriculturalActivities = [
    'Ploughing',
    'Tillage / Rotavation',
    'Cultivation',
    'Sowing / Seeding',
    'Harvesting',
    'Spraying / Pest Control',
    'Land Levelling',
    'Transportation',
    'Other',
  ];

  // Booking statuses
  static const String statusPending = 'Pending';
  static const String statusAccepted = 'Accepted';
  static const String statusRejected = 'Rejected';
  static const String statusInProgress = 'In Progress';
  static const String statusCompleted = 'Completed';
  static const String statusCancelled = 'Cancelled';

  static const List<String> bookingStatuses = [
    statusPending,
    statusAccepted,
    statusRejected,
    statusInProgress,
    statusCompleted,
    statusCancelled,
  ];

  // Machinery condition options
  static const List<String> machineryConditions = [
    'Excellent',
    'Good',
    'Needs Attention',
    'Under Repair',
  ];

  // Complaint statuses
  static const List<String> complaintStatuses = [
    'Open',
    'In Review',
    'Resolved',
  ];

  // Firestore collection names
  static const String colUsers = 'users';
  static const String colFarmers = 'farmers';
  static const String colVendors = 'vendors';
  static const String colMachinery = 'machinery';
  static const String colBookings = 'bookings';
  static const String colNotifications = 'notifications';
  static const String colMaintenance = 'maintenance';
  static const String colSensorData = 'sensor_data';
  static const String colComplaints = 'complaints';

  // Responsive breakpoints
  static const double mobileBreakpoint = 650;
  static const double tabletBreakpoint = 1050;

  // Helpful contact info (edit with your own team details)
  static const String supportEmail = 'support@halamitra.example';
  static const String supportPhone = '+91 98765 43210';
  static const String supportLocation = 'e-Yantra Project Lab, India';

  /// Simple icon helper for machinery categories.
  static IconData categoryIcon(String category) {
    switch (category) {
      case 'Tractors':
        return Icons.agriculture;
      case 'Rotavators':
        return Icons.settings_suggest;
      case 'Cultivators':
        return Icons.grass;
      case 'Ploughs':
        return Icons.landscape;
      case 'Seed Drills':
        return Icons.grain;
      case 'Harvesters':
        return Icons.eco;
      case 'Sprayers':
        return Icons.water_drop;
      default:
        return Icons.handyman;
    }
  }
}
