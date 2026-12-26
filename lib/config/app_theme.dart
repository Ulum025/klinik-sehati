import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet warna & tipografi aksesibel resmi Klinik Sehati dari Figma
/// (node 2111:6454 & 2424:1494 · Identitas Klinik Sehati & design system).
class SehatiColors {
  // Palet dasar nyaman di mata & modern (identitas Klinik Sehati)
  static const Color ivory = Color(0xFFF6F5EE); // Latar hangat lembut (tidak silau)
  static const Color warmWhite = Color(0xFFFFFFFF); // Kartu bersih & input tajam
  static const Color leafGreen = Color(0xFF156158); // Hijau teal utama
  static const Color leafGreenDark = Color(0xFF0D453E); // Pressed state
  static const Color softMint = Color(0xFFE0F2EA); // Pilihan aktif & aksen lembut
  static const Color sage = Color(0xFFA2D5C8); // Aksen logo & ilustrasi
  static const Color forestInk = Color(0xFF142B27); // Teks utama kontras nyaman
  static const Color slateGreen = Color(0xFF526A63); // Teks pendukung lembut
  static const Color sageBorder = Color(0xFFC2D2CB); // Garis kontrol lembut
  static const Color cardBorder = Color(0xFFE1E9E5); // Garis kartu halus modern
  static const Color cardShadow = Color(0x12156158); // Bayangan lembut berlapis
  static const Color softDivider = Color(0xFFE8ECE9); // Garis pemisah bersih

  // Status semantik (selalu dipasangkan dengan ikon + teks)
  static const Color infoFg = Color(0xFF245C85);
  static const Color infoBg = Color(0xFFE6F0F7);

  static const Color successFg = Color(0xFF17645B);
  static const Color successBg = Color(0xFFDDF1E9);

  static const Color warningFg = Color(0xFF805500);
  static const Color warningBg = Color(0xFFFFF0CC);

  static const Color errorFg = Color(0xFF9A3E30);
  static const Color errorBg = Color(0xFFFFF0EC);
}

class SehatiTheme {
  static const double radiusCard = 16;
  static const double radiusControl = 12;
  static const double radiusNav = 28;
  static const double spaceXs = 8;
  static const double spaceMd = 16;
  static const double spaceLg = 24;
  static const double maxContentWidth = 520;
  static const double maxAuthWidth = 420;

  static TextStyle _font({
    required double fontSize,
    required FontWeight fontWeight,
    required double height,
    Color color = SehatiColors.forestInk,
    double letterSpacing = -0.15,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height / fontSize,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  // Skala tipografi profesional modern (Plus Jakarta Sans)
  static TextStyle get pageTitle => _font(
        fontSize: 23,
        fontWeight: FontWeight.w700,
        height: 31,
        letterSpacing: -0.4,
      );

  static TextStyle get sectionTitle => _font(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        height: 24,
        letterSpacing: -0.25,
      );

  static TextStyle get body => _font(
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
        height: 22,
        letterSpacing: -0.05,
      );

  static TextStyle get bodyStrong => _font(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        height: 21,
        letterSpacing: -0.1,
      );

  static TextStyle get label => _font(
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        height: 20,
      );

  static TextStyle get button => _font(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        height: 21,
      );

  static TextStyle get caption => _font(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        height: 19,
        color: SehatiColors.slateGreen,
        letterSpacing: 0,
      );

  static TextStyle get eyebrow => _font(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        height: 16,
        color: SehatiColors.leafGreen,
        letterSpacing: 0.6,
      );

  static ThemeData build() {
    final fontFamily = GoogleFonts.plusJakartaSans().fontFamily;
    final baseText = Typography.material2021().black.apply(
      fontFamily: fontFamily,
      bodyColor: SehatiColors.forestInk,
      displayColor: SehatiColors.forestInk,
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: SehatiColors.ivory,
      colorScheme: ColorScheme.fromSeed(
        seedColor: SehatiColors.leafGreen,
        primary: SehatiColors.leafGreen,
        onPrimary: SehatiColors.warmWhite,
        secondary: SehatiColors.sage,
        onSecondary: SehatiColors.forestInk,
        surface: SehatiColors.warmWhite,
        onSurface: SehatiColors.forestInk,
        error: SehatiColors.errorFg,
        onError: SehatiColors.warmWhite,
      ),
      textTheme: baseText.copyWith(
        headlineSmall: pageTitle,
        titleMedium: sectionTitle,
        bodyMedium: body,
        bodySmall: caption,
        labelLarge: button,
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: SehatiColors.ivory,
        foregroundColor: SehatiColors.forestInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: sectionTitle,
      ),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(Icons.arrow_back_rounded),
        closeButtonIconBuilder: (_) => const Icon(Icons.close_rounded),
      ),
      cardTheme: CardThemeData(
        color: SehatiColors.warmWhite,
        elevation: 1.5,
        shadowColor: SehatiColors.cardShadow,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
          side: const BorderSide(
            color: SehatiColors.cardBorder,
            width: 1,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SehatiColors.warmWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        labelStyle: label.copyWith(color: SehatiColors.slateGreen),
        hintStyle: body.copyWith(
          fontSize: 14,
          color: SehatiColors.slateGreen.withValues(alpha: 0.78),
        ),
        errorStyle: caption.copyWith(
          fontSize: 12,
          color: SehatiColors.errorFg,
          fontWeight: FontWeight.w500,
        ),
        prefixIconColor: SehatiColors.leafGreen,
        suffixIconColor: SehatiColors.leafGreen,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: SehatiColors.sageBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: SehatiColors.sageBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: SehatiColors.leafGreen, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: SehatiColors.errorFg, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: SehatiColors.errorFg, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: SehatiColors.leafGreen,
          foregroundColor: SehatiColors.warmWhite,
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          textStyle: button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusControl),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: SehatiColors.forestInk,
          backgroundColor: SehatiColors.warmWhite,
          minimumSize: const Size.fromHeight(50),
          side: const BorderSide(color: SehatiColors.sageBorder, width: 1),
          textStyle: button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusControl),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: SehatiColors.leafGreen,
          textStyle: label.copyWith(fontWeight: FontWeight.w500),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: SehatiColors.warmWhite,
        elevation: 6,
        shadowColor: SehatiColors.cardShadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: SehatiColors.cardBorder),
        ),
        titleTextStyle: sectionTitle,
        contentTextStyle: body,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: SehatiColors.forestInk,
        contentTextStyle: body.copyWith(
          fontSize: 13.5,
          color: SehatiColors.warmWhite,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusControl),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: SehatiColors.softDivider,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
