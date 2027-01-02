import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_localizations.dart';

/// Compact English / Telugu language toggle usable on any AppBar or page.
/// Updates the entire app immediately without logout or page refresh.
class LanguageSwitcher extends StatelessWidget {
  final bool darkBackground;

  const LanguageSwitcher({super.key, this.darkBackground = false});

  @override
  Widget build(BuildContext context) {
    final l10n = context.watch<AppLocalizations>();

    return PopupMenuButton<String>(
      tooltip: l10n.tr('language'),
      onSelected: l10n.setLanguage,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: darkBackground
              ? Colors.white.withValues(alpha: 0.14)
              : AppColors.paleGreen,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: darkBackground
                ? Colors.white.withValues(alpha: 0.35)
                : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.language,
              size: 17,
              color: darkBackground ? Colors.white : AppColors.primaryDark,
            ),
            const SizedBox(width: 5),
            Text(
              l10n.isTelugu ? 'తెలుగు' : 'EN',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: darkBackground ? Colors.white : AppColors.primaryDark,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.arrow_drop_down,
              size: 18,
              color: darkBackground ? Colors.white : AppColors.primaryDark,
            ),
          ],
        ),
      ),
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'en', child: Text('English')),
        PopupMenuItem(value: 'te', child: Text('తెలుగు (Telugu)')),
      ],
    );
  }
}
