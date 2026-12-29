import 'package:material_ui/material_ui.dart';

/// Skala spasi 4pt & nested radius matematis berstandar Senior UI/UX
/// (`innerRadius = max(6, outerRadius - padding)`).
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

  // Hierarki Radius Konsisten (tanpa campuran 18/28/30 yang acak)
  static const double radiusBadge = 6;
  static const double radiusButton = 10;
  static const double radiusInput = 12;
  static const double radiusCard = 14;
  static const double radiusCardLarge = 16;
  static const double radiusModal = 20;
  static const double radiusHeaderBottom = 24;
  static const double radiusChip = 20;

  // Target sentuh minimum mobile aksesibel (48dp)
  static const double minTouchTarget = 48;

  // Elevasi netral super halus (mengandalkan kontras surface vs canvas, bukan shadow pekat)
  static List<BoxShadow> get elevation1 => const [
        BoxShadow(
          color: Color(0x08072D20),
          blurRadius: 8,
          offset: Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get elevation2 => const [
        BoxShadow(
          color: Color(0x0C072D20),
          blurRadius: 18,
          offset: Offset(0, 6),
        ),
      ];
}
