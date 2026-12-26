import 'package:material_ui/material_ui.dart';

/// Palet warna resmi SMK Al-Mujtama' (kombinasi Hijau Zamrud & Kuning Emas dari logo AMT)
/// dengan dukungan gradasi gelap-emerald dan permukaan Glassmorphism transparan.
abstract final class AppColors {
  // Hijau & Kuning Utama dari Logo AMT
  static const Color brandPrimary = Color(0xFF0A4D35); // Deep Emerald Pine
  static const Color brandPrimaryHover = Color(0xFF073927);
  static const Color brandEmerald = Color(0xFF048743); // Hijau logo AMT
  static const Color brandEmeraldMid = Color(0xFF136947);
  static const Color brandDarkPine = Color(0xFF062C1E);
  static const Color brandAccentYellow = Color(0xFFF3E645); // Kuning logo AMT
  static const Color brandAccentYellowDeep = Color(0xFFD6DC2E);
  static const Color brandSoft = Color(0xFFE6F4ED);
  static const Color brandSoftAccent = Color(0xFFF6F8DC); // Soft yellow-green tint
  static const Color brandSoftBorder = Color(0xFFB7DDD0);
  static const Color sidebarWeb = Color(0xFF062C1E);

  // Material Kartu Pelajar SMK (Hijau Hutan -> Zamrud)
  static const Color cardNavyDark = Color(0xFF072E20);
  static const Color cardNavyLight = Color(0xFF12573D);
  static const Color cardGold = Color(0xFFF3E645);

  // Gradasi Hijau + Kuning AMT
  static const LinearGradient headerEmeraldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF146B48),
      Color(0xFF0A4932),
      Color(0xFF062B1D),
    ],
  );

  static const LinearGradient amtYellowGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFFF3E645),
      Color(0xFFCDE63B),
    ],
  );

  static const LinearGradient greenGoldAccentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF048743),
      Color(0xFFD6DC2E),
    ],
  );

  // Kanvas & Surface Glassmorphism
  static const Color canvasMobile = Color(0xFFEBF4EF);
  static const Color canvasWarmTint = Color(0xFFF9FAE8);
  static const Color canvasWeb = Color(0xFFEBF4EF);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF2F7F4);
  static const Color glassFillLight = Color(0xB8FFFFFF); // ~72% frosted white
  static const Color glassBorderLight = Color(0xC2FFFFFF); // Specular white hairline
  static const Color glassFillDark = Color(0x22FFFFFF);
  static const Color glassBorderDark = Color(0x38FFFFFF);
  static const Color hairline = Color(0x16062C1E);

  // Semantic Status
  static const Color success = Color(0xFF0D7A43);
  static const Color successBg = Color(0xFFDFF6EA);

  static const Color warning = Color(0xFFA16207);
  static const Color warningBg = Color(0xFFFEF7DC);

  static const Color danger = Color(0xFFB91C1C);
  static const Color dangerBg = Color(0xFFFEECEC);

  static const Color info = Color(0xFF0A5C46);
  static const Color infoBg = Color(0xFFE3F4EE);

  // Mode Gelap (Harmonized Deep Emerald Pine Dark Mode)
  static const Color canvasDark = Color(0xFF07140F);
  static const Color surfaceDark = Color(0xFF0E2019);
  static const Color surfaceElevatedDark = Color(0xFF142B22);
  static const Color glassFillDarkCard = Color(0xCC11251D);
  static const Color glassBorderDarkCard = Color(0x2867C298);
  static const Color hairlineDark = Color(0x2456B489);
  static const Color textDarkPrimary = Color(0xFFEAF5EF);
  static const Color textDarkSecondary = Color(0xFFA2BFB1);

  // Neutral Scale (Ink tint ke hijau-pine gelap agar harmonis)
  static const Color neutral900 = Color(0xFF0B1E17);
  static const Color neutral700 = Color(0xFF3E5249);
  static const Color neutral500 = Color(0xFF60746B);
  static const Color neutral400 = Color(0xFF8DA198);
  static const Color neutral200 = Color(0xFFD6E2DC);
  static const Color neutral50 = Color(0xFFF2F7F4);

  // Backward-compatible semantic aliases
  static const Color surfaceCanvas = canvasMobile;
  static const Color borderSubtle = hairline;
  static const Color textPrimary = neutral900;
  static const Color textBody = neutral700;
  static const Color textSecondary = neutral500;
  static const Color ctaPrimary = brandPrimary;
  static const Color brandAccentLime = brandAccentYellow;
  static const Color onlineIndicator = success;
}
