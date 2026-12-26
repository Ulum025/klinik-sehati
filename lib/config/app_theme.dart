import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet warna & tipografi aksesibel resmi Klinik Sehati dari Figma
/// (node 2111:6454 & 2424:1494 · Identitas Klinik Sehati & design system).
class SehatiColors {
  // Palet dasar persis Figma
  static const Color ivory = Color(0xFFFFF8E8); // Latar utama hangat
  static const Color warmWhite = Color(0xFFFFFEFA); // Kartu, input, dialog
  static const Color leafGreen = Color(0xFF17645B); // Tombol utama & navigasi
  static const Color leafGreenDark = Color(0xFF0E4942); // Pressed state
  static const Color softMint = Color(0xFFDDF1E9); // Pilihan aktif & hero card
  static const Color sage = Color(0xFFA8D8CC); // Aksen logo & ilustrasi
  static const Color forestInk = Color(0xFF18332F); // Judul & isi utama
  static const Color slateGreen = Color(0xFF48665E); // Teks pendukung
  static const Color sageBorder = Color(0xFFB5C7BF); // Garis kontrol lembut
  static const Color cardBorder = Color(0xFFDCE7E2); // Garis kartu halus modern
  static const Color cardShadow = Color(0x1417645B); // Bayangan lembut hijau teal
  static const Color softDivider = Color(0xFFE7E2D6); // Garis pemisah halus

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

  static TextStyle _poppins({
    required double fontSize,
    required FontWeight fontWeight,
    required double height,
    Color color = SehatiColors.forestInk,
    double letterSpacing = 0,
  }) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height / fontSize,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  // Skala tipografi Figma (24 / 18 / 16 / 14 px)
  static TextStyle get pageTitle => _poppins(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 34,
      );

  static TextStyle get sectionTitle => _poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 26,
      );

  static TextStyle get body => _poppins(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 23,
      );

  static TextStyle get bodyStrong => _poppins(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 23,
      );

  static TextStyle get label => _poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 22,
      );

  static TextStyle get button => _poppins(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 22,
      );

  static TextStyle get caption => _poppins(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 20,
        color: SehatiColors.slateGreen,
      );

  static TextStyle get eyebrow => _poppins(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 18,
        color: SehatiColors.leafGreen,
        letterSpacing: 0.4,
      );

  static ThemeData build() {
    final poppinsFamily = GoogleFonts.poppins().fontFamily;
    final baseText = Typography.material2021().black.apply(
      fontFamily: poppinsFamily,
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
