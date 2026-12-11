import 'package:flutter/material.dart';

/// Contains all the standard color palettes and semantic colors used throughout the application design.
class AppColors {
  static const Color primary500 = Color(0xFF194D37);
  static const Color primary600 = Color(0xFF103B29);
  static const Color primary400 = Color(0xFF8CD5A1);
  static const Color accent = Color(0xFF34A853);

  static const Color secondary500 = Color(0xFFF5B942);
  static const Color secondary600 = Color(0xFF795500);
  static const Color secondary400 = Color(0xFFFFD986);

  static const Color grey900 = Color(0xFF111827);
  static const Color grey800 = Color(0xFF1F2937);
  static const Color grey700 = Color(0xFF374151);
  static const Color grey600 = Color(0xFF4B5563);
  static const Color grey500 = Color(0xFF6B7280);
  static const Color grey400 = Color(0xFF9CA3AF);
  static const Color grey300 = Color(0xFFD1D5DB);
  static const Color grey200 = Color(0xFFE5E7EB);
  static const Color grey100 = Color(0xFFF3F4F6);
  static const Color grey50 = Color(0xFFFAFAFA);

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  static const Color success500 = Color(0xFF216E3A);
  static const Color warning500 = Color(0xFF795500);
  static const Color error500 = Color(0xFFB32626);
  static const Color errorAccent = Color(0xFFD64545);
  static const Color info500 = Color(0xFF18618C);
  static const Color successDark = Color(0xFF8CD5A1);
  static const Color warningDark = Color(0xFFFFD986);
  static const Color errorDark = Color(0xFFFFB4AB);
  static const Color infoDark = Color(0xFF98CCF0);
  static const Color lightSecondaryText = Color(0xFF59675F);
  static const Color darkSecondaryText = Color(0xFFB7C7BC);
  static const Color lightOutline = Color(0xFF76847B);
  static const Color darkOutline = Color(0xFF84988A);
  static const Color lightOutlineVariant = Color(0xFFD4DED5);
  static const Color darkOutlineVariant = Color(0xFF3D5144);
  static const Color lightContainer = Color(0xFFEDF2EA);
  static const Color darkContainer = Color(0xFF26382D);
  static const Color lightPrimaryContainer = Color(0xFFC7EED2);
  static const Color darkPrimaryContainer = Color(0xFF254F36);
  static const Color lightErrorContainer = Color(0xFFFFDAD6);
  static const Color darkErrorContainer = Color(0xFF662522);

  static Color black50 = black.withValues(alpha: 0.5);
  static Color black25 = black.withValues(alpha: 0.25);
  static Color black10 = black.withValues(alpha: 0.10);

  static Color white80 = white.withValues(alpha: 0.80);
  static Color white50 = white.withValues(alpha: 0.50);
  static Color white20 = white.withValues(alpha: 0.20);

  static const Color lightBackground = Color(0xFFF6F8F4);
  static const Color lightCard = white;
  static const Color lightText = Color(0xFF17231C);

  static const Color darkBackground = Color(0xFF101713);
  static const Color darkCard = Color(0xFF1C2921);
  static const Color darkText = Color(0xFFE4EEE6);

  // Explore Module Category Card Colors
  static const List<Color> exploreLightCards = [
    Color(0xFFFFF3E0),
    Color(0xFFE8F5E8),
    Color(0xFFE3F2FD),
    Color(0xFFFFEBEE),
    Color(0xFFF3E5F5),
    Color(0xFFFFFDE7),
    Color(0xFFE0F7FA),
    Color(0xFFFCE4EC),
  ];

  static const List<Color> exploreDarkCards = [
    Color(0xFF332800),
    Color(0xFF0A2B0A),
    Color(0xFF0A1929),
    Color(0xFF2D0A0A),
    Color(0xFF1A0A2B),
    Color(0xFF2B2800),
    Color(0xFF002B2B),
    Color(0xFF2B0A14),
  ];

  // Address Module Label Colors
  static const Color addressLabelHome = Color(0xFF6366F1);
  static const Color addressLabelWork = Color(0xFF0EA5E9);
  static const Color addressLabelOther = Color(0xFF8B5CF6);

  // Chat Module Colors
  static const Color chatErrorBackground = Color.fromRGBO(244, 67, 54, 0.1);
  static Color chatErrorIcon = const Color.fromRGBO(244, 67, 54, 0.7);
  static const Color chatErrorText = Color(0xFFF44336);
}
