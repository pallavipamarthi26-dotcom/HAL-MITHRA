import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../models/sensor_model.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_localizations.dart';
import '../../widgets/agri_background.dart';
import '../../widgets/language_switcher.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

/// GPS & IoT Machinery Monitoring Dashboard.
///
/// Designed for ESP8266 NodeMCU hardware with:
/// - u-blox NEO-6M GPS module
/// - DHT22 temperature & humidity sensor
/// - Vibration sensor
/// - MPU6050 Gyroscope (tilt angle)
/// - RTC module (timestamp)
/// - OLED display
///
/// Displays ONLY actual registered hardware readings from Firestore.
/// When no hardware is connected, displays a clean green-and-white empty state
/// without fabricated coordinates, sample readings, or fake online statuses.
class MonitoringDashboardScreen extends StatefulWidget {
  final bool embedded;

  /// Optional test stream override for unit/widget testing hardware states.
  final Stream<List<SensorDataModel>>? sensorStreamOverride;

  /// Optional test machinery IDs override for association validation in tests.
  final Set<String>? validMachineryIdsOverride;

  /// Optional clock override for freshness testing.
  final DateTime Function()? nowProvider;

  const MonitoringDashboardScreen({
    super.key,
    this.embedded = false,
    this.sensorStreamOverride,
    this.validMachineryIdsOverride,
    this.nowProvider,
  });

  @override
  State<MonitoringDashboardScreen> createState() =>
      _MonitoringDashboardScreenState();
}

class _MonitoringDashboardScreenState extends State<MonitoringDashboardScreen> {
  final MapController _mapController = MapController();
  int _selectedIndex = 0;
  Set<String>? _validMachineryIds;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadValidMachineryIds();
  }

  Future<void> _loadValidMachineryIds() async {
    if (widget.validMachineryIdsOverride != null) {
      _validMachineryIds = widget.validMachineryIdsOverride;
      return;
    }
    final db = context.read<DatabaseService>();
    final user = context.read<AuthService>().currentUser;
    final vendorFilter = (user != null && user.isVendor) ? user.uid : null;
    final machines = await db.getMachinery(vendorId: vendorFilter);
    if (!mounted) return;
    setState(() {
      _validMachineryIds = machines.map((m) => m.id).toSet();
    });
  }

  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseService>();
    final l10n = context.watch<AppLocalizations>();
    final user = context.watch<AuthService>().currentUser;
    final vendorFilter = (user != null && user.isVendor) ? user.uid : null;

    final stream = widget.sensorStreamOverride ??
        db.streamSensorReadings(vendorId: vendorFilter);

    final content = StreamBuilder<List<SensorDataModel>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return LoadingWidget(message: l10n.tr('loading_monitoring'));
        }

        final now = (widget.nowProvider ?? DateTime.now)();
        final rawDevices = snapshot.data ?? const <SensorDataModel>[];
        final validIds = _validMachineryIds;

        // Keep only non-sample, registered devices associated with a machinery record
        // (and scoped to vendor when logged in as vendor).
        final devices = rawDevices.where((d) {
          if (d.isSampleData) return false;
          if (!d.isRegistered || d.deviceId.trim().isEmpty) return false;
          if (d.machineryId.trim().isEmpty) return false;
          if (vendorFilter != null &&
              d.vendorId.isNotEmpty &&
              d.vendorId != vendorFilter) {
            return false;
          }
          if (validIds != null &&
              validIds.isNotEmpty &&
              !validIds.contains(d.machineryId)) {
            return false;
          }
          return true;
        }).toList();

        // 1. WHEN NO HARDWARE IS CONNECTED / REGISTERED:
        // Hide maps, coordinates, sensor cards, and sample devices; show clean empty state.
        if (devices.isEmpty) {
          return _buildNoHardwareEmptyState(l10n);
        }

        if (_selectedIndex >= devices.length) _selectedIndex = 0;
        final selected = devices[_selectedIndex];
        final isSelectedConnected = selected.isDeviceConnectedAt(
          now,
          validMachineryIds:
              (validIds != null && validIds.isNotEmpty) ? validIds : null,
        );
        final isWide = MediaQuery.of(context).size.width >= 950;
        final timeFmt = DateFormat('dd MMM yyyy, hh:mm:ss a');

        // Connected devices that have a valid GPS fix can appear as markers.
        final mapDevices = devices.where((d) {
          final connected = d.isDeviceConnectedAt(
            now,
            validMachineryIds:
                (validIds != null && validIds.isNotEmpty) ? validIds : null,
          );
          return connected && d.hasGpsFix;
        }).toList();

        final Widget mapCard = Container(
          height: 360,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: (!isSelectedConnected || !selected.hasGpsFix)
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: const BoxDecoration(
                            color: AppColors.paleGreen,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isSelectedConnected
                                ? Icons.gps_off
                                : Icons.wifi_off,
                            size: 34,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isSelectedConnected
                              ? l10n.tr('gps_unavailable')
                              : l10n.tr('device_offline'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isSelectedConnected
                              ? l10n.trParams(
                                  'waiting_gps_fix',
                                  {'id': selected.deviceId},
                                )
                              : l10n.trParams(
                                  'offline_msg',
                                  {'id': selected.deviceId},
                                ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter:
                        LatLng(selected.latitude!, selected.longitude!),
                    initialZoom: 12.5,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.halamitra.app',
                    ),
                    MarkerLayer(
                      markers: mapDevices.map((d) {
                        final active = d.deviceId == selected.deviceId;
                        return Marker(
                          point: LatLng(d.latitude!, d.longitude!),
                          width: active ? 52 : 42,
                          height: active ? 52 : 42,
                          child: GestureDetector(
                            onTap: () {
                              final idx = devices.indexOf(d);
                              if (idx != -1) {
                                setState(() => _selectedIndex = idx);
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.primaryDark
                                    : AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.5,
                                ),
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
            Text(
              l10n.tr('connected_hardware_units'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            ...devices.asMap().entries.map((entry) {
              final i = entry.key;
              final d = entry.value;
              final isSelected = i == _selectedIndex;
              final dConnected = d.isDeviceConnectedAt(
                now,
                validMachineryIds: (validIds != null && validIds.isNotEmpty)
                    ? validIds
                    : null,
              );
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
                    if (dConnected && d.hasGpsFix) {
                      _mapController.move(
                        LatLng(d.latitude!, d.longitude!),
                        13.0,
                      );
                    }
                  },
                  leading: CircleAvatar(
                    backgroundColor:
                        dConnected ? AppColors.successBg : AppColors.errorBg,
                    child: Icon(
                      Icons.sensors,
                      color: dConnected ? AppColors.success : AppColors.error,
                    ),
                  ),
                  title: Text(
                    d.machineryName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${l10n.trParams('device_id_label', {'id': d.deviceId})}\n${dConnected ? l10n.tr('live_firebase_data') : l10n.tr('status_offline')}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: StatusBadge.fromStatus(
                    dConnected ? 'Online' : 'Offline',
                  ),
                ),
              );
            }),
          ],
        );

        final unavail = l10n.tr('unavailable');
        final tempValue = (isSelectedConnected && selected.hasTemperature)
            ? '${selected.temperatureC!.toStringAsFixed(1)} °C'
            : unavail;
        final humidityValue = (isSelectedConnected && selected.hasHumidity)
            ? '${selected.humidityPercent!.toStringAsFixed(1)} %'
            : unavail;
        final vibrationValue = (isSelectedConnected && selected.hasVibration)
            ? l10n.trStatus(selected.vibrationStatus!)
            : unavail;
        final String workingTiltValue;
        if (!isSelectedConnected ||
            (!selected.hasWorkingStatus && !selected.hasGyro)) {
          workingTiltValue = unavail;
        } else {
          final statusPart = selected.hasWorkingStatus
              ? l10n.trStatus(selected.workingStatus!)
              : unavail;
          final gyroPart = selected.hasGyro
              ? '${selected.tiltAngle!.toStringAsFixed(1)}°'
              : unavail;
          workingTiltValue = '$statusPart • $gyroPart';
        }

        final latValue = (isSelectedConnected && selected.hasGpsFix)
            ? selected.latitude!.toStringAsFixed(6)
            : unavail;
        final lonValue = (isSelectedConnected && selected.hasGpsFix)
            ? selected.longitude!.toStringAsFixed(6)
            : unavail;
        final locValue = (isSelectedConnected &&
                selected.hasGpsFix &&
                selected.locationLabel != null)
            ? selected.locationLabel!
            : unavail;
        final updatedValue = selected.lastUpdated != null
            ? timeFmt.format(selected.lastUpdated!)
            : unavail;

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
                      Expanded(
                        child: Text(
                          l10n.tr('gps_monitoring_title'),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      StatusBadge.fromStatus(
                        isSelectedConnected ? 'Online' : 'Offline',
                      ),
                    ],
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
                              label: l10n.tr('temp_dht22'),
                              value: tempValue,
                              color: AppColors.warning,
                            ),
                          ),
                          SizedBox(
                            width: w,
                            child: _SensorMetricCard(
                              icon: Icons.water_drop_outlined,
                              label: l10n.tr('humidity_dht22'),
                              value: humidityValue,
                              color: AppColors.info,
                            ),
                          ),
                          SizedBox(
                            width: w,
                            child: _SensorMetricCard(
                              icon: Icons.vibration,
                              label: l10n.tr('vibration_sensor'),
                              value: vibrationValue,
                              color: (isSelectedConnected &&
                                      selected.vibrationDetected == true)
                                  ? AppColors.warning
                                  : AppColors.success,
                            ),
                          ),
                          SizedBox(
                            width: w,
                            child: _SensorMetricCard(
                              icon: Icons.screen_rotation,
                              label: l10n.tr('working_tilt_gyro'),
                              value: workingTiltValue,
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
                        _inlineInfo(
                          Icons.gps_fixed,
                          l10n.tr('latitude'),
                          latValue,
                        ),
                        _inlineInfo(
                          Icons.explore_outlined,
                          l10n.tr('longitude'),
                          lonValue,
                        ),
                        _inlineInfo(
                          Icons.location_on_outlined,
                          l10n.tr('gps_location'),
                          locValue,
                        ),
                        _inlineInfo(
                          Icons.schedule,
                          l10n.tr('last_updated_rtc'),
                          updatedValue,
                        ),
                        _inlineInfo(
                          Icons.wifi,
                          l10n.tr('device_status'),
                          isSelectedConnected
                              ? l10n.tr('status_connected')
                              : l10n.tr('status_offline'),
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
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.memory, color: AppColors.primaryDark),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.tr('esp_ready_note'),
                            style: const TextStyle(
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
        title: Text(l10n.tr('gps_monitoring_title')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(child: LanguageSwitcher(darkBackground: true)),
          ),
        ],
      ),
      body: AgriBackground(landscapeOpacity: 0.22, child: content),
    );
  }

  Widget _buildNoHardwareEmptyState(AppLocalizations l10n) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(
                    color: AppColors.paleGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.sensors_off,
                    size: 44,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.tr('no_hardware_title'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.tr('no_hardware_msg'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.45,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 14),
                const StatusBadge(
                  text: 'Waiting for Hardware Setup',
                  color: AppColors.primaryDark,
                  backgroundColor: AppColors.paleGreen,
                  icon: Icons.schedule,
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.tr('no_hardware_sub'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
