import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../widgets/agri_background.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/hala_mitra_logo.dart';
import 'farmer_register_screen.dart';
import 'login_screen.dart';
import 'vendor_register_screen.dart';

/// Lets a new user choose between Farmer Registration and Vendor / CHC Registration.
/// Admin accounts CANNOT be self-registered for security.
class RegisterChoiceScreen extends StatelessWidget {
  const RegisterChoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text('Create an Account'),
      ),
      body: AgriBackground(
        landscapeOpacity: 0.34,
        child: Center(
          child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              children: [
                const HalaMitraLogo(size: 50),
                const SizedBox(height: 18),
                const Text(
                  'Choose how you want to use HALA-MITRA',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 24),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 600;
                    final farmerCard = _ChoiceCard(
                      icon: Icons.agriculture,
                      title: 'Farmer Account',
                      description:
                          'Search tractors & implements, compare rental rates, send bookings, and track machine status.',
                      buttonLabel: 'Register as Farmer',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FarmerRegisterScreen(),
                        ),
                      ),
                    );
                    final vendorCard = _ChoiceCard(
                      icon: Icons.storefront,
                      title: 'Vendor / CHC Account',
                      description:
                          'List agricultural machinery with photos, accept or reject bookings, and log maintenance records.',
                      buttonLabel: 'Register as Vendor',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const VendorRegisterScreen(),
                        ),
                      ),
                    );
                    return isWide
                        ? Row(
                            children: [
                              Expanded(child: farmerCard),
                              const SizedBox(width: 16),
                              Expanded(child: vendorCard),
                            ],
                          )
                        : Column(
                            children: [
                              farmerCard,
                              const SizedBox(height: 16),
                              vendorCard,
                            ],
                          );
                  },
                ),
                const SizedBox(height: 18),
                const Text(
                  'Note: Administrator accounts are assigned securely through Firebase Console / trusted server setup — users cannot register themselves as Admin.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                  child: const Text('Already have an account? Login'),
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

class _ChoiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String buttonLabel;
  final VoidCallback onTap;

  const _ChoiceCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.softGreen,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 36, color: AppColors.primary),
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
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          CustomButton(
            label: buttonLabel,
            onPressed: onTap,
            fullWidth: true,
          ),
        ],
      ),
    );
  }
}
