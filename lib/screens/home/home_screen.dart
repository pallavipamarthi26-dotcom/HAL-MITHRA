import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_localizations.dart';
import '../../widgets/agri_background.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/demo_banner.dart';
import '../../widgets/hala_mitra_logo.dart';
import '../admin/admin_dashboard_screen.dart';
import '../auth/login_screen.dart';
import '../auth/register_choice_screen.dart';
import '../auth/farmer_register_screen.dart';
import '../auth/vendor_register_screen.dart';
import '../farmer/farmer_dashboard_screen.dart';
import '../monitoring/monitoring_dashboard_screen.dart';
import '../vendor/vendor_dashboard_screen.dart';

/// Main responsive Home / Landing Page for HALA-MITRA.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openDashboardForRole(BuildContext context, String role) {
    Widget destination;
    switch (role) {
      case AppConstants.roleVendor:
        destination = const VendorDashboardScreen();
        break;
      case AppConstants.roleAdmin:
        destination = const AdminDashboardScreen();
        break;
      default:
        destination = const FarmerDashboardScreen();
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.watch<AppLocalizations>();
    final auth = context.watch<AuthService>();
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= AppConstants.tabletBreakpoint;
    final isMobile = width < AppConstants.mobileBreakpoint;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        toolbarHeight: 70,
        titleSpacing: 16,
        title: const HalaMitraLogo(size: 38),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
        actions: [
          // Language switcher (English / Telugu)
          PopupMenuButton<String>(
            tooltip: l10n.tr('language'),
            onSelected: l10n.setLanguage,
            icon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.language, color: AppColors.primary, size: 20),
                if (!isMobile) ...[
                  const SizedBox(width: 4),
                  Text(
                    l10n.isTelugu ? 'తెలుగు' : 'EN',
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'en', child: Text('English')),
              PopupMenuItem(value: 'te', child: Text('తెలుగు (Telugu)')),
            ],
          ),
          const SizedBox(width: 4),
          if (!isMobile && !auth.isLoggedIn) ...[
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              ),
              child: Text(
                l10n.tr('login'),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: CustomButton(
                label: l10n.tr('register'),
                height: 38,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RegisterChoiceScreen(),
                  ),
                ),
              ),
            ),
          ] else if (auth.isLoggedIn) ...[
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: CustomButton(
                label: isMobile ? 'Dashboard' : l10n.tr('open_dashboard'),
                icon: Icons.dashboard_outlined,
                height: 38,
                onPressed: () =>
                    _openDashboardForRole(context, auth.currentUser!.role),
              ),
            ),
          ] else ...[
            IconButton(
              tooltip: l10n.tr('login'),
              icon: const Icon(Icons.login, color: AppColors.primaryDark),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
      body: AgriBackground(
        landscapeOpacity: 0.34,
        child: SingleChildScrollView(
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!FirebaseService.isInitialized)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: const DemoBanner(),
                  ),
                ),
              ),

            // HERO SECTION
            _buildHeroSection(context, l10n, auth, isWide),

            // ROLE SECTIONS (Farmer, Vendor, Admin)
            _buildCenteredSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Built for the Entire Agricultural Ecosystem',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Dedicated dashboards for farmers, machinery owners / Custom Hiring Centres, and administrators.',
                    style: TextStyle(
                      fontSize: 14.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 22),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 900
                          ? 3
                          : constraints.maxWidth >= 600
                              ? 2
                              : 1;
                      final cardWidth =
                          (constraints.maxWidth - (cols - 1) * 16) / cols;
                      return Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          SizedBox(
                            width: cardWidth,
                            child: _RoleCard(
                              icon: Icons.agriculture,
                              title: l10n.tr('farmer_section'),
                              description: l10n.tr('farmer_desc'),
                              buttonLabel: l10n.tr('register_farmer'),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const FarmerRegisterScreen(),
                                ),
                              ),
                              secondaryLabel: 'Preview Farmer View',
                              onSecondary: FirebaseService.isInitialized
                                  ? null
                                  : () {
                                      auth.enterDemoSession(
                                        AppConstants.roleFarmer,
                                      );
                                      _openDashboardForRole(
                                        context,
                                        AppConstants.roleFarmer,
                                      );
                                    },
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: _RoleCard(
                              icon: Icons.storefront,
                              title: l10n.tr('vendor_section'),
                              description: l10n.tr('vendor_desc'),
                              buttonLabel: l10n.tr('register_vendor'),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const VendorRegisterScreen(),
                                ),
                              ),
                              secondaryLabel: 'Preview Vendor View',
                              onSecondary: FirebaseService.isInitialized
                                  ? null
                                  : () {
                                      auth.enterDemoSession(
                                        AppConstants.roleVendor,
                                      );
                                      _openDashboardForRole(
                                        context,
                                        AppConstants.roleVendor,
                                      );
                                    },
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: _RoleCard(
                              icon: Icons.admin_panel_settings,
                              title: l10n.tr('admin_section'),
                              description: l10n.tr('admin_desc'),
                              buttonLabel: 'Admin Login',
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LoginScreen(),
                                ),
                              ),
                              secondaryLabel: 'Preview Admin View',
                              onSecondary: FirebaseService.isInitialized
                                  ? null
                                  : () {
                                      auth.enterDemoSession(
                                        AppConstants.roleAdmin,
                                      );
                                      _openDashboardForRole(
                                        context,
                                        AppConstants.roleAdmin,
                                      );
                                    },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),

            // KEY FEATURES / IOT MONITORING HIGHLIGHT
            Container(
              color: AppColors.softGreen,
              padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Column(
                    children: [
                      const Text(
                        'IoT GPS & Machinery Health Monitoring',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Designed for ESP8266 NodeMCU with u-blox NEO-6M GPS, DHT22 temperature & humidity sensor, vibration sensor, gyroscope, RTC module, and OLED display.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        alignment: WrapAlignment.center,
                        children: const [
                          _FeatureChip(Icons.memory, 'ESP8266 NodeMCU'),
                          _FeatureChip(Icons.gps_fixed, 'NEO-6M GPS'),
                          _FeatureChip(Icons.thermostat, 'DHT22 Temp/Humidity'),
                          _FeatureChip(Icons.vibration, 'Vibration Sensor'),
                          _FeatureChip(Icons.screen_rotation, 'Gyroscope'),
                          _FeatureChip(Icons.schedule, 'RTC Module'),
                          _FeatureChip(Icons.tv, 'OLED Display'),
                        ],
                      ),
                      const SizedBox(height: 24),
                      CustomButton(
                        label: l10n.tr('monitoring'),
                        icon: Icons.sensors,
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MonitoringDashboardScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ABOUT US, CONTACT US, HELP CENTRE
            _buildCenteredSection(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 850 ? 3 : 1;
                  final widthItem =
                      (constraints.maxWidth - (cols - 1) * 16) / cols;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      SizedBox(
                        width: widthItem,
                        child: _InfoCard(
                          icon: Icons.eco,
                          title: l10n.tr('about_us'),
                          body:
                              'HALA-MITRA bridges the gap between small/marginal farmers and Custom Hiring Centres (CHCs). By combining online machinery rental with low-cost IoT telemetry, we promote timely farming, fair pricing, and better equipment upkeep.',
                        ),
                      ),
                      SizedBox(
                        width: widthItem,
                        child: _InfoCard(
                          icon: Icons.contact_support_outlined,
                          title: l10n.tr('contact_us'),
                          body:
                              'Email: ${AppConstants.supportEmail}\nPhone: ${AppConstants.supportPhone}\nLocation: ${AppConstants.supportLocation}\n\nReach out for CHC onboarding, student project demos, or technical help.',
                        ),
                      ),
                      SizedBox(
                        width: widthItem,
                        child: _InfoCard(
                          icon: Icons.help_outline,
                          title: l10n.tr('help_centre'),
                          body:
                              '• How to book: Register as a Farmer, search by category/location, pick dates, and send a booking request.\n• Vendors: Add machinery photos & rates, manage requests, and log maintenance.\n• Firebase setup: See docs/FIREBASE_SETUP.md.',
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            // FOOTER
            Container(
              color: AppColors.primaryDark,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Column(
                    children: [
                      const HalaMitraLogo(size: 36, lightText: true),
                      const SizedBox(height: 10),
                      Text(
                        AppConstants.tagline,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '© 2026 HALA-MITRA • Built with Flutter & Firebase • Ready for Web & Android',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.65),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildHeroSection(
    BuildContext context,
    AppLocalizations l10n,
    AuthService auth,
    bool isWide,
  ) {
    final textBlock = Column(
      crossAxisAlignment:
          isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.softGreen,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  l10n.tr('tagline'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          l10n.tr('welcome_title'),
          textAlign: isWide ? TextAlign.left : TextAlign.center,
          style: TextStyle(
            fontSize: isWide ? 42 : 30,
            fontWeight: FontWeight.w900,
            height: 1.15,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.tr('welcome_subtitle'),
          textAlign: isWide ? TextAlign.left : TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            height: 1.55,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: isWide ? WrapAlignment.start : WrapAlignment.center,
          children: [
            CustomButton(
              label: auth.isLoggedIn
                  ? l10n.tr('open_dashboard')
                  : l10n.tr('login'),
              icon: auth.isLoggedIn ? Icons.dashboard : Icons.login,
              onPressed: () {
                if (auth.isLoggedIn) {
                  _openDashboardForRole(context, auth.currentUser!.role);
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                }
              },
            ),
            CustomButton(
              label: l10n.tr('register'),
              icon: Icons.person_add_alt_1,
              isOutlined: true,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegisterChoiceScreen()),
              ),
            ),
            CustomButton(
              label: 'GPS Monitor',
              icon: Icons.location_on_outlined,
              isOutlined: true,
              color: AppColors.primaryDark,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MonitoringDashboardScreen(),
                ),
              ),
            ),
          ],
        ),
      ],
    );

    final heroGraphic = Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.2),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AgriIllustration(
            assetPath: 'assets/images/farmer_welcome.jpg',
            height: 175,
            width: double.infinity,
            fallbackIcon: Icons.agriculture,
            borderRadius: 18,
          ),
          const SizedBox(height: 16),
          const Text(
            'Smart Machinery Rental',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tractors • Rotavators • Harvesters • Seed Drills',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: const [
              Expanded(child: _HeroStat(value: '8+', label: 'Categories')),
              SizedBox(width: 8),
              Expanded(child: _HeroStat(value: 'GPS', label: 'Tracking')),
              SizedBox(width: 8),
              Expanded(child: _HeroStat(value: 'IoT', label: 'Health')),
            ],
          ),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: isWide
              ? Row(
                  children: [
                    Expanded(flex: 6, child: textBlock),
                    const SizedBox(width: 40),
                    Expanded(flex: 4, child: heroGraphic),
                  ],
                )
              : Column(
                  children: [
                    textBlock,
                    const SizedBox(height: 28),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: heroGraphic,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildCenteredSection({required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: child,
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String value;
  final String label;

  const _HeroStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String buttonLabel;
  final VoidCallback onPressed;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.onPressed,
    this.secondaryLabel,
    this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.softGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 28),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          CustomButton(
            label: buttonLabel,
            onPressed: onPressed,
            fullWidth: true,
          ),
          if (onSecondary != null && secondaryLabel != null) ...[
            const SizedBox(height: 8),
            CustomButton(
              label: secondaryLabel!,
              isOutlined: true,
              onPressed: onSecondary,
              fullWidth: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeatureChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: AppColors.primary),
          const SizedBox(width: 7),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.55,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
