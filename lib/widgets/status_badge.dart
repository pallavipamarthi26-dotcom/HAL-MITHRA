import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_localizations.dart';

/// Strict green-family colour-coded pill badge for statuses.
class StatusBadge extends StatelessWidget {
  final String text;
  final Color? color;
  final Color? backgroundColor;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.text,
    this.color,
    this.backgroundColor,
    this.icon,
  });

  factory StatusBadge.fromStatus(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
      case 'completed':
      case 'available':
      case 'verified':
      case 'running':
      case 'online':
      case 'excellent':
      case 'resolved':
      case 'normal':
        return StatusBadge(
          text: status,
          color: AppColors.primaryDark,
          backgroundColor: AppColors.lightGreenBg,
          icon: Icons.check_circle_outline,
        );
      case 'pending':
      case 'idle':
      case 'moderate':
      case 'needs attention':
      case 'in review':
        return StatusBadge(
          text: status,
          color: AppColors.primary,
          backgroundColor: AppColors.paleGreen,
          icon: Icons.schedule,
        );
      case 'in progress':
      case 'open':
        return StatusBadge(
          text: status,
          color: Colors.white,
          backgroundColor: AppColors.primary,
          icon: Icons.sync,
        );
      case 'rejected':
      case 'cancelled':
      case 'unavailable':
      case 'booked':
      case 'offline':
      case 'stopped':
      case 'high':
      case 'under repair':
      case 'unverified':
        return StatusBadge(
          text: status,
          color: AppColors.textSecondary,
          backgroundColor: const Color(0xFFE6EBE6),
          icon: Icons.info_outline,
        );
      default:
        return StatusBadge(
          text: status,
          color: AppColors.primaryDark,
          backgroundColor: AppColors.paleGreen,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.watch<AppLocalizations>();
    final displayText = l10n.trStatus(text);
    final fg = color ?? AppColors.primaryDark;
    final bg = backgroundColor ?? AppColors.paleGreen;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: fg == Colors.white
              ? AppColors.primaryDark.withValues(alpha: 0.15)
              : AppColors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            displayText,
            style: TextStyle(
              color: fg,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable dashboard KPI summary card with crisp green agricultural styling.
class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.paleGreen, Color(0xFFCFF2CA)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primaryDark, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
