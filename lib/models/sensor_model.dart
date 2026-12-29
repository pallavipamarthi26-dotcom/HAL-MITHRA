import 'user_model.dart';

/// Represents a GPS & sensor reading sent by the ESP8266 NodeMCU hardware unit.
/// Hardware sensors supported:
/// - u-blox NEO-6M GPS module (latitude, longitude, locationLabel)
/// - DHT22 sensor (temperature, humidity)
/// - Vibration sensor (vibrationLevel / vibrationDetected)
/// - Gyroscope (tiltX, tiltY, tiltZ)
/// - RTC module (lastUpdated)
class SensorDataModel {
  final String deviceId;
  final String machineryId;
  final String machineryName;
  final double latitude;
  final double longitude;
  final String locationLabel;
  final double temperatureC;
  final double humidityPercent;
  final String vibrationStatus; // Normal, Moderate, High
  final bool vibrationDetected;
  final double tiltAngle; // From gyroscope (degrees)
  final String workingStatus; // Running, Idle, Stopped, Maintenance
  final bool isOnline;
  final bool isSampleData; // TRUE when clearly labelled as demonstration data
  final DateTime lastUpdated;

  const SensorDataModel({
    required this.deviceId,
    required this.machineryId,
    required this.machineryName,
    required this.latitude,
    required this.longitude,
    required this.locationLabel,
    required this.temperatureC,
    required this.humidityPercent,
    required this.vibrationStatus,
    required this.vibrationDetected,
    this.tiltAngle = 0.0,
    required this.workingStatus,
    required this.isOnline,
    this.isSampleData = false,
    required this.lastUpdated,
  });

  Map<String, dynamic> toMap() {
    return {
      'deviceId': deviceId,
      'machineryId': machineryId,
      'machineryName': machineryName,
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
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory SensorDataModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return SensorDataModel(
      deviceId: (id ?? map['deviceId'] ?? '').toString(),
      machineryId: (map['machineryId'] ?? '').toString(),
      machineryName: (map['machineryName'] ?? 'Unknown Machine').toString(),
      latitude: _toDouble(map['latitude']),
      longitude: _toDouble(map['longitude']),
      locationLabel: (map['locationLabel'] ?? 'GPS Coordinates').toString(),
      temperatureC: _toDouble(map['temperatureC'] ?? map['temperature']),
      humidityPercent: _toDouble(map['humidityPercent'] ?? map['humidity']),
      vibrationStatus: (map['vibrationStatus'] ?? 'Normal').toString(),
      vibrationDetected: map['vibrationDetected'] == true,
      tiltAngle: _toDouble(map['tiltAngle']),
      workingStatus: (map['workingStatus'] ?? 'Idle').toString(),
      isOnline: map['isOnline'] == true,
      isSampleData: map['isSampleData'] == true,
      lastUpdated: parseDateTime(map['lastUpdated']) ?? DateTime.now(),
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }
}
