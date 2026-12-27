import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Token warna dari `DESIGN.md` (Figma `QpBrs5DedBbstLJBrdA5Qu`).
abstract final class AppColors {
  static const Color primary = Color(0xFF18181B);
  static const Color background = Color(0xFFF6F7F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFEBECEF);
  static const Color borderInput = Color(0xFFE5E7EB);
  static const Color subtle = Color(0xFFF3F4F6);
  static const Color disabled = Color(0xFFF4F4F5);
  static const Color textPrimary = Color(0xFF18181B);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textMuted = Color(0xFF9CA3AF);
  static const Color inverse = Color(0xFFFFFFFF);
  static const Color pastelBlue = Color(0xFFEAF3FB);
  static const Color pastelCream = Color(0xFFFDF6EC);
  static const Color pastelPeach = Color(0xFFFDEEEB);
  static const Color rating = Color(0xFFF59E0B);
  static const Color like = Color(0xFFEF4444);
  static const Color destructive = Color(0xFFDC2626);
  static const Color success = Color(0xFF16A34A);
  static const Color navIndicator = Color(0xFFE4E4E7);
}

/// Text style Plus Jakarta Sans dari `DESIGN.md`.
abstract final class AppText {
  static TextStyle _style({
    required double size,
    required double lineHeight,
    required FontWeight weight,
    double letterSpacing = 0,
    Color color = AppColors.textPrimary,
  }) => GoogleFonts.plusJakartaSans(
    fontSize: size,
    height: lineHeight / size,
    fontWeight: weight,
    letterSpacing: letterSpacing,
    color: color,
  );

  static final TextStyle headingPage = _style(
    size: 20,
    lineHeight: 26,
    weight: FontWeight.w700,
    letterSpacing: -0.3,
  );
  static final TextStyle headingPlace = _style(
    size: 18,
    lineHeight: 24,
    weight: FontWeight.w700,
    letterSpacing: -0.25,
  );
  static final TextStyle headingSection = _style(
    size: 15,
    lineHeight: 20,
    weight: FontWeight.w700,
    letterSpacing: -0.15,
  );
  static final TextStyle detailTitle = _style(
    size: 16,
    lineHeight: 21,
    weight: FontWeight.w700,
    letterSpacing: -0.25,
  );
  static final TextStyle titleCard = _style(
    size: 14,
    lineHeight: 19,
    weight: FontWeight.w600,
    letterSpacing: -0.1,
  );
  static final TextStyle carouselPlace = _style(
    size: 12.5,
    lineHeight: 19,
    weight: FontWeight.w600,
    letterSpacing: -0.1,
  );
  static final TextStyle bodyRegular = _style(
    size: 13,
    lineHeight: 19,
    weight: FontWeight.w400,
  );
  static final TextStyle bodyMedium = _style(
    size: 13,
    lineHeight: 19,
    weight: FontWeight.w500,
  );
  static final TextStyle captionMeta = _style(
    size: 12,
    lineHeight: 16,
    weight: FontWeight.w500,
  );
  static final TextStyle captionSmall = _style(
    size: 11,
    lineHeight: 14,
    weight: FontWeight.w500,
  );
  static final TextStyle labelButton = _style(
    size: 14,
    lineHeight: 18,
    weight: FontWeight.w600,
  );
  static final TextStyle labelPill = _style(
    size: 11,
    lineHeight: 14,
    weight: FontWeight.w600,
  );
  static final TextStyle labelNav = _style(
    size: 11,
    lineHeight: 14,
    weight: FontWeight.w600,
    letterSpacing: 0.1,
  );
}

/// Elevation/Card: drop shadow 0 2 blur 8, #18181B 4%.
const BoxShadow kElevationCard = BoxShadow(
  color: Color(0x0A18181B),
  blurRadius: 8,
  offset: Offset(0, 2),
);

/// Kartu putih dengan border tipis dan Elevation/Card.
BoxDecoration appCardDecoration({
  double radius = 16,
  bool shadow = true,
  Color borderColor = AppColors.border,
  Color color = AppColors.surface,
}) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: borderColor),
  boxShadow: shadow ? const [kElevationCard] : null,
);

ThemeData buildAppTheme() {
  final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
  final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
    bodyColor: AppColors.textPrimary,
    displayColor: AppColors.textPrimary,
  );

  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppColors.primary,
        onPrimary: AppColors.inverse,
        secondary: AppColors.textSecondary,
        onSecondary: AppColors.inverse,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.destructive,
        onError: AppColors.inverse,
        errorContainer: AppColors.pastelPeach,
        onErrorContainer: AppColors.textPrimary,
        outline: AppColors.borderInput,
        outlineVariant: AppColors.border,
      );

  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.borderInput),
  );

  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppText.headingSection,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.inverse,
        disabledBackgroundColor: AppColors.disabled,
        disabledForegroundColor: AppColors.textMuted,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: AppText.labelButton,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        side: const BorderSide(color: AppColors.borderInput),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: AppText.labelButton,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        minimumSize: const Size(44, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: AppText.labelButton,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      hintStyle: AppText.bodyRegular.copyWith(color: AppColors.textMuted),
      labelStyle: AppText.bodyRegular.copyWith(color: AppColors.textSecondary),
      floatingLabelStyle: AppText.captionMeta.copyWith(
        color: AppColors.textSecondary,
      ),
      prefixIconColor: AppColors.textSecondary,
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      disabledBorder: inputBorder,
      errorBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: AppColors.destructive),
      ),
      focusedErrorBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: AppColors.destructive, width: 1.5),
      ),
      errorStyle: AppText.captionSmall.copyWith(color: AppColors.destructive),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: AppText.headingPlace,
      contentTextStyle: AppText.bodyRegular.copyWith(
        color: AppColors.textSecondary,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.primary,
      contentTextStyle: AppText.bodyRegular.copyWith(color: AppColors.inverse),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: 1,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: AppColors.navIndicator,
      indicatorShape: const StadiumBorder(),
    ),
  );
}
