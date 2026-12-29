import 'package:material_ui/material_ui.dart';

/// Palet warna resmi Smart SMK Al-Mujtama' berbasis Split-Complementary Harmony
/// (Deep Emerald Pine 158°, Warm Satin Gold 40°, Academic Sapphire 212°, Terracotta 12°)
/// dengan proporsi visual 60% Netral Berkarakter, 30% Brand & Struktur, 10% Aksen Terarah.
abstract final class AppColors {
  // 30% Identitas Brand: Deep Emerald Pine (Hue ~158°)
  static const Color brandPrimary = Color(0xFF0B4F38); // Deep Emerald Pine
  static const Color brandPrimaryHover = Color(0xFF073A29);
  static const Color brandEmerald = Color(0xFF0E7650); // Emerald aksen seimbang
  static const Color brandEmeraldMid = Color(0xFF146548);
  static const Color brandDarkPine = Color(0xFF072D20);
  static const Color brandSoft = Color(0xFFE6F2EC);
  static const Color brandSoftBorder = Color(0xFFC2DDD0);
  static const Color sidebarWeb = Color(0xFF072D20);

  // 10% Split-Complementary Accent 1: Warm Satin Gold (Hue ~40°, pengganti kuning neon)
  static const Color brandAccentYellow = Color(0xFFE7BA46); // Satin Gold (pada latar gelap)
  static const Color brandAccentYellowDeep = Color(0xFFC28E1C); // Satin Amber
  static const Color brandAccentGoldText = Color(0xFF9A6B0A); // Emas kontras tinggi di putih
  static const Color brandSoftAccent = Color(0xFFFCF6E6); // Cream-Gold sangat lembut

  // 10% Split-Complementary Accent 2: Academic Sapphire (212°) & Terracotta (12°)
  static const Color accentSapphire = Color(0xFF1D5D8C);
  static const Color accentSapphireBg = Color(0xFFEAF2F8);
  static const Color accentTerracotta = Color(0xFFB94D38);
  static const Color accentTerracottaBg = Color(0xFFFBECE8);

  // Material Kartu Pelajar SMK (Deep Pine -> Emerald)
  static const Color cardNavyDark = Color(0xFF072D20);
  static const Color cardNavyLight = Color(0xFF125A40);
  static const Color cardGold = Color(0xFFE7BA46);

  // Gradasi tenang khusus Header & CTA Utama (bebas neon/lime)
  static const LinearGradient headerEmeraldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF136446),
      Color(0xFF0B4933),
      Color(0xFF072D20),
    ],
  );

  static const LinearGradient amtYellowGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFFF1CB62),
      Color(0xFFDEB035),
    ],
  );

  static const LinearGradient greenGoldAccentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0E7650),
      Color(0xFFC28E1C),
    ],
  );

  // 60% Kanvas & Surface Layering (Mengakhiri putih-di-atas-putih)
  static const Color canvasMobile = Color(0xFFF5F7F5); // Warm Sage-Alabaster
  static const Color canvasWarmTint = Color(0xFFEEF2EE);
  static const Color canvasWeb = Color(0xFFFFFFFF);
  static const Color surfaceCard = Color(0xFFFFFFFF); // Kartu putih murni terangkat di atas alabaster
  static const Color surfaceSubtle = Color(0xFFEDF2EE);
  static const Color glassFillLight = Color(0xFFFFFFFF);
  static const Color glassBorderLight = Color(0xFFDFE6E1);
  static const Color glassFillDark = Color(0x22FFFFFF);
  static const Color glassBorderDark = Color(0x38FFFFFF);
  static const Color hairline = Color(0xFFDFE6E1);

  // Semantic Status (Terpisah tegas & konsisten di Light/Dark)
  static const Color success = Color(0xFF0E7647);
  static const Color successBg = Color(0xFFE4F4EC);

  static const Color warning = Color(0xFFB26E0B);
  static const Color warningBg = Color(0xFFFEF4DF);

  static const Color danger = Color(0xFFB93832);
  static const Color dangerBg = Color(0xFFFDECEB);

  static const Color info = accentSapphire;
  static const Color infoBg = accentSapphireBg;

  // Mode Gelap (Calm Deep Pine Obsidian)
  static const Color canvasDark = Color(0xFF08110D);
  static const Color surfaceDark = Color(0xFF101D17);
  static const Color surfaceElevatedDark = Color(0xFF172921);
  static const Color glassFillDarkCard = Color(0xEA101D17);
  static const Color glassBorderDarkCard = Color(0x2E4B8E70);
  static const Color hairlineDark = Color(0x264B8E70);
  static const Color textDarkPrimary = Color(0xFFEEF4F0);
  static const Color textDarkSecondary = Color(0xFF9DB5A9);

  // Neutral Scale (Tinted pine-slate agar menyatu harmonis dengan Emerald)
  static const Color neutral900 = Color(0xFF0F221B);
  static const Color neutral700 = Color(0xFF3E524A);
  static const Color neutral500 = Color(0xFF60746B);
  static const Color neutral400 = Color(0xFF8CA097);
  static const Color neutral200 = Color(0xFFDFE6E1);
  static const Color neutral50 = Color(0xFFF5F7F5);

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
