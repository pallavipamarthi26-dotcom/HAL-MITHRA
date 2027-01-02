import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_localizations.dart';
import '../../widgets/agri_background.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/demo_banner.dart';
import '../../widgets/language_switcher.dart';
import '../vendor/vendor_dashboard_screen.dart';
import 'login_screen.dart';

/// Bilingual Vendor / Custom Hiring Centre (CHC) Registration Form.
class VendorRegisterScreen extends StatefulWidget {
  const VendorRegisterScreen({super.key});

  @override
  State<VendorRegisterScreen> createState() => _VendorRegisterScreenState();
}

class _VendorRegisterScreenState extends State<VendorRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _orgCtrl = TextEditingController();
  final _villageCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _orgCtrl.dispose();
    _villageCtrl.dispose();
    _districtCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthService>();
    final l10n = context.read<AppLocalizations>();
    final ok = await auth.registerVendor(
      vendorName: _nameCtrl.text,
      phone: _phoneCtrl.text,
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
      organizationName: _orgCtrl.text,
      village: _villageCtrl.text,
      district: _districtCtrl.text,
      address: _addressCtrl.text,
    );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tr('vendor_created_msg')),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const VendorDashboardScreen()),
        (route) => route.isFirst,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final l10n = context.watch<AppLocalizations>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text(l10n.tr('vendor_registration')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(child: LanguageSwitcher()),
          ),
        ],
      ),
      body: AgriBackground(
        landscapeOpacity: 0.30,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  const DemoBanner(),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryDark.withValues(alpha: 0.06),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.tr('register_vendor'),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.tr('vendor_verification_note'),
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 18),
                          CustomTextField(
                            controller: _nameCtrl,
                            label: l10n.tr('vendor_name'),
                            prefixIcon: Icons.person_outline,
                            validator: (v) => (v == null || v.trim().length < 2)
                                ? l10n.tr('val_enter_vendor_name')
                                : null,
                          ),
                          const SizedBox(height: 12),
                          CustomTextField(
                            controller: _orgCtrl,
                            label: l10n.tr('chc_org_name'),
                            prefixIcon: Icons.business_outlined,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? l10n.tr('val_enter_org_name')
                                : null,
                          ),
                          const SizedBox(height: 12),
                          CustomTextField(
                            controller: _phoneCtrl,
                            label: l10n.tr('mobile_number'),
                            prefixIcon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            validator: (v) {
                              final digits =
                                  (v ?? '').replaceAll(RegExp(r'\D'), '');
                              if (digits.length < 10) {
                                return l10n.tr('val_enter_phone');
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          CustomTextField(
                            controller: _emailCtrl,
                            label: l10n.tr('email_address'),
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) {
                              if (v == null ||
                                  !v.contains('@') ||
                                  !v.contains('.')) {
                                return l10n.tr('val_valid_email');
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          CustomTextField(
                            controller: _passwordCtrl,
                            label: l10n.tr('password'),
                            prefixIcon: Icons.lock_outline,
                            obscureText: _obscure,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                            validator: (v) => (v == null || v.length < 6)
                                ? l10n.tr('val_password_len')
                                : null,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: CustomTextField(
                                  controller: _villageCtrl,
                                  label: l10n.tr('village'),
                                  prefixIcon: Icons.home_outlined,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? l10n.tr('val_required')
                                          : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: CustomTextField(
                                  controller: _districtCtrl,
                                  label: l10n.tr('district'),
                                  prefixIcon: Icons.location_city_outlined,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? l10n.tr('val_required')
                                          : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          CustomTextField(
                            controller: _addressCtrl,
                            label: l10n.tr('full_address'),
                            prefixIcon: Icons.pin_drop_outlined,
                            maxLines: 2,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? l10n.tr('val_enter_address')
                                : null,
                          ),
                          if (auth.errorMessage != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.errorBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                auth.errorMessage!,
                                style: const TextStyle(
                                  color: AppColors.error,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          CustomButton(
                            label: l10n.tr('create_vendor_btn'),
                            icon: Icons.storefront,
                            isLoading: auth.isLoading,
                            fullWidth: true,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: () => Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(
                                  roleHint: AppConstants.roleVendor,
                                ),
                              ),
                            ),
                            child: Text(l10n.tr('already_registered_login')),
                          ),
                        ],
                      ),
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
