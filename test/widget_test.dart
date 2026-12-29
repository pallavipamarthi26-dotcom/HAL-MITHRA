import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hala_mitra/main.dart' show HalaMitraApp;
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
import 'package:provider/provider.dart';

Widget _wrapWithProviders(
  Widget child, {
  AuthService? authService,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AppLocalizations()),
      ChangeNotifierProvider(create: (_) => authService ?? AuthService()),
      ChangeNotifierProvider(create: (_) => DatabaseService()),
      ChangeNotifierProvider(create: (_) => BookingService()),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  testWidgets('Home screen renders branding, demo banner, and core actions',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const HalaMitraApp());
    await tester.pumpAndSettle();

    expect(find.text('HALA-MITRA'), findsWidgets);
    expect(find.text('Welcome to HALA-MITRA'), findsOneWidget);
    expect(find.text('GPS Monitor'), findsOneWidget);
    expect(find.textContaining('DEMO MODE'), findsOneWidget);
  });

  testWidgets('Login screen validates empty fields properly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_wrapWithProviders(const LoginScreen()));
    await tester.pumpAndSettle();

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

  testWidgets('Monitoring dashboard clearly labels demonstration data',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _wrapWithProviders(const MonitoringDashboardScreen()),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('GPS & Machinery Health Monitoring'), findsOneWidget);
    expect(find.text('DEMONSTRATION DATA'), findsOneWidget);
    expect(find.text('Temperature (DHT22)'), findsOneWidget);
    expect(find.text('Humidity (DHT22)'), findsOneWidget);
  });
}
