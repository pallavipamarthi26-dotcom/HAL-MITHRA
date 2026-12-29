import 'package:flutter/material.dart';

/// Strict green agricultural colour palette for HALA-MITRA.
///
/// Requested palette:
/// - Primary: #16852B
/// - Dark Green: #075B20
/// - Light Green: #A8E6A0
/// - Pale Green: #E8F7E5
/// - Background: #F2FAEF
/// - White: #FFFFFF
/// - Neutral grey only for secondary text where needed.
///
/// Note: No blue, purple, orange, pink, or red UI theme colours are used.
class AppColors {
  AppColors._();

  // Core agricultural greens
  static const Color primary = Color(0xFF16852B);
  static const Color primaryDark = Color(0xFF075B20);
  static const Color primaryLight = Color(0xFFA8E6A0);
  static const Color accent = Color(0xFF2EA444);
  static const Color paleGreen = Color(0xFFE8F7E5);

  // Backgrounds & surfaces
  static const Color background = Color(0xFFF2FAEF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color softGreen = Color(0xFFE8F7E5);
  static const Color border = Color(0xFFCDE9C9);

  // Text (dark green & neutral greys for strong contrast)
  static const Color textPrimary = Color(0xFF103317);
  static const Color textSecondary = Color(0xFF4F5D51);
  static const Color textMuted = Color(0xFF6E7A70);

  // Semantic status colours kept strictly within green & neutral charcoal family
  static const Color success = Color(0xFF16852B);
  static const Color warning = Color(0xFF2D6A35);
  static const Color error = Color(0xFF075B20);
  static const Color info = Color(0xFF1E7031);

  // Subtle green/neutral badge backgrounds
  static const Color lightGreenBg = Color(0xFFCFF2CA);
  static const Color successBg = Color(0xFFE8F7E5);
  static const Color warningBg = Color(0xFFDDF2DA);
  static const Color errorBg = Color(0xFFECEFED);
  static const Color infoBg = Color(0xFFE3F5E0);

  // Reusable green gradients
  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF075B20), Color(0xFF16852B), Color(0xFF3DA34E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient softFieldGradient = LinearGradient(
    colors: [Color(0xFFF2FAEF), Color(0xFFE8F7E5)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient bannerGradient = LinearGradient(
    colors: [Color(0xFF075B20), Color(0xFF16852B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
