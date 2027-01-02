import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_localizations.dart';
import '../../widgets/agri_background.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/hala_mitra_logo.dart';
import '../../widgets/language_switcher.dart';
import 'farmer_register_screen.dart';
import 'login_screen.dart';
import 'vendor_register_screen.dart';

/// Lets a new user choose between Farmer Registration and Vendor / CHC Registration.
/// Admin accounts CANNOT be self-registered for security.
class RegisterChoiceScreen extends StatelessWidget {
  const RegisterChoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.watch<AppLocalizations>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text(l10n.tr('create_account')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(child: LanguageSwitcher()),
          ),
        ],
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
                  Text(
                    l10n.tr('choose_role_title'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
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
                        title: l10n.tr('farmer_account'),
                        description: l10n.tr('farmer_account_desc'),
                        buttonLabel: l10n.tr('register_farmer'),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const FarmerRegisterScreen(),
                          ),
                        ),
                      );
                      final vendorCard = _ChoiceCard(
                        icon: Icons.storefront,
                        title: l10n.tr('vendor_account'),
                        description: l10n.tr('vendor_account_desc'),
                        buttonLabel: l10n.tr('register_vendor'),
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
                  Text(
                    l10n.tr('admin_no_self_register'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    ),
                    child: Text(
                      '${l10n.tr('have_account')} ${l10n.tr('login')}',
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
