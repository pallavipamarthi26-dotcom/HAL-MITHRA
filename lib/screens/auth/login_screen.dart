import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../widgets/agri_background.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/demo_banner.dart';
import '../../widgets/hala_mitra_logo.dart';
import '../admin/admin_dashboard_screen.dart';
import '../farmer/farmer_dashboard_screen.dart';
import '../vendor/vendor_dashboard_screen.dart';
import 'forgot_password_screen.dart';
import 'register_choice_screen.dart';

/// Secure Firebase Authentication login screen with green agricultural styling
/// and cartoon Indian farmer illustration. Existing auth flow and fields are preserved.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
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
    final success = await auth.login(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (success && auth.currentUser != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome back, ${auth.currentUser!.fullName}!'),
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
    final isWide = MediaQuery.of(context).size.width >= 860;

    final illustrationPanel = Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.16),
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
            height: 205,
            width: double.infinity,
            fallbackIcon: Icons.agriculture,
            borderRadius: 18,
          ),
          const SizedBox(height: 16),
          const Text(
            'Smart Farming Starts Here',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Rent trusted tractors and implements, manage bookings, and monitor farm machinery in real time.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );

    final loginCard = Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.08),
            blurRadius: 20,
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
            const SizedBox(height: 18),
            const Text(
              'Welcome Back',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Sign in with your registered email and password',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 22),
            CustomTextField(
              controller: _emailController,
              label: 'Email Address',
              hint: 'name@example.com',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Please enter your email address';
                }
                if (!v.contains('@') || !v.contains('.')) {
                  return 'Please enter a valid email address';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            CustomTextField(
              controller: _passwordController,
              label: 'Password',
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
                  return 'Please enter your password';
                }
                if (v.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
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
                child: const Text('Forgot Password?'),
              ),
            ),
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
              label: 'Login',
              icon: Icons.login,
              isLoading: auth.isLoading,
              fullWidth: true,
              height: 48,
              onPressed: _submitLogin,
            ),
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  "Don't have an account?",
                  style: TextStyle(color: AppColors.textSecondary),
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
                  child: const Text(
                    'Register',
                    style: TextStyle(fontWeight: FontWeight.w800),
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
        title: const Text(
          'Login to HALA-MITRA',
          style: TextStyle(
            color: AppColors.primaryDark,
            fontWeight: FontWeight.w700,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: AgriBackground(
        landscapeOpacity: 0.42,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isWide ? 900 : 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const DemoBanner(),
                  if (!FirebaseService.isInitialized) const SizedBox(height: 16),
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 5, child: illustrationPanel),
                        const SizedBox(width: 24),
                        Expanded(flex: 5, child: loginCard),
                      ],
                    )
                  else ...[
                    const Center(
                      child: AgriIllustration(
                        assetPath: 'assets/images/farmer_avatar.jpg',
                        height: 112,
                        width: 112,
                        fallbackIcon: Icons.agriculture,
                        borderRadius: 56,
                      ),
                    ),
                    const SizedBox(height: 16),
                    loginCard,
                  ],
                  const SizedBox(height: 14),
                  const Text(
                    'Phone OTP login can be enabled as a separate Firebase Auth provider once your project is linked.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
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
