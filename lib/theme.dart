import 'package:flutter/material.dart';

class AppTheme {
  static const Color darkCarbon = Color(0xFF17110F);
  static const Color emberRed = Color(0xFFD94F30);
  static const Color saffronGold = Color(0xFFFFB347);
  static const Color cream = Color(0xFFFFF6EA);
  static const Color cardCream = Color(0xFFFFFCF7);
  static const Color borderGray = Color(0xFFF0DCCB);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color moss = Color(0xFF2E7D62);
  static const Color plum = Color(0xFF5E2A5F);
  static const Color ink = Color(0xFF33211A);

  static const LinearGradient appGradient = LinearGradient(
    colors: [Color(0xFFFFF4E8), Color(0xFFFFE2C2), Color(0xFFF7D4CA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFFD94F30), Color(0xFFFF8A3D), Color(0xFFFFC663)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient panelGradient = LinearGradient(
    colors: [Color(0xFFFFFCF7), Color(0xFFFFF1E3)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static List<BoxShadow> get panelShadow => const [
    BoxShadow(color: Color(0x1E6C3117), blurRadius: 30, offset: Offset(0, 18)),
  ];

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: cream,

      colorScheme: const ColorScheme.light(
        primary: emberRed,
        secondary: saffronGold,
        tertiary: moss,
        surface: cardCream,
        error: Color(0xFFDC2626),
      ),

      fontFamily: 'Inter',
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: ink,
          fontSize: 34,
          fontWeight: FontWeight.w800,
          height: 1.05,
          letterSpacing: -1.1,
        ),
        headlineMedium: TextStyle(
          color: ink,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
        ),
        titleLarge: TextStyle(
          color: ink,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        titleMedium: TextStyle(color: ink, fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(color: darkCarbon, height: 1.5),
        bodyMedium: TextStyle(color: Color(0xFF6A5144), height: 1.45),
        labelLarge: TextStyle(
          color: pureWhite,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: pureWhite.withValues(alpha: 0.72),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: borderGray, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: borderGray, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: emberRed, width: 1.8),
        ),
        labelStyle: const TextStyle(
          color: Color(0xFF7A6458),
          fontWeight: FontWeight.w600,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkCarbon,
          foregroundColor: pureWhite,
          minimumSize: const Size.fromHeight(58),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.1,
          ),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: emberRed,
          foregroundColor: pureWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),

      cardTheme: CardThemeData(
        color: cardCream,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: const BorderSide(color: borderGray, width: 1),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: pureWhite.withValues(alpha: 0.92),
        indicatorColor: saffronGold.withValues(alpha: 0.26),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w600,
            color: states.contains(WidgetState.selected) ? ink : darkCarbon,
          ),
        ),
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: ink),
        titleTextStyle: TextStyle(
          color: ink,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
        ),
      ),
    );
  }

  static BoxDecoration get pageDecoration =>
      const BoxDecoration(gradient: appGradient);

  static Widget decoratedPage({
    required Widget child,
    bool includeBottomGlow = true,
  }) {
    return Container(
      decoration: pageDecoration,
      child: Stack(
        children: [
          Positioned(
            top: -70,
            right: -20,
            child: _glowOrb(
              size: 220,
              color: saffronGold.withValues(alpha: 0.26),
            ),
          ),
          Positioned(
            top: 110,
            left: -50,
            child: _glowOrb(size: 180, color: emberRed.withValues(alpha: 0.15)),
          ),
          if (includeBottomGlow)
            Positioned(
              bottom: -60,
              right: -30,
              child: _glowOrb(size: 240, color: plum.withValues(alpha: 0.10)),
            ),
          SafeArea(child: child),
        ],
      ),
    );
  }

  static BoxDecoration glassCardDecoration({double radius = 28}) {
    return BoxDecoration(
      gradient: panelGradient,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: pureWhite.withValues(alpha: 0.85)),
      boxShadow: panelShadow,
    );
  }

  static Widget _glowOrb({required double size, required Color color}) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [BoxShadow(color: color, blurRadius: 40, spreadRadius: 8)],
        ),
      ),
    );
  }
}
