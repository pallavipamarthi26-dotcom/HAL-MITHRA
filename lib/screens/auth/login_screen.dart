import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_localizations.dart';
import '../../widgets/agri_background.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/demo_banner.dart';
import '../../widgets/hala_mitra_logo.dart';
import '../../widgets/language_switcher.dart';
import '../admin/admin_dashboard_screen.dart';
import '../farmer/farmer_dashboard_screen.dart';
import '../vendor/vendor_dashboard_screen.dart';
import 'forgot_password_screen.dart';
import 'register_choice_screen.dart';

/// Center-aligned Login Screen for Farmer, Vendor, and Admin authentication.
/// Farmer illustrations are intentionally omitted from login pages.
class LoginScreen extends StatefulWidget {
  final bool initialAdminMode;
  final String? roleHint;

  const LoginScreen({
    super.key,
    this.initialAdminMode = false,
    this.roleHint,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _adminNameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  late bool _isAdminMode;

  @override
  void initState() {
    super.initState();
    _isAdminMode = widget.initialAdminMode;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _adminNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _navigateByRole(String role) {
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
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => destination),
      (route) => route.isFirst,
    );
  }

  Future<void> _submitLogin() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthService>();
    final l10n = context.read<AppLocalizations>();

    if (_isAdminMode) {
      final success = await auth.loginAdmin(
        adminName: _adminNameController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;
      final user = auth.currentUser;
      if (success && user != null && user.isAdmin && user.isActive) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.trParams('welcome_back_admin', {'name': user.fullName}),
            ),
            backgroundColor: AppColors.primary,
          ),
        );
        _navigateByRole(AppConstants.roleAdmin);
      }
      return;
    }

    final success = await auth.login(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (success && auth.currentUser != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.trParams(
              'welcome_back_user',
              {'name': auth.currentUser!.fullName},
            ),
          ),
          backgroundColor: AppColors.primary,
        ),
      );
      _navigateByRole(auth.currentUser!.role);
    }
  }

  void _enterDemo(String role) {
    context.read<AuthService>().enterDemoSession(role);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Opened ${role.toUpperCase()} preview in clearly labelled Demo Mode.',
        ),
        backgroundColor: AppColors.primaryDark,
      ),
    );
    _navigateByRole(role);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final l10n = context.watch<AppLocalizations>();

    final String headingText;
    if (_isAdminMode) {
      headingText = l10n.tr('admin_login_title');
    } else if (widget.roleHint == AppConstants.roleFarmer) {
      headingText = l10n.tr('farmer_login_title');
    } else if (widget.roleHint == AppConstants.roleVendor) {
      headingText = l10n.tr('vendor_login_title');
    } else {
      headingText = l10n.tr('login_page_title');
    }

    final loginCard = Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.08),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: HalaMitraLogo(size: 48)),
            const SizedBox(height: 16),
            // Mode Switcher: User Login vs Admin Login
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.paleGreen,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _ModeTabButton(
                      label: l10n.tr('user_login_tab'),
                      icon: Icons.person_outline,
                      selected: !_isAdminMode,
                      onTap: () {
                        auth.clearError();
                        setState(() => _isAdminMode = false);
                      },
                    ),
                  ),
                  Expanded(
                    child: _ModeTabButton(
                      label: l10n.tr('admin_login_tab'),
                      icon: Icons.admin_panel_settings_outlined,
                      selected: _isAdminMode,
                      onTap: () {
                        auth.clearError();
                        setState(() => _isAdminMode = true);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              headingText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _isAdminMode
                  ? l10n.tr('admin_login_subtitle')
                  : l10n.tr('login_subtitle'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 22),
            if (_isAdminMode)
              CustomTextField(
                controller: _adminNameController,
                label: l10n.tr('admin_name'),
                hint: l10n.tr('admin_name_hint'),
                prefixIcon: Icons.admin_panel_settings_outlined,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return l10n.tr('val_enter_admin_name');
                  }
                  return null;
                },
              )
            else
              CustomTextField(
                controller: _emailController,
                label: l10n.tr('email_address'),
                hint: l10n.tr('email_hint'),
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return l10n.tr('val_enter_email');
                  }
                  if (!v.contains('@') || !v.contains('.')) {
                    return l10n.tr('val_valid_email');
                  }
                  return null;
                },
              ),
            const SizedBox(height: 14),
            CustomTextField(
              controller: _passwordController,
              label: l10n.tr('password'),
              prefixIcon: Icons.lock_outline,
              obscureText: _obscurePassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.primary,
                ),
                onPressed: () => setState(
                  () => _obscurePassword = !_obscurePassword,
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return l10n.tr('val_enter_password');
                }
                if (v.length < 6) {
                  return l10n.tr('val_password_len');
                }
                return null;
              },
            ),
            if (!_isAdminMode)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ForgotPasswordScreen(),
                    ),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryDark,
                  ),
                  child: Text(l10n.tr('forgot_password')),
                ),
              )
            else
              const SizedBox(height: 14),
            if (auth.errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.paleGreen,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.primaryDark.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  auth.errorMessage!,
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            CustomButton(
              label: l10n.tr('login'),
              icon: Icons.login,
              isLoading: auth.isLoading,
              fullWidth: true,
              height: 48,
              onPressed: _submitLogin,
            ),
            const SizedBox(height: 14),
            if (!_isAdminMode)
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.tr('no_account'),
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RegisterChoiceScreen(),
                      ),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primaryDark,
                    ),
                    child: Text(
                      l10n.tr('register'),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            if (!FirebaseService.isInitialized) ...[
              const Divider(height: 28, color: AppColors.border),
              const Text(
                'Demo Mode Preview (Firebase Not Configured)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _enterDemo(AppConstants.roleFarmer),
                    icon: const Icon(Icons.agriculture, size: 17),
                    label: const Text('Farmer Demo'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _enterDemo(AppConstants.roleVendor),
                    icon: const Icon(Icons.storefront, size: 17),
                    label: const Text('Vendor Demo'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _enterDemo(AppConstants.roleAdmin),
                    icon: const Icon(Icons.admin_panel_settings, size: 17),
                    label: const Text('Admin Demo'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text(
          headingText,
          style: const TextStyle(
            color: AppColors.primaryDark,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(child: LanguageSwitcher()),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: AgriBackground(
        landscapeOpacity: 0.34,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const DemoBanner(),
                  if (!FirebaseService.isInitialized) const SizedBox(height: 16),
                  loginCard,
                  const SizedBox(height: 14),
                  Text(
                    l10n.tr('phone_otp_note'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: selected ? Colors.white : AppColors.primaryDark,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.primaryDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
