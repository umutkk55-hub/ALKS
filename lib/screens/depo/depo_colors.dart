import 'package:flutter/material.dart';

class AppColors {
  static const Color navyDeep      = Color(0xFF0D1B2A);
  static const Color navyMid       = Color(0xFF1B3A5C);
  static const Color steelAccent   = Color(0xFF4A90D9);
  static const Color alertRed      = Color(0xFFE74C3C);
  static const Color warningAmber  = Color(0xFFF39C12);
  static const Color safeGreen     = Color(0xFF27AE60);
  static const Color coldChain     = Color(0xFF0097A7);
  static const Color general       = Color(0xFF1565C0);
  static const Color bgPrimary     = Color(0xFFF0F4F8);
  static const Color bgCard        = Color(0xFFFFFFFF);
  static const Color border        = Color(0xFFDDE4ED);
  static const Color textPrimary   = Color(0xFF0D1B2A);
  static const Color textSecondary = Color(0xFF5A7184);
  static const Color textMuted     = Color(0xFF94A8B8);
}

class AppText {
  static const appTitle = TextStyle(
    fontSize: 17, fontWeight: FontWeight.w800,
    color: Colors.white, letterSpacing: 0.5,
  );
  static const appSubtitle = TextStyle(
    fontSize: 11, fontWeight: FontWeight.w500,
    color: Color(0xFF9DB8D0), letterSpacing: 1.2,
  );
  static const sectionHeader = TextStyle(
    fontSize: 12, fontWeight: FontWeight.w700,
    color: AppColors.textSecondary, letterSpacing: 1.0,
  );
  static const cardTitle = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: 0.2,
  );
  static const cardSubtitle = TextStyle(
    fontSize: 12, fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );
  static const dataSmall = TextStyle(
    fontSize: 11, fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
  );
  static const badgeStyle = TextStyle(
    fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8,
  );
  static const tabLabel = TextStyle(
    fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.3,
  );
}
