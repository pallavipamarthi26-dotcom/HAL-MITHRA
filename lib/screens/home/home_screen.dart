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
import '../../widgets/language_switcher.dart';
import '../admin/admin_dashboard_screen.dart';
import '../auth/farmer_register_screen.dart';
import '../auth/login_screen.dart';
import '../auth/vendor_register_screen.dart';
import '../farmer/farmer_dashboard_screen.dart';
import '../vendor/vendor_dashboard_screen.dart';

/// Clean, modern, bilingual HALA-MITRA Landing Page.
/// - Header: Logo on left, Language Switcher + Admin Login on top-right.
/// - Two-column Welcome Section: Farmer + Tractor illustration & intro on left,
///   "I'm a Farmer" & "I'm a Vendor" cards on right.
/// - Footer: Single Help Centre section.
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
    final isWide = width >= 920;
    final isCompact = width < 520;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        toolbarHeight: 72,
        titleSpacing: isCompact ? 10 : 16,
        title: HalaMitraLogo(size: isCompact ? 30 : 38),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
        actions: [
          const Center(child: LanguageSwitcher()),
          SizedBox(width: isCompact ? 6 : 10),
          if (auth.isLoggedIn)
            Padding(
              padding: EdgeInsets.only(right: isCompact ? 10 : 16),
              child: CustomButton(
                label: isCompact
                    ? l10n.tr('nav_dashboard')
                    : l10n.tr('open_dashboard'),
                icon: Icons.dashboard_outlined,
                height: 38,
                onPressed: () =>
                    _openDashboardForRole(context, auth.currentUser!.role),
              ),
            )
          else
            Padding(
              padding: EdgeInsets.only(right: isCompact ? 10 : 16),
              child: isCompact
                  ? Tooltip(
                      message: l10n.tr('admin_login'),
                      child: FilledButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const LoginScreen(initialAdminMode: true),
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primaryDark,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(
                          Icons.admin_panel_settings_outlined,
                          size: 16,
                        ),
                        label: Text(
                          l10n.tr('admin_login'),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    )
                  : CustomButton(
                      label: l10n.tr('admin_login'),
                      icon: Icons.admin_panel_settings_outlined,
                      height: 40,
                      color: AppColors.primaryDark,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const LoginScreen(initialAdminMode: true),
                        ),
                      ),
                    ),
            ),
        ],
      ),
      body: AgriBackground(
        landscapeOpacity: 0.28,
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

              // MAIN TWO-COLUMN WELCOME SECTION
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: isWide ? 44 : 26,
                  horizontal: 20,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                flex: 6,
                                child: _buildLeftWelcome(l10n, isWide),
                              ),
                              const SizedBox(width: 36),
                              Expanded(
                                flex: 5,
                                child: _buildRightRoleCards(
                                  context,
                                  l10n,
                                  auth,
                                ),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildLeftWelcome(l10n, isWide),
                              const SizedBox(height: 28),
                              _buildRightRoleCards(context, l10n, auth),
                            ],
                          ),
                  ),
                ),
              ),

              // FOOTER: SINGLE HELP CENTRE SECTION
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  border: const Border(
                    top: BorderSide(color: AppColors.border),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 36,
                  horizontal: 20,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.paleGreen,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.help_outline,
                                color: AppColors.primaryDark,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.tr('help_centre'),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                  Text(
                                    l10n.tr('help_centre_subtitle'),
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final cols = constraints.maxWidth >= 850 ? 3 : 1;
                            final cardW =
                                (constraints.maxWidth - (cols - 1) * 16) / cols;
                            return Wrap(
                              spacing: 16,
                              runSpacing: 14,
                              children: [
                                SizedBox(
                                  width: cardW,
                                  child: _HelpTile(
                                    icon: Icons.agriculture,
                                    title: l10n.tr('help_farmer_q'),
                                    body: l10n.tr('help_farmer_a'),
                                  ),
                                ),
                                SizedBox(
                                  width: cardW,
                                  child: _HelpTile(
                                    icon: Icons.storefront,
                                    title: l10n.tr('help_vendor_q'),
                                    body: l10n.tr('help_vendor_a'),
                                  ),
                                ),
                                SizedBox(
                                  width: cardW,
                                  child: _HelpTile(
                                    icon: Icons.support_agent_outlined,
                                    title: l10n.tr('help_support_q'),
                                    body: l10n.tr('help_support_a'),
                                  ),
                                ),
                              ],
                            );
                          },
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

  Widget _buildLeftWelcome(AppLocalizations l10n, bool isWide) {
    return Container(
      padding: EdgeInsets.all(isWide ? 28 : 20),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          const AgriIllustration(
            assetPath: 'assets/images/farmer_welcome.jpg',
            height: 230,
            width: double.infinity,
            fallbackIcon: Icons.agriculture,
            borderRadius: 20,
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.eco,
                  size: 16,
                  color: AppColors.primaryLight,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l10n.tr('welcome_subtitle'),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryLight,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.tr('welcome_title'),
            textAlign: isWide ? TextAlign.left : TextAlign.center,
            style: TextStyle(
              fontSize: isWide ? 36 : 28,
              fontWeight: FontWeight.w900,
              height: 1.15,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.tr('welcome_desc'),
            textAlign: isWide ? TextAlign.left : TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              height: 1.55,
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightRoleCards(
    BuildContext context,
    AppLocalizations l10n,
    AuthService auth,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HoverRoleCard(
          icon: Icons.agriculture,
          title: l10n.tr('im_farmer'),
          description: l10n.tr('im_farmer_desc'),
          loginLabel: l10n.tr('login'),
          registerLabel: l10n.tr('register'),
          onLogin: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const LoginScreen(
                roleHint: AppConstants.roleFarmer,
              ),
            ),
          ),
          onRegister: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const FarmerRegisterScreen(),
            ),
          ),
        ),
        const SizedBox(height: 18),
        _HoverRoleCard(
          icon: Icons.storefront,
          title: l10n.tr('im_vendor'),
          description: l10n.tr('im_vendor_desc'),
          loginLabel: l10n.tr('login'),
          registerLabel: l10n.tr('register'),
          onLogin: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const LoginScreen(
                roleHint: AppConstants.roleVendor,
              ),
            ),
          ),
          onRegister: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const VendorRegisterScreen(),
            ),
          ),
        ),
      ],
    );
  }
}

class _HoverRoleCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final String loginLabel;
  final String registerLabel;
  final VoidCallback onLogin;
  final VoidCallback onRegister;

  const _HoverRoleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.loginLabel,
    required this.registerLabel,
    required this.onLogin,
    required this.onRegister,
  });

  @override
  State<_HoverRoleCard> createState() => _HoverRoleCardState();
}

class _HoverRoleCardState extends State<_HoverRoleCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0.0, _hovered ? -3.0 : 0.0, 0.0),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: _hovered ? AppColors.primary : AppColors.border,
            width: _hovered ? 1.6 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(
                alpha: _hovered ? 0.14 : 0.07,
              ),
              blurRadius: _hovered ? 22 : 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.paleGreen, AppColors.lightGreenBg],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    widget.icon,
                    color: AppColors.primaryDark,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              widget.description,
              style: const TextStyle(
                fontSize: 14.5,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    label: widget.loginLabel,
                    icon: Icons.login,
                    height: 44,
                    onPressed: widget.onLogin,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    label: widget.registerLabel,
                    icon: Icons.person_add_alt_1,
                    height: 44,
                    isOutlined: true,
                    onPressed: widget.onRegister,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _HelpTile({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
