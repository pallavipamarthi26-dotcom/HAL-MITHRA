import 'user_model.dart';

/// Represents a GPS & sensor reading sent by an ESP8266 NodeMCU hardware unit.
/// Hardware sensors supported:
/// - u-blox NEO-6M GPS module (latitude, longitude, locationLabel)
/// - DHT22 sensor (temperature, humidity)
/// - Vibration sensor (vibrationStatus, vibrationDetected)
/// - MPU6050 Gyroscope (tiltAngle)
/// - RTC module (lastUpdated)
class SensorDataModel {
  /// Maximum age for a telemetry packet to be considered live/connected.
  static const Duration freshnessThreshold = Duration(minutes: 5);

  final String deviceId;
  final String machineryId;
  final String machineryName;
  final String vendorId;
  final bool isRegistered;
  final bool isBackendAuthenticated;
  final double? latitude;
  final double? longitude;
  final String? locationLabel;
  final double? temperatureC;
  final double? humidityPercent;
  final String? vibrationStatus; // Normal, Moderate, High
  final bool? vibrationDetected;
  final double? tiltAngle; // From MPU6050 gyroscope (degrees)
  final String? workingStatus; // Running, Idle, Stopped, Maintenance
  final bool isOnline;
  final bool isSampleData;
  final DateTime? lastUpdated;

  const SensorDataModel({
    required this.deviceId,
    required this.machineryId,
    required this.machineryName,
    this.vendorId = '',
    this.isRegistered = false,
    this.isBackendAuthenticated = false,
    this.latitude,
    this.longitude,
    this.locationLabel,
    this.temperatureC,
    this.humidityPercent,
    this.vibrationStatus,
    this.vibrationDetected,
    this.tiltAngle,
    this.workingStatus,
    required this.isOnline,
    this.isSampleData = false,
    this.lastUpdated,
  });

  bool get hasGpsFix {
    final lat = latitude;
    final lon = longitude;
    if (lat == null || lon == null) return false;
    if (!lat.isFinite || !lon.isFinite) return false;
    if (lat == 0.0 && lon == 0.0) return false;
    return lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180;
  }

  bool get hasTemperature => temperatureC != null && temperatureC!.isFinite;
  bool get hasHumidity => humidityPercent != null && humidityPercent!.isFinite;
  bool get hasVibration =>
      vibrationStatus != null && vibrationStatus!.trim().isNotEmpty;
  bool get hasGyro => tiltAngle != null && tiltAngle!.isFinite;
  bool get hasWorkingStatus =>
      workingStatus != null && workingStatus!.trim().isNotEmpty;

  bool get hasAnyValidReading =>
      hasGpsFix ||
      hasTemperature ||
      hasHumidity ||
      hasVibration ||
      hasGyro ||
      hasWorkingStatus;

  /// Checks whether the last telemetry update is within [freshnessThreshold].
  bool isFreshAt(DateTime now) {
    final updated = lastUpdated;
    if (updated == null) return false;
    if (updated.isAfter(now.add(const Duration(minutes: 2)))) return false;
    return now.difference(updated) <= freshnessThreshold;
  }

  /// Validates that a hardware unit is registered, associated with machinery,
  /// authenticated by the backend, sending valid readings, and fresh.
  bool isDeviceConnectedAt(
    DateTime now, {
    Set<String>? validMachineryIds,
  }) {
    if (isSampleData) return false;
    if (deviceId.trim().isEmpty || machineryId.trim().isEmpty) return false;
    if (validMachineryIds != null && !validMachineryIds.contains(machineryId)) {
      return false;
    }
    if (!isRegistered || !isBackendAuthenticated) return false;
    if (!isOnline) return false;
    if (!hasAnyValidReading) return false;
    return isFreshAt(now);
  }

  Map<String, dynamic> toMap() {
    return {
      'deviceId': deviceId,
      'machineryId': machineryId,
      'machineryName': machineryName,
      'vendorId': vendorId,
      'isRegistered': isRegistered,
      'isBackendAuthenticated': isBackendAuthenticated,
      'latitude': latitude,
      'longitude': longitude,
      'locationLabel': locationLabel,
      'temperatureC': temperatureC,
      'humidityPercent': humidityPercent,
      'vibrationStatus': vibrationStatus,
      'vibrationDetected': vibrationDetected,
      'tiltAngle': tiltAngle,
      'workingStatus': workingStatus,
      'isOnline': isOnline,
      'isSampleData': isSampleData,
      'lastUpdated': lastUpdated?.toIso8601String(),
    };
  }

  factory SensorDataModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final rawVibStatus = map['vibrationStatus']?.toString().trim();
    final rawWorking = map['workingStatus']?.toString().trim();
    final rawLoc = map['locationLabel']?.toString().trim();

    return SensorDataModel(
      deviceId: (id ?? map['deviceId'] ?? '').toString().trim(),
      machineryId: (map['machineryId'] ?? '').toString().trim(),
      machineryName:
          (map['machineryName'] ?? 'Registered Machinery').toString().trim(),
      vendorId: (map['vendorId'] ?? '').toString().trim(),
      isRegistered: map['isRegistered'] == true,
      isBackendAuthenticated: map['isBackendAuthenticated'] == true ||
          map['authenticated'] == true,
      latitude: _toNullableDouble(map['latitude']),
      longitude: _toNullableDouble(map['longitude']),
      locationLabel:
          (rawLoc == null || rawLoc.isEmpty) ? null : rawLoc,
      temperatureC: _toNullableDouble(map['temperatureC'] ?? map['temperature']),
      humidityPercent:
          _toNullableDouble(map['humidityPercent'] ?? map['humidity']),
      vibrationStatus:
          (rawVibStatus == null || rawVibStatus.isEmpty) ? null : rawVibStatus,
      vibrationDetected: map['vibrationDetected'] is bool
          ? map['vibrationDetected'] as bool
          : null,
      tiltAngle: _toNullableDouble(map['tiltAngle']),
      workingStatus:
          (rawWorking == null || rawWorking.isEmpty) ? null : rawWorking,
      isOnline: map['isOnline'] == true,
      isSampleData: map['isSampleData'] == true,
      lastUpdated: parseDateTime(map['lastUpdated']),
    );
  }

  static double? _toNullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString().trim());
  }
}
