import 'package:material_ui/material_ui.dart';

/// Skala spacing 4px & radius berjenjang (nested radius) mengikuti aturan Unslop.
abstract final class AppSpacing {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;

  // Alias kompatibilitas
  static const double xs = s4;
  static const double sm = s8;
  static const double md = s12;
  static const double lg = s16;
  static const double xl = s24;

  // Radius standar (inner = outer - padding, minimal 4)
  static const double radiusBadge = 6;
  static const double radiusButton = 8;
  static const double radiusCard = 12;
  static const double radiusModal = 16;
  static const double radiusChip = 20;

  // Target sentuh minimum mobile (48dp)
  static const double minTouchTarget = 48;

  // Neutral elevation shadows (tanpa colored glow)
  static List<BoxShadow> get elevation1 => const [
        BoxShadow(
          color: Color(0x0D000000),
          blurRadius: 2,
          offset: Offset(0, 1),
        ),
      ];

  static List<BoxShadow> get elevation2 => const [
        BoxShadow(
          color: Color(0x0F000000),
          blurRadius: 24,
          offset: Offset(0, 8),
        ),
      ];
}
