import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Brand ──────────────────────────────────────────────────────────────────
  static const Color ink      = Color(0xFF0E0C0A);
  static const Color inkLight = Color(0xFF1C1915);
  static const Color inkMid   = Color(0xFF2A2520);

  static const Color cream     = Color(0xFFF5EDD8);
  static const Color creamMid  = Color(0xFFE8D9BF);
  static const Color creamDark = Color(0xFFBFA882);

  static const Color bronze      = Color(0xFFC49A5A);
  static const Color bronzeLight = Color(0xFFD4AF72);
  static const Color bronzeDark  = Color(0xFF9A7640);

  // ── Surface ────────────────────────────────────────────────────────────────
  static const Color surface         = Color(0xFF171410);
  static const Color surfaceElevated = Color(0xFF211E19);
  static const Color surfaceBorder   = Color(0xFF2E2A23);

  // ── Text ──────────────────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFFF5EDD8);
  static const Color textSecondary = Color(0xFF8C8070);
  static const Color textHint      = Color(0xFF4A4438);

  // ── State ─────────────────────────────────────────────────────────────────
  static const Color error      = Color(0xFFE05A4E);
  static const Color errorLight = Color(0xFF3D1A18);
  static const Color success    = Color(0xFF5AB88A);

  // ── Misc ──────────────────────────────────────────────────────────────────
  static const Color divider = Color(0xFF2A2520);
  static Color get overlay => const Color(0xFF0E0C0A).withOpacity(0.72);
}
