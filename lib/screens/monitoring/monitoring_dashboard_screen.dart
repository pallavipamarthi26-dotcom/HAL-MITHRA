import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../models/sensor_model.dart';
import '../../services/database_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/agri_background.dart';
import '../../widgets/demo_banner.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

/// GPS & IoT Machinery Monitoring Dashboard.
///
/// Designed for ESP8266 NodeMCU hardware with:
/// - u-blox NEO-6M GPS module
/// - DHT22 temperature & humidity sensor
/// - Vibration sensor
/// - Gyroscope (tilt angle)
/// - RTC module (timestamp)
/// - OLED display
///
/// Uses OpenStreetMap via flutter_map (FREE, no paid API key required).
/// Clearly labels sample data whenever real ESP8266 readings are absent.
class MonitoringDashboardScreen extends StatefulWidget {
  final bool embedded;

  const MonitoringDashboardScreen({super.key, this.embedded = false});

  @override
  State<MonitoringDashboardScreen> createState() =>
      _MonitoringDashboardScreenState();
}

class _MonitoringDashboardScreenState extends State<MonitoringDashboardScreen> {
  final MapController _mapController = MapController();
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseService>();

    final content = StreamBuilder<List<SensorDataModel>>(
      stream: db.streamSensorReadings(includeDemoFallback: true),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget(message: 'Loading monitoring data...');
        }
        final devices = snapshot.data ?? [];
        if (devices.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.sensors_off,
            title: 'No monitoring devices registered',
            subtitle:
                'Connect your ESP8266 NodeMCU unit using docs/ESP8266_INTEGRATION.md.',
          );
        }

        if (_selectedIndex >= devices.length) _selectedIndex = 0;
        final selected = devices[_selectedIndex];
        final isSample = devices.any((d) => d.isSampleData);
        final isWide = MediaQuery.of(context).size.width >= 950;
        final timeFmt = DateFormat('dd MMM yyyy, hh:mm:ss a');

        final mapCard = Container(
          height: 360,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(selected.latitude, selected.longitude),
              initialZoom: 12.5,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.halamitra.app',
              ),
              MarkerLayer(
                markers: devices.asMap().entries.map((entry) {
                  final i = entry.key;
                  final d = entry.value;
                  final active = i == _selectedIndex;
                  return Marker(
                    point: LatLng(d.latitude, d.longitude),
                    width: active ? 52 : 42,
                    height: active ? 52 : 42,
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedIndex = i),
                      child: Container(
                        decoration: BoxDecoration(
                          color: d.isOnline
                              ? (active
                                  ? AppColors.primaryDark
                                  : AppColors.primary)
                              : AppColors.error,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.agriculture,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );

        final deviceList = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Connected Hardware Units',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            ...devices.asMap().entries.map((entry) {
              final i = entry.key;
              final d = entry.value;
              final isSelected = i == _selectedIndex;
              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                color: isSelected ? AppColors.softGreen : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: ListTile(
                  onTap: () {
                    setState(() => _selectedIndex = i);
                    _mapController.move(
                      LatLng(d.latitude, d.longitude),
                      13.0,
                    );
                  },
                  leading: CircleAvatar(
                    backgroundColor: d.isOnline
                        ? AppColors.successBg
                        : AppColors.errorBg,
                    child: Icon(
                      Icons.sensors,
                      color: d.isOnline ? AppColors.success : AppColors.error,
                    ),
                  ),
                  title: Text(
                    d.machineryName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    'Device: ${d.deviceId}\n${d.isSampleData ? "SAMPLE DEMO DATA" : "Live Firestore Data"}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: StatusBadge.fromStatus(
                    d.isOnline ? 'Online' : 'Offline',
                  ),
                ),
              );
            }),
          ],
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'GPS & Machinery Health Monitoring',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      StatusBadge(
                        text: isSample
                            ? 'DEMONSTRATION DATA'
                            : 'LIVE FIREBASE DATA',
                        color: isSample ? AppColors.warning : AppColors.success,
                        backgroundColor: isSample
                            ? AppColors.warningBg
                            : AppColors.successBg,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (isSample)
                    const DemoBanner(
                      customMessage:
                          'DEMONSTRATION MODE: No live ESP8266 sensor records found in Firestore yet. '
                          'The coordinates, temperature, humidity, vibration, and tilt readings below '
                          'are SAMPLE data for project demonstration. Follow docs/ESP8266_INTEGRATION.md '
                          'to send real NodeMCU telemetry.',
                    ),
                  const SizedBox(height: 16),

                  // Sensor KPI Cards for selected machine
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 900
                          ? 4
                          : constraints.maxWidth >= 520
                              ? 2
                              : 1;
                      final w = (constraints.maxWidth - (cols - 1) * 12) / cols;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SizedBox(
                            width: w,
                            child: _SensorMetricCard(
                              icon: Icons.thermostat,
                              label: 'Temperature (DHT22)',
                              value:
                                  '${selected.temperatureC.toStringAsFixed(1)} °C',
                              color: AppColors.warning,
                            ),
                          ),
                          SizedBox(
                            width: w,
                            child: _SensorMetricCard(
                              icon: Icons.water_drop_outlined,
                              label: 'Humidity (DHT22)',
                              value:
                                  '${selected.humidityPercent.toStringAsFixed(1)} %',
                              color: AppColors.info,
                            ),
                          ),
                          SizedBox(
                            width: w,
                            child: _SensorMetricCard(
                              icon: Icons.vibration,
                              label: 'Vibration Sensor',
                              value: selected.vibrationStatus,
                              color: selected.vibrationDetected
                                  ? AppColors.warning
                                  : AppColors.success,
                            ),
                          ),
                          SizedBox(
                            width: w,
                            child: _SensorMetricCard(
                              icon: Icons.screen_rotation,
                              label: 'Working / Tilt (Gyro)',
                              value:
                                  '${selected.workingStatus} • ${selected.tiltAngle.toStringAsFixed(1)}°',
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Coordinates & connection details bar
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Wrap(
                      spacing: 20,
                      runSpacing: 10,
                      children: [
                        _inlineInfo(Icons.gps_fixed, 'Latitude',
                            selected.latitude.toStringAsFixed(6)),
                        _inlineInfo(Icons.explore_outlined, 'Longitude',
                            selected.longitude.toStringAsFixed(6)),
                        _inlineInfo(Icons.location_on_outlined, 'GPS Location',
                            selected.locationLabel),
                        _inlineInfo(Icons.schedule, 'Last Updated (RTC)',
                            timeFmt.format(selected.lastUpdated)),
                        _inlineInfo(
                          Icons.wifi,
                          'Device Status',
                          selected.isOnline ? 'Connected' : 'Offline',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Map + Device selector
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 7, child: mapCard),
                        const SizedBox(width: 18),
                        Expanded(flex: 4, child: deviceList),
                      ],
                    )
                  else ...[
                    mapCard,
                    const SizedBox(height: 18),
                    deviceList,
                  ],
                  const SizedBox(height: 18),

                  // Hardware readiness card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.softGreen,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.memory, color: AppColors.primaryDark),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'ESP8266 Cloud Integration Ready: Never place Firebase Admin private keys inside Flutter app code. '
                            'Your NodeMCU sends JSON telemetry securely to Cloud Firestore / a secure HTTPS Cloud Function endpoint. '
                            'Complete sample wiring & Arduino upload instructions are saved in docs/ESP8266_INTEGRATION.md.',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.45,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (widget.embedded) return content;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        surfaceTintColor: AppColors.primaryDark,
        title: const Text('GPS & Machinery Monitoring'),
      ),
      body: AgriBackground(landscapeOpacity: 0.22, child: content),
    );
  }

  Widget _inlineInfo(IconData icon, String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: AppColors.primary),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textMuted,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SensorMetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _SensorMetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
