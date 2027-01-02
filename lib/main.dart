import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/farmer/farmer_dashboard_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/vendor/vendor_dashboard_screen.dart';
import 'services/auth_service.dart';
import 'services/booking_service.dart';
import 'services/database_service.dart';
import 'services/firebase_service.dart';
import 'utils/app_colors.dart';
import 'utils/app_constants.dart';
import 'utils/app_localizations.dart';
import 'widgets/loading_widget.dart';

/// Entry point of the HALA-MITRA Flutter application.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.initialize();
  runApp(const HalaMitraApp());
}

class HalaMitraApp extends StatelessWidget {
  const HalaMitraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppLocalizations()),
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => DatabaseService()),
        ChangeNotifierProvider(create: (_) => BookingService()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          fontFamilyFallback: const ['Noto Sans Telugu', 'Roboto', 'sans-serif'],
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            primary: AppColors.primary,
            secondary: AppColors.primaryDark,
            surface: AppColors.surface,
            error: AppColors.primaryDark,
          ),
          scaffoldBackgroundColor: AppColors.background,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.primaryDark,
            elevation: 0,
            centerTitle: false,
          ),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: AppColors.primaryDark,
            indicatorColor: AppColors.primaryLight,
            iconTheme: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const IconThemeData(color: AppColors.primaryDark);
              }
              return IconThemeData(color: Colors.white.withValues(alpha: 0.85));
            }),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                );
              }
              return TextStyle(
                color: Colors.white.withValues(alpha: 0.82),
                fontSize: 11.5,
              );
            }),
          ),
          navigationRailTheme: const NavigationRailThemeData(
            backgroundColor: Colors.white,
            indicatorColor: AppColors.paleGreen,
            selectedIconTheme: IconThemeData(color: AppColors.primaryDark),
            unselectedIconTheme: IconThemeData(color: AppColors.textSecondary),
            selectedLabelTextStyle: TextStyle(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w700,
            ),
            unselectedLabelTextStyle: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
          chipTheme: ChipThemeData(
            backgroundColor: Colors.white,
            selectedColor: AppColors.primaryLight,
            side: const BorderSide(color: AppColors.border),
            labelStyle: const TextStyle(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w600,
            ),
          ),
          snackBarTheme: const SnackBarThemeData(
            backgroundColor: AppColors.primaryDark,
            contentTextStyle: TextStyle(color: Colors.white),
          ),
        ),
        home: const _AuthGate(),
      ),
    );
  }
}

/// Automatically restores persistent Firebase sessions on startup and routes
/// authenticated users to their role-specific dashboard (Farmer / Vendor / Admin).
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final l10n = context.watch<AppLocalizations>();

    if (auth.isInitializing) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: LoadingWidget(message: l10n.tr('restoring_session')),
      );
    }

    final user = auth.currentUser;
    if (user != null && user.isActive) {
      if (user.isAdmin) return const AdminDashboardScreen();
      if (user.isVendor) return const VendorDashboardScreen();
      return const FarmerDashboardScreen();
    }

    return const HomeScreen();
  }
}
