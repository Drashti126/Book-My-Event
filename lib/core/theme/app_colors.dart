import 'package:flutter/material.dart';

class AppColors {
  // Soft Clean Light Minimalist Backgrounds (Apple Style)
  static const Color backgroundDeep = Color(0xFFF1F5F9); // Clean slate-gray ice background
  static const Color backgroundCard = Color(0xFFFFFFFF); // Solid white card to prevent bleed
  static const Color backgroundCardHover = Color(0xFFF8FAFC); // Solid hover state
  
  // Vibrant Premium Accents
  static const Color primaryCyan = Color(0xFF0284C7); // Crisp vibrant sky blue (high-contrast light accent)
  static const Color primaryPurple = Color(0xFF7C3AED); // Crisp violet
  static const Color electricPurple = Color(0xFF8B5CF6); // Premium purple
  
  // Sponsor Branding Gold Accent
  static const Color sponsorGold = Color(0xFFD97706); // Amber Gold
  static const Color sponsorGoldLight = Color(0xFFF59E0B);
  
  // Semantic UI Status Colors
  static const Color statusSuccess = Color(0xFF10B981); // Emerald Green
  static const Color statusError = Color(0xFFEF4444); // Crimson Red
  static const Color statusPending = Color(0xFFF59E0B); // Amber Orange
  
  // High-Contrast Dark Slate Text Overlays
  static const Color textPrimary = Color(0xFF000000); // Pure Black for maximum contrast
  static const Color textSecondary = Color(0xFF1F2937); // Dark Slate for secondary text
  static const Color textMuted = Color(0xFF4B5563); // Darker muted text
  static const Color glassBorder = Color(0x33000000); // Slightly darker border stroke
  
  // Gradients for Banners and Cards
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryCyan, electricPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sponsorGradient = LinearGradient(
    colors: [sponsorGold, sponsorGoldLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGlassGradient = LinearGradient(
    colors: [
      Color(0xCCFFFFFF), // Frosted white opacity
      Color(0x80FFFFFF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
