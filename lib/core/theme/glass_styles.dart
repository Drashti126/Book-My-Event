import 'dart:ui';
import 'package:flutter/material.dart';
import 'app_colors.dart';

class GlassStyles {
  // Global backdrop filter blur settings
  static const double blurX = 16.0;
  static const double blurY = 16.0;

  static ImageFilter get blurFilter => ImageFilter.blur(sigmaX: blurX, sigmaY: blurY);

  // Standard Glass Panel Decoration
  static BoxDecoration glassDecoration({
    double opacity = 0.65, // Frost overlay
    double borderOpacity = 0.25,
    double borderRadius = 20.0,
    Color? customColor,
  }) {
    return BoxDecoration(
      color: (customColor ?? Colors.white).withValues(alpha: opacity),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: const Color(0xFFE2E8F0).withValues(alpha: borderOpacity),
        width: 1.0,
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF0F172A).withValues(alpha: 0.05),
          blurRadius: 16,
          offset: const Offset(0, 8),
        )
      ],
    );
  }

  // Interactive Glass Glowing Panel (used for highlighted items or sponsored banners)
  static BoxDecoration glassGlowDecoration({
    required Color glowColor,
    double opacity = 0.7,
    double borderOpacity = 0.3,
    double borderRadius = 20.0,
  }) {
    return BoxDecoration(
      color: Colors.white.withValues(alpha: opacity),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: glowColor.withValues(alpha: borderOpacity),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: glowColor.withValues(alpha: 0.06),
          blurRadius: 15,
          spreadRadius: 1,
          offset: const Offset(0, 4),
        )
      ],
    );
  }

  // Visual dynamic island styling (Keep it elegant slate!)
  static BoxDecoration dynamicIslandDecoration() {
    return BoxDecoration(
      color: const Color(0xFF0F172A), // Dark slate island is extremely premium!
      borderRadius: BorderRadius.circular(25),
      border: Border.all(
        color: Colors.white10,
        width: 0.8,
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.primaryCyan.withValues(alpha: 0.1),
          blurRadius: 12,
          spreadRadius: 1,
        )
      ],
    );
  }
}
