import 'package:flutter/material.dart';

class SehatKuColors {
  static const Color primary = Color(0xFF0B6E66);
  static const Color primaryBright = Color(0xFF0D9488);
  static const Color primaryDark = Color(0xFF08554F);
  static const Color primarySoft = Color(0xFFE1F5F2);
  static const Color primaryDarkAccent = Color(0xFF5EEAD4);

  static const Color secondary = Color(0xFF0369A1);
  static const Color secondarySoft = Color(0xFFE0F2FE);
  static const Color accentAmber = Color(0xFFD97706);
  static const Color amberSoft = Color(0xFFFEF3C7);
  static const Color amberText = Color(0xFFB45309);
  static const Color success = Color(0xFF15803D);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFEF2F2);
  static const Color dangerText = Color(0xFF991B1B);

  static const Color lightBackground = Color(0xFFF2F6F6);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFEAF2F1);
  static const Color lightBorder = Color(0xFFD9E4E3);
  static const Color lightInkPrimary = Color(0xFF0B1F22);
  static const Color lightInkSecondary = Color(0xFF445A5E);

  static const Color darkBackground = Color(0xFF091315);
  static const Color darkSurface = Color(0xFF112024);
  static const Color darkSurfaceElevated = Color(0xFF182B31);
  static const Color darkBorder = Color(0xFF263E45);
  static const Color darkInkPrimary = Color(0xFFF1F7F7);
  static const Color darkInkSecondary = Color(0xFFB8CCD0);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color surfaceCard(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurface;

  static Color surfaceSubtle(BuildContext context) =>
      isDark(context) ? darkSurfaceElevated : lightSurfaceSubtle;

  static Color borderColor(BuildContext context) =>
      isDark(context) ? darkBorder : lightBorder;

  static Color textPrimary(BuildContext context) =>
      isDark(context) ? darkInkPrimary : lightInkPrimary;

  static Color textSecondary(BuildContext context) =>
      isDark(context) ? darkInkSecondary : lightInkSecondary;

  static Color accentText(BuildContext context) =>
      isDark(context) ? primaryDarkAccent : primaryDark;

  static Color softAccentBg(BuildContext context) =>
      isDark(context) ? const Color(0xFF12363A) : primarySoft;

  static Color statusDangerBg(BuildContext context) =>
      isDark(context) ? const Color(0xFF3F1215) : dangerSoft;

  static Color statusDangerText(BuildContext context) =>
      isDark(context) ? const Color(0xFFFECACA) : dangerText;

  static Color statusSuccessBg(BuildContext context) =>
      isDark(context) ? const Color(0xFF0D2F1C) : successSoft;

  static Color statusSuccessText(BuildContext context) =>
      isDark(context) ? const Color(0xFF86EFAC) : success;

  static Color statusAmberBg(BuildContext context) =>
      isDark(context) ? const Color(0xFF3A2606) : amberSoft;

  static Color statusAmberText(BuildContext context) =>
      isDark(context) ? const Color(0xFFFDE68A) : amberText;
}

class SehatKuTextStyles {
  const SehatKuTextStyles._();

  static const String fontFamily = 'Manrope';

  static TextStyle tabular(
    TextStyle base,
  ) =>
      base.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

class SehatKuResponsive {
  static const double tabletBreakpoint = 650.0;
  static const double desktopBreakpoint = 1040.0;
  // Keeps BottomNavigationBar active at 1024x768 tablet width; switches to NavigationRail on wider desktops.
  static const double railBreakpoint = 1100.0;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tabletBreakpoint;

  static bool usesNavigationRail(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= railBreakpoint;

  static int gridColumns(double width) {
    if (width >= desktopBreakpoint) return 3;
    if (width >= tabletBreakpoint) return 2;
    return 1;
  }

  static double horizontalPadding(double width) {
    if (width >= railBreakpoint) return 32.0;
    if (width >= tabletBreakpoint) return 20.0;
    return 16.0;
  }
}

class SehatKuTheme {
  static TextTheme _buildTextTheme(Color primaryInk, Color secondaryInk) {
    return TextTheme(
      displaySmall: TextStyle(
        fontFamily: SehatKuTextStyles.fontFamily,
        fontSize: 30,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.15,
        color: primaryInk,
      ),
      headlineSmall: TextStyle(
        fontFamily: SehatKuTextStyles.fontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.35,
        height: 1.25,
        color: primaryInk,
      ),
      titleLarge: TextStyle(
        fontFamily: SehatKuTextStyles.fontFamily,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        height: 1.28,
        color: primaryInk,
      ),
      titleMedium: TextStyle(
        fontFamily: SehatKuTextStyles.fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.15,
        height: 1.32,
        color: primaryInk,
      ),
      titleSmall: TextStyle(
        fontFamily: SehatKuTextStyles.fontFamily,
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        height: 1.35,
        color: primaryInk,
      ),
      bodyLarge: TextStyle(
        fontFamily: SehatKuTextStyles.fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.48,
        color: primaryInk,
      ),
      bodyMedium: TextStyle(
        fontFamily: SehatKuTextStyles.fontFamily,
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: primaryInk,
      ),
      bodySmall: TextStyle(
        fontFamily: SehatKuTextStyles.fontFamily,
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: secondaryInk,
      ),
      labelLarge: TextStyle(
        fontFamily: SehatKuTextStyles.fontFamily,
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.05,
        color: primaryInk,
      ),
      labelMedium: TextStyle(
        fontFamily: SehatKuTextStyles.fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: secondaryInk,
      ),
    );
  }

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: SehatKuColors.primary,
      primary: SehatKuColors.primary,
      onPrimary: Colors.white,
      secondary: SehatKuColors.secondary,
      onSecondary: Colors.white,
      surface: SehatKuColors.lightSurface,
      onSurface: SehatKuColors.lightInkPrimary,
      onSurfaceVariant: SehatKuColors.lightInkSecondary,
      outline: SehatKuColors.lightBorder,
      surfaceContainerHighest: SehatKuColors.lightSurfaceSubtle,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: SehatKuColors.lightBackground,
      fontFamily: SehatKuTextStyles.fontFamily,
      textTheme: _buildTextTheme(
        SehatKuColors.lightInkPrimary,
        SehatKuColors.lightInkSecondary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: SehatKuColors.lightSurface,
        foregroundColor: SehatKuColors.lightInkPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        shape: Border(
          bottom: BorderSide(color: SehatKuColors.lightBorder, width: 1),
        ),
        iconTheme: IconThemeData(color: SehatKuColors.lightInkPrimary),
        titleTextStyle: TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.25,
          color: SehatKuColors.lightInkPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: SehatKuColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: SehatKuColors.lightBorder, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: SehatKuColors.lightBorder,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SehatKuColors.lightSurface,
        hintStyle: const TextStyle(
          color: SehatKuColors.lightInkSecondary,
          fontSize: 13.5,
        ),
        labelStyle: const TextStyle(
          color: SehatKuColors.lightInkSecondary,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFBFCFD0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFBFCFD0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: SehatKuColors.primary,
            width: 1.8,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: SehatKuColors.danger, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: SehatKuColors.danger, width: 1.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: SehatKuColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: SehatKuTextStyles.fontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: SehatKuColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: SehatKuTextStyles.fontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: SehatKuColors.primaryDark,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          side: const BorderSide(color: Color(0xFFB3C7C6)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: SehatKuTextStyles.fontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: SehatKuColors.primaryDark,
          textStyle: const TextStyle(
            fontFamily: SehatKuTextStyles.fontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: SehatKuColors.lightSurface,
        selectedColor: SehatKuColors.primary,
        side: const BorderSide(color: SehatKuColors.lightBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        labelStyle: const TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: SehatKuColors.lightInkPrimary,
        ),
        checkmarkColor: Colors.white,
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: SehatKuColors.primaryDark,
        unselectedLabelColor: SehatKuColors.lightInkSecondary,
        indicatorColor: SehatKuColors.primary,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: SehatKuColors.lightBorder,
        labelStyle: TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: SehatKuColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: SehatKuColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: SehatKuColors.lightInkPrimary,
        contentTextStyle: const TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: SehatKuColors.lightSurface,
        selectedItemColor: SehatKuColors.primaryDark,
        unselectedItemColor: SehatKuColors.lightInkSecondary,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          fontWeight: FontWeight.w500,
          fontSize: 11.5,
        ),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: SehatKuColors.lightSurface,
        indicatorColor: SehatKuColors.primarySoft,
        selectedIconTheme: IconThemeData(color: SehatKuColors.primaryDark),
        unselectedIconTheme: IconThemeData(color: SehatKuColors.lightInkSecondary),
        selectedLabelTextStyle: TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          color: SehatKuColors.primaryDark,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          color: SehatKuColors.lightInkSecondary,
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: SehatKuColors.primaryBright,
      primary: SehatKuColors.primaryDarkAccent,
      onPrimary: SehatKuColors.darkBackground,
      secondary: const Color(0xFF7DD3FC),
      onSecondary: SehatKuColors.darkBackground,
      surface: SehatKuColors.darkSurface,
      onSurface: SehatKuColors.darkInkPrimary,
      onSurfaceVariant: SehatKuColors.darkInkSecondary,
      outline: SehatKuColors.darkBorder,
      surfaceContainerHighest: SehatKuColors.darkSurfaceElevated,
      brightness: Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: SehatKuColors.darkBackground,
      fontFamily: SehatKuTextStyles.fontFamily,
      textTheme: _buildTextTheme(
        SehatKuColors.darkInkPrimary,
        SehatKuColors.darkInkSecondary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: SehatKuColors.darkSurface,
        foregroundColor: SehatKuColors.darkInkPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        shape: Border(
          bottom: BorderSide(color: SehatKuColors.darkBorder, width: 1),
        ),
        iconTheme: IconThemeData(color: SehatKuColors.darkInkPrimary),
        titleTextStyle: TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.25,
          color: SehatKuColors.darkInkPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: SehatKuColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: SehatKuColors.darkBorder, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: SehatKuColors.darkBorder,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SehatKuColors.darkSurfaceElevated,
        hintStyle: const TextStyle(
          color: SehatKuColors.darkInkSecondary,
          fontSize: 13.5,
        ),
        labelStyle: const TextStyle(
          color: SehatKuColors.darkInkSecondary,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: SehatKuColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: SehatKuColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: SehatKuColors.primaryDarkAccent,
            width: 1.8,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFCA5A5), width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFCA5A5), width: 1.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: SehatKuColors.primaryDarkAccent,
          foregroundColor: SehatKuColors.darkBackground,
          elevation: 0,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: SehatKuTextStyles.fontFamily,
            fontWeight: FontWeight.w800,
            fontSize: 13.5,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: SehatKuColors.primaryDarkAccent,
          foregroundColor: SehatKuColors.darkBackground,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: SehatKuTextStyles.fontFamily,
            fontWeight: FontWeight.w800,
            fontSize: 13.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: SehatKuColors.primaryDarkAccent,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          side: const BorderSide(color: Color(0xFF33545E)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: SehatKuTextStyles.fontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: SehatKuColors.primaryDarkAccent,
          textStyle: const TextStyle(
            fontFamily: SehatKuTextStyles.fontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: SehatKuColors.darkSurfaceElevated,
        selectedColor: SehatKuColors.primaryDarkAccent,
        side: const BorderSide(color: SehatKuColors.darkBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        labelStyle: const TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: SehatKuColors.darkInkPrimary,
        ),
        checkmarkColor: SehatKuColors.darkBackground,
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: SehatKuColors.primaryDarkAccent,
        unselectedLabelColor: SehatKuColors.darkInkSecondary,
        indicatorColor: SehatKuColors.primaryDarkAccent,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: SehatKuColors.darkBorder,
        labelStyle: TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: SehatKuColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: SehatKuColors.darkBorder),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: SehatKuColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: SehatKuColors.darkInkPrimary,
        contentTextStyle: const TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          color: SehatKuColors.darkBackground,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: SehatKuColors.darkSurface,
        selectedItemColor: SehatKuColors.primaryDarkAccent,
        unselectedItemColor: SehatKuColors.darkInkSecondary,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          fontWeight: FontWeight.w500,
          fontSize: 11.5,
        ),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: SehatKuColors.darkSurface,
        indicatorColor: Color(0xFF164348),
        selectedIconTheme: IconThemeData(color: SehatKuColors.primaryDarkAccent),
        unselectedIconTheme: IconThemeData(color: SehatKuColors.darkInkSecondary),
        selectedLabelTextStyle: TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          color: SehatKuColors.primaryDarkAccent,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          color: SehatKuColors.darkInkSecondary,
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
      ),
    );
  }
}
