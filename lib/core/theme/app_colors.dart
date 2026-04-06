import 'package:flutter/material.dart';

/// NovaLingua Design System Colors
/// "Vibrant Learning" palette — inviting, modern, appeals to all ages.
class AppColors {
  AppColors._();

  // ── Primary (Rich Indigo) ──
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryContainer = Color(0xFF6366F1);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFFC7D2FE);
  static const Color primaryFixed = Color(0xFFE0E7FF);
  static const Color primaryFixedDim = Color(0xFFA5B4FC);

  // ── Secondary (Warm Rose / Coral) ──
  static const Color secondary = Color(0xFFE11D48);
  static const Color secondaryContainer = Color(0xFFFB7185);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color onSecondaryContainer = Color(0xFF881337);

  // ── Tertiary (Emerald Green) ──
  static const Color tertiary = Color(0xFF064E3B);
  static const Color tertiaryContainer = Color(0xFF059669);
  static const Color onTertiaryContainer = Color(0xFF34D399);
  static const Color tertiaryFixed = Color(0xFFA7F3D0);
  static const Color tertiaryFixedDim = Color(0xFF6EE7B7);

  // ── Error ──
  static const Color error = Color(0xFFDC2626);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color onErrorContainer = Color(0xFF991B1B);

  // ── Surface & Background ──
  static const Color surface = Color(0xFFFAFAF9);
  static const Color surfaceBright = Color(0xFFFAFAF9);
  static const Color surfaceContainer = Color(0xFFF1F0EE);
  static const Color surfaceContainerHigh = Color(0xFFE8E7E5);
  static const Color surfaceContainerHighest = Color(0xFFDFDEDC);
  static const Color surfaceContainerLow = Color(0xFFF5F4F2);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceDim = Color(0xFFD6D5D3);
  static const Color surfaceVariant = Color(0xFFE8E7E5);

  // ── On Surface ──
  static const Color onSurface = Color(0xFF1C1917);
  static const Color onSurfaceVariant = Color(0xFF57534E);
  static const Color inverseSurface = Color(0xFF292524);
  static const Color inverseOnSurface = Color(0xFFF5F5F4);
  static const Color inversePrimary = Color(0xFFA5B4FC);

  // ── Outline ──
  static const Color outline = Color(0xFF78716C);
  static const Color outlineVariant = Color(0xFFD6D3D1);

  // ── Activity Card Colors (Vibrant & Playful) ──
  static const Color readingOrange = Color(0xFFFB923C);
  static const Color speakingTeal = Color(0xFF2DD4BF);
  static const Color writingBlue = Color(0xFF60A5FA);
  static const Color listeningPurple = Color(0xFFA78BFA);

  // ── Gradients ──
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
  );

  static const LinearGradient progressGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF059669), Color(0xFF34D399)],
  );

  static const LinearGradient warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF43F5E), Color(0xFFFB923C)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF4F46E5), Color(0xFF6D28D9)],
  );

  // ── Splash Screen ──
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF312E81), Color(0xFF4F46E5), Color(0xFF7C3AED)],
  );

  static const LinearGradient splashButtonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFF472B6), Color(0xFFFB923C)],
  );

  // ── Auth Screen ──
  static const LinearGradient authHeaderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED), Color(0xFF9333EA)],
  );
}
