import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_localizations.dart';

/// Tractor-and-leaf agricultural logo for HALA-MITRA in the strict green palette.
class HalaMitraLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final bool lightText;

  const HalaMitraLogo({
    super.key,
    this.size = 42,
    this.showText = true,
    this.lightText = false,
  });

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: lightText ? null : AppColors.bannerGradient,
        color: lightText ? Colors.white : null,
        borderRadius: BorderRadius.circular(size * 0.30),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.18),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.agriculture,
            color: lightText ? AppColors.primaryDark : Colors.white,
            size: size * 0.58,
          ),
          Positioned(
            right: size * 0.11,
            top: size * 0.11,
            child: Icon(
              Icons.eco,
              color: lightText ? AppColors.primary : AppColors.primaryLight,
              size: size * 0.27,
            ),
          ),
        ],
      ),
    );

    if (!showText) return badge;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        badge,
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.watch<AppLocalizations>().tr('app_name'),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(
                  fontSize: size * 0.43,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: lightText ? Colors.white : AppColors.primaryDark,
                ),
              ),
              Text(
                context.watch<AppLocalizations>().tr('app_short_tagline'),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(
                  fontSize: size * 0.24,
                  fontWeight: FontWeight.w600,
                  color: lightText
                      ? AppColors.primaryLight
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
