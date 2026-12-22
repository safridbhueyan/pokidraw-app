import 'package:material_ui/material_ui.dart';

/// Playful, bright, child-friendly color tokens for Little Artist.
abstract final class AppColors {
  // Brand / Primary
  static const Color primary = Color(0xFFFF6B6B); // Coral Red
  static const Color primaryDark = Color(0xFFE04848);
  static const Color secondary = Color(0xFF4ECDC4); // Mint Teal
  static const Color secondaryDark = Color(0xFF2FA89F);
  static const Color accent = Color(0xFFFFD93D); // Sunny Yellow
  static const Color accentDark = Color(0xFFE6B800);
  static const Color lavender = Color(0xFF9B87F5); // Soft Violet
  static const Color sky = Color(0xFF56CCF2); // Sky Blue
  static const Color peach = Color(0xFFFFA07A); // Warm Peach
  static const Color lime = Color(0xFF6BCB77); // Grass Green
  static const Color bubblegum = Color(0xFFFF7EB6); // Bubblegum Pink
  static const Color tangerine = Color(0xFFFF922B); // Orange

  // Surfaces
  static const Color background = Color(0xFFFFFBF5); // Warm Cream
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSoft = Color(0xFFF6F2FF);
  static const Color surfaceWarm = Color(0xFFFFF3E6);
  static const Color outline = Color(0xFFE8E0F0);

  // Text
  static const Color textPrimary = Color(0xFF2D2A4A);
  static const Color textSecondary = Color(0xFF6E6A8A);
  static const Color textOnDark = Color(0xFFFFFFFF);

  // Semantic
  static const Color success = Color(0xFF51CF66);
  static const Color warning = Color(0xFFFFCC00);
  static const Color error = Color(0xFFFF5A5F);
  static const Color info = Color(0xFF4DABF7);

  // Default kid-friendly drawing palette (24 rich colors)
  static const List<Color> drawingPalette = [
    Color(0xFF1F1F24), // Charcoal Black
    Color(0xFFFFFFFF), // Pure White
    Color(0xFF8E8E93), // Slate Gray
    Color(0xFFFF3B30), // Bright Red
    Color(0xFFFF6B6B), // Coral
    Color(0xFFFF7EB6), // Pink
    Color(0xFFD63384), // Berry
    Color(0xFF9B87F5), // Lavender
    Color(0xFF6F42C1), // Purple
    Color(0xFF3F51B5), // Indigo
    Color(0xFF2196F3), // Blue
    Color(0xFF56CCF2), // Sky
    Color(0xFF00BCD4), // Cyan
    Color(0xFF4ECDC4), // Teal
    Color(0xFF2ECC71), // Emerald
    Color(0xFF6BCB77), // Grass Green
    Color(0xFFA3E635), // Lime
    Color(0xFFFFD93D), // Sunny Yellow
    Color(0xFFFFC107), // Amber
    Color(0xFFFF922B), // Orange
    Color(0xFFFF6F00), // Deep Orange
    Color(0xFFA0522D), // Sienna Brown
    Color(0xFF6D4C41), // Chocolate
    Color(0xFFF5CBA7), // Skin Tone Peach
  ];

  static const List<Color> canvasBackgrounds = [
    Color(0xFFFFFFFF),
    Color(0xFFFFFBF0),
    Color(0xFF1C1E26),
    Color(0xFFE3F2FD),
    Color(0xFFFFF0F5),
    Color(0xFFE8F5E9),
    Color(0xFFF3E5F5),
    Color(0xFFFFF8E1),
    Color(0x00000000), // Transparent
  ];

  static const List<LinearGradient> categoryGradients = [
    LinearGradient(
      colors: [Color(0xFFFF8A80), Color(0xFFFF5252)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    LinearGradient(
      colors: [Color(0xFF80CBC4), Color(0xFF26A69A)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    LinearGradient(
      colors: [Color(0xFF90CAF9), Color(0xFF42A5F5)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    LinearGradient(
      colors: [Color(0xFFF48FB1), Color(0xFFEC407A)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    LinearGradient(
      colors: [Color(0xFFB39DDB), Color(0xFF7E57C2)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    LinearGradient(
      colors: [Color(0xFFFFD54F), Color(0xFFFFB300)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    LinearGradient(
      colors: [Color(0xFFA5D6A7), Color(0xFF66BB6A)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    LinearGradient(
      colors: [Color(0xFFFFAB91), Color(0xFFFF7043)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  ];
}
