import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hala_mitra/main.dart' show HalaMitraApp;
import 'package:hala_mitra/models/sensor_model.dart';
import 'package:hala_mitra/models/user_model.dart';
import 'package:hala_mitra/screens/admin/admin_dashboard_screen.dart';
import 'package:hala_mitra/screens/auth/login_screen.dart';
import 'package:hala_mitra/screens/farmer/farmer_dashboard_screen.dart';
import 'package:hala_mitra/screens/monitoring/monitoring_dashboard_screen.dart';
import 'package:hala_mitra/screens/vendor/vendor_dashboard_screen.dart';
import 'package:hala_mitra/services/auth_service.dart';
import 'package:hala_mitra/services/booking_service.dart';
import 'package:hala_mitra/services/database_service.dart';
import 'package:hala_mitra/utils/app_constants.dart';
import 'package:hala_mitra/utils/app_localizations.dart';
import 'package:hala_mitra/widgets/agri_background.dart';
import 'package:provider/provider.dart';

Widget _wrapWithProviders(
  Widget child, {
  AuthService? authService,
  AppLocalizations? l10n,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => l10n ?? AppLocalizations()),
      ChangeNotifierProvider(create: (_) => authService ?? AuthService()),
      ChangeNotifierProvider(create: (_) => DatabaseService()),
      ChangeNotifierProvider(create: (_) => BookingService()),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  testWidgets(
      'Redesigned landing page renders desktop & mobile layouts, Admin Login, Farmer/Vendor cards, and Help Centre only',
      (WidgetTester tester) async {
    // Desktop layout
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const HalaMitraApp());
    await tester.pumpAndSettle();

    expect(find.text('HALA-MITRA'), findsWidgets);
    expect(find.text('Admin Login'), findsOneWidget);
    expect(find.text('Welcome to HALA-MITRA'), findsOneWidget);
    expect(
      find.text('Smart Agricultural Machinery Rental Platform'),
      findsOneWidget,
    );
    expect(find.text("I'm a Farmer"), findsOneWidget);
    expect(find.text("I'm a Vendor"), findsOneWidget);
    expect(find.text('Help Centre'), findsOneWidget);

    // Removed sections must not appear
    expect(find.text('About Us'), findsNothing);
    expect(find.text('Contact Us'), findsNothing);
    expect(find.text('GPS Monitor'), findsNothing);

    // Mobile layout
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(find.text("I'm a Farmer"), findsOneWidget);
    expect(find.text("I'm a Vendor"), findsOneWidget);
    expect(find.text('Admin Login'), findsOneWidget);
  });

  testWidgets('Full English & Telugu switching updates UI without losing session',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final l10n = AppLocalizations();
    final auth = AuthService()..enterDemoSession(AppConstants.roleFarmer);

    await tester.pumpWidget(
      _wrapWithProviders(
        const FarmerDashboardScreen(),
        authService: auth,
        l10n: l10n,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Available Machinery'), findsOneWidget);

    await l10n.setLanguage('te');
    await tester.pumpAndSettle();

    expect(find.text('అందుబాటులో ఉన్న యంత్రాలు'), findsOneWidget);
    expect(auth.isLoggedIn, isTrue);

    await l10n.setLanguage('en');
    await tester.pumpAndSettle();

    expect(find.text('Available Machinery'), findsOneWidget);
  });

  testWidgets('Login screen has no farmer illustration and validates empty fields',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_wrapWithProviders(const LoginScreen()));
    await tester.pumpAndSettle();

    expect(find.byType(AgriIllustration), findsNothing);

    final loginButton = find.widgetWithText(ElevatedButton, 'Login');
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });

  testWidgets('Farmer demo dashboard loads machinery and stats',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final auth = AuthService()..enterDemoSession(AppConstants.roleFarmer);
    await tester.pumpWidget(
      _wrapWithProviders(const FarmerDashboardScreen(), authService: auth),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Ramesh Kumar'), findsWidgets);
    expect(find.text('Available Machinery'), findsOneWidget);
    expect(find.text('Mahindra 575 DI Tractor'), findsWidgets);
  });

  testWidgets('Vendor demo dashboard loads overview metrics',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final auth = AuthService()..enterDemoSession(AppConstants.roleVendor);
    await tester.pumpWidget(
      _wrapWithProviders(const VendorDashboardScreen(), authService: auth),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('GreenField CHC Centre'), findsWidgets);
    expect(find.text('Total Machinery'), findsOneWidget);
    expect(find.text('Register New Machinery'), findsOneWidget);
  });

  testWidgets('Admin dashboard blocks unauthorized non-admin users',
      (WidgetTester tester) async {
    final auth = AuthService()..enterDemoSession(AppConstants.roleFarmer);
    await tester.pumpWidget(
      _wrapWithProviders(const AdminDashboardScreen(), authService: auth),
    );
    await tester.pumpAndSettle();

    expect(find.text('Administrator Access Required'), findsOneWidget);
  });

  testWidgets('Admin demo dashboard renders reports for admin role',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final auth = AuthService()..enterDemoSession(AppConstants.roleAdmin);
    await tester.pumpWidget(
      _wrapWithProviders(const AdminDashboardScreen(), authService: auth),
    );
    await tester.pumpAndSettle();

    expect(find.text('Administrator Overview & Reports'), findsOneWidget);
    expect(find.text('Registered Farmers'), findsOneWidget);
    expect(find.text('Total Bookings'), findsOneWidget);
  });

  testWidgets(
      'Monitoring A: No registered hardware shows clean empty state and hides fake data',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _wrapWithProviders(
        MonitoringDashboardScreen(
          sensorStreamOverride: Stream.value(const []),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No Hardware Devices Connected'), findsOneWidget);
    expect(
      find.text(
        'No ESP8266 devices have been registered and connected to HALA-MITRA yet.',
      ),
      findsOneWidget,
    );
    expect(find.text('Waiting for Hardware Setup'), findsOneWidget);
    expect(
      find.text(
        'Connect and configure your hardware devices to view live GPS locations and machinery health readings.',
      ),
      findsOneWidget,
    );
    expect(find.text('Temperature (DHT22)'), findsNothing);
    expect(find.text('DEMONSTRATION DATA'), findsNothing);
  });

  testWidgets(
      'Monitoring B: Registered device but not connected shows Offline and Unavailable',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final now = DateTime(2027, 1, 1, 15, 0);
    final registeredOffline = SensorDataModel(
      deviceId: 'ESP8266-REAL-01',
      machineryId: 'mach_1',
      machineryName: 'Mahindra 575 DI Tractor',
      vendorId: 'demo_vendor_1',
      isRegistered: true,
      isBackendAuthenticated: false,
      isOnline: false,
      lastUpdated: now.subtract(const Duration(minutes: 1)),
    );

    await tester.pumpWidget(
      _wrapWithProviders(
        MonitoringDashboardScreen(
          sensorStreamOverride: Stream.value([registeredOffline]),
          validMachineryIdsOverride: const {'mach_1'},
          nowProvider: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Offline'), findsWidgets);
    expect(find.text('Device Offline'), findsOneWidget);
    expect(find.text('Unavailable'), findsWidgets);
    expect(find.text('Connected'), findsNothing);
  });

  testWidgets(
      'Monitoring C & D: Connected live readings display and transition to Offline when stale/disconnected',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final now = DateTime(2027, 1, 1, 15, 0);
    final controller = StreamController<List<SensorDataModel>>();
    addTearDown(controller.close);

    await tester.pumpWidget(
      _wrapWithProviders(
        MonitoringDashboardScreen(
          sensorStreamOverride: controller.stream,
          validMachineryIdsOverride: const {'mach_1'},
          nowProvider: () => now,
        ),
      ),
    );

    // C: Connected live reading
    controller.add([
      SensorDataModel(
        deviceId: 'ESP8266-REAL-01',
        machineryId: 'mach_1',
        machineryName: 'Mahindra 575 DI Tractor',
        vendorId: 'demo_vendor_1',
        isRegistered: true,
        isBackendAuthenticated: true,
        latitude: 17.9784,
        longitude: 79.5941,
        locationLabel: 'Warangal Sector 2',
        temperatureC: 32.5,
        humidityPercent: 58.0,
        vibrationStatus: 'Normal',
        vibrationDetected: false,
        tiltAngle: 2.4,
        workingStatus: 'Running',
        isOnline: true,
        lastUpdated: now.subtract(const Duration(seconds: 30)),
      ),
    ]);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('32.5 °C'), findsOneWidget);
    expect(find.text('58.0 %'), findsOneWidget);
    expect(find.text('Normal'), findsOneWidget);
    expect(find.text('Running • 2.4°'), findsOneWidget);
    expect(find.text('17.978400'), findsOneWidget);
    expect(find.text('79.594100'), findsOneWidget);
    expect(find.text('Connected'), findsOneWidget);

    // D: Device disconnects / becomes stale (> 5 min old)
    controller.add([
      SensorDataModel(
        deviceId: 'ESP8266-REAL-01',
        machineryId: 'mach_1',
        machineryName: 'Mahindra 575 DI Tractor',
        vendorId: 'demo_vendor_1',
        isRegistered: true,
        isBackendAuthenticated: true,
        latitude: 17.9784,
        longitude: 79.5941,
        locationLabel: 'Warangal Sector 2',
        temperatureC: 32.5,
        humidityPercent: 58.0,
        vibrationStatus: 'Normal',
        vibrationDetected: false,
        tiltAngle: 2.4,
        workingStatus: 'Running',
        isOnline: true,
        lastUpdated: now.subtract(const Duration(minutes: 12)),
      ),
    ]);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('32.5 °C'), findsNothing);
    expect(find.text('Device Offline'), findsOneWidget);
    expect(find.text('Unavailable'), findsWidgets);
  });

  testWidgets(
      'Monitoring E: Partial sensors show valid readings and Unavailable for missing sensors',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final now = DateTime(2027, 1, 1, 15, 0);
    final partialDevice = SensorDataModel(
      deviceId: 'ESP8266-PARTIAL-01',
      machineryId: 'mach_1',
      machineryName: 'FieldKing 6ft Rotavator',
      vendorId: 'demo_vendor_1',
      isRegistered: true,
      isBackendAuthenticated: true,
      temperatureC: 30.2,
      humidityPercent: 61.0,
      // GPS, vibration, gyro, workingStatus missing
      isOnline: true,
      lastUpdated: now.subtract(const Duration(seconds: 20)),
    );

    await tester.pumpWidget(
      _wrapWithProviders(
        MonitoringDashboardScreen(
          sensorStreamOverride: Stream.value([partialDevice]),
          validMachineryIdsOverride: const {'mach_1'},
          nowProvider: () => now,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('30.2 °C'), findsOneWidget);
    expect(find.text('61.0 %'), findsOneWidget);
    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('GPS Location Unavailable'), findsOneWidget);
    expect(find.text('Unavailable'), findsWidgets);
  });

  testWidgets(
      'Monitoring F: Multiple registered machinery devices display and switch cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final now = DateTime(2027, 1, 1, 15, 0);
    final d1 = SensorDataModel(
      deviceId: 'ESP8266-DEV-1',
      machineryId: 'mach_1',
      machineryName: 'Mahindra 575 DI Tractor',
      vendorId: 'demo_vendor_1',
      isRegistered: true,
      isBackendAuthenticated: true,
      latitude: 17.9784,
      longitude: 79.5941,
      temperatureC: 31.0,
      humidityPercent: 55.0,
      vibrationStatus: 'Normal',
      tiltAngle: 1.2,
      workingStatus: 'Running',
      isOnline: true,
      lastUpdated: now,
    );
    final d2 = SensorDataModel(
      deviceId: 'ESP8266-DEV-2',
      machineryId: 'mach_2',
      machineryName: 'John Deere 5050D Tractor',
      vendorId: 'demo_vendor_1',
      isRegistered: true,
      isBackendAuthenticated: true,
      latitude: 18.0052,
      longitude: 79.5567,
      temperatureC: 28.4,
      humidityPercent: 63.0,
      vibrationStatus: 'Moderate',
      tiltAngle: 3.0,
      workingStatus: 'Idle',
      isOnline: true,
      lastUpdated: now,
    );

    await tester.pumpWidget(
      _wrapWithProviders(
        MonitoringDashboardScreen(
          sensorStreamOverride: Stream.value([d1, d2]),
          validMachineryIdsOverride: const {'mach_1', 'mach_2'},
          nowProvider: () => now,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Mahindra 575 DI Tractor'), findsOneWidget);
    expect(find.text('John Deere 5050D Tractor'), findsOneWidget);
    expect(find.text('31.0 °C'), findsOneWidget);

    await tester.tap(find.text('John Deere 5050D Tractor'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('28.4 °C'), findsOneWidget);
    expect(find.text('63.0 %'), findsOneWidget);
    expect(find.text('Idle • 3.0°'), findsOneWidget);
  });

  test('Admin username mapping & Firestore UID/role/isActive validation', () {
    expect(
      AuthService.resolveAdminEmail('swapna'),
      'saiswapnamothukuri@gmail.com',
    );
    expect(
      AuthService.resolveAdminEmail('  Swapna '),
      'saiswapnamothukuri@gmail.com',
    );
    expect(AuthService.resolveAdminEmail('unknown'), isNull);

    final adminDoc = <String, dynamic>{
      'name': 'swapna',
      'email': 'saiswapnamothukuri@gmail.com',
      'role': 'admin',
      'isActive': true,
      'isVerified': true,
    };

    // Valid match
    expect(
      AuthService.validateAdminDocument(
        authUid: 'uid_admin_1',
        docId: 'uid_admin_1',
        data: adminDoc,
      ),
      isNull,
    );

    // Parsed AppUser reads `name` cleanly
    final parsed = AppUser.fromMap(adminDoc, id: 'uid_admin_1');
    expect(parsed.fullName, 'swapna');
    expect(parsed.isAdmin, isTrue);
    expect(parsed.isActive, isTrue);

    // Mismatched UID
    expect(
      AuthService.validateAdminDocument(
        authUid: 'uid_admin_1',
        docId: 'other_uid',
        data: adminDoc,
      ),
      isNotNull,
    );

    // Non-admin role rejected
    expect(
      AuthService.validateAdminDocument(
        authUid: 'uid_admin_1',
        docId: 'uid_admin_1',
        data: {...adminDoc, 'role': 'farmer'},
      ),
      isNotNull,
    );

    // Inactive admin rejected
    expect(
      AuthService.validateAdminDocument(
        authUid: 'uid_admin_1',
        docId: 'uid_admin_1',
        data: {...adminDoc, 'isActive': false},
      ),
      isNotNull,
    );
  });

  testWidgets('Admin login UI renders Admin Name, Password, and validates empty',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _wrapWithProviders(const LoginScreen(initialAdminMode: true)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Administrator Login'), findsOneWidget);
    expect(find.text('Admin Name'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your Admin Name'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });
}
