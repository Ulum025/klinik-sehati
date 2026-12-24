import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet warna & tipografi aksesibel resmi Klinik Sehati dari Figma
/// (node 2424:1494 · Palet warna & tipografi aksesibel).
class SehatiColors {
  // Palet dasar
  static const Color ivory = Color(0xFFFFF8E8); // Latar utama hangat
  static const Color warmWhite = Color(0xFFFFFEFA); // Kartu, input, dialog
  static const Color leafGreen = Color(0xFF17645B); // Tombol utama & navigasi
  static const Color leafGreenDark = Color(0xFF0E4942); // Gradient & pressed
  static const Color leafGreenBright = Color(0xFF1F7F73); // Highlight modern
  static const Color softMint = Color(0xFFDDF1E9); // Pilihan aktif & sukses
  static const Color sage = Color(0xFFA8D8CC); // Aksen logo & ilustrasi
  static const Color forestInk = Color(0xFF18332F); // Judul & isi utama (12.8:1)
  static const Color slateGreen = Color(0xFF48665E); // Teks pendukung
  static const Color sageBorder = Color(0xFF768E84); // Batas input & kontrol
  static const Color softDivider = Color(0xFFE6E1D3); // Garis pemisah halus
  static const Color cardShadow = Color(0x1417645B); // Bayangan ambient emerald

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

  // Skala tipografi Figma (node 2424:1498)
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
        height: 20,
      );

  static TextStyle get button => _poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20,
      );

  static TextStyle get caption => _poppins(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 19,
        color: SehatiColors.slateGreen,
      );

  static TextStyle get eyebrow => _poppins(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 16,
        color: SehatiColors.leafGreen,
        letterSpacing: 1.0,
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
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: sectionTitle,
      ),
      cardTheme: CardThemeData(
        color: SehatiColors.warmWhite,
        elevation: 1.5,
        shadowColor: SehatiColors.cardShadow,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
          side: BorderSide(
            color: SehatiColors.softDivider.withValues(alpha: 0.9),
            width: 1,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SehatiColors.warmWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        labelStyle: label.copyWith(color: SehatiColors.slateGreen),
        hintStyle: body.copyWith(
          fontSize: 14,
          color: SehatiColors.sageBorder,
        ),
        errorStyle: caption.copyWith(
          fontSize: 12,
          color: SehatiColors.errorFg,
          fontWeight: FontWeight.w500,
        ),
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
          borderSide: const BorderSide(color: SehatiColors.leafGreen, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: SehatiColors.errorFg, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: SehatiColors.errorFg, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: SehatiColors.leafGreen,
          foregroundColor: SehatiColors.warmWhite,
          minimumSize: const Size.fromHeight(50),
          textStyle: button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusControl),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: SehatiColors.leafGreen,
          minimumSize: const Size.fromHeight(50),
          side: const BorderSide(color: SehatiColors.leafGreen, width: 1.3),
          textStyle: button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusControl),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: SehatiColors.leafGreen,
          textStyle: button,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: SehatiColors.warmWhite,
        indicatorColor: SehatiColors.softMint,
        elevation: 0,
        height: 70,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.poppins(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? SehatiColors.leafGreen : SehatiColors.slateGreen,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? SehatiColors.leafGreen : SehatiColors.slateGreen,
            size: 22,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: SehatiColors.warmWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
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
