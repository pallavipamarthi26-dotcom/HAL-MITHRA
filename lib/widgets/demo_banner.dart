import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../utils/app_colors.dart';

/// Clearly notifies users whenever Demo Mode / sample telemetry is shown,
/// styled strictly in the HALA-MITRA green palette.
class DemoBanner extends StatelessWidget {
  final String? customMessage;

  const DemoBanner({super.key, this.customMessage});

  @override
  Widget build(BuildContext context) {
    if (FirebaseService.isInitialized && customMessage == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.paleGreen,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.eco_outlined, size: 18, color: AppColors.primaryDark),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              customMessage ??
                  'DEMO MODE: Firebase is not configured yet. Showing clearly '
                      'labelled sample data for preview. See docs/FIREBASE_SETUP.md '
                      'to connect your Firebase project.',
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
