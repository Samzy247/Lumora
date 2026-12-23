import 'package:flutter/material.dart';

/// Colours that never change between light and dark.
class LumoraColors {
  static const primary = Color(0xFF1BA97F);
  static const error = Color(0xFFD64545);
  static const brandDark = Color(0xFF0A5C2E); // logo green (snackbars etc.)
}

/// Colours that DO change. Read them with `context.c.mint`, `context.c.text`, ...
class LumoraPalette extends ThemeExtension<LumoraPalette> {
  const LumoraPalette({
    required this.background,
    required this.surface,
    required this.mint,
    required this.mintStrong,
    required this.text,
    required this.muted,
    required this.brand,
    required this.border,
  });

  final Color background;
  final Color surface;
  final Color mint;
  final Color mintStrong;
  final Color text;
  final Color muted;
  final Color brand;
  final Color border;

  static const light = LumoraPalette(
    background: Color(0xFFF6F9F7),
    surface: Colors.white,
    mint: Color(0xFFE6F6EE),
    mintStrong: Color(0xFFCFEEDE),
    text: Color(0xFF1F2D2A),
    muted: Color(0xFF6B7A75),
    brand: Color(0xFF0A5C2E),
    border: Color(0xFFCFEEDE),
  );

  static const dark = LumoraPalette(
    background: Color(0xFF0E1512),
    surface: Color(0xFF16201C),
    mint: Color(0xFF1A2B24),
    mintStrong: Color(0xFF24392F),
    text: Color(0xFFE8F1ED),
    muted: Color(0xFF93A39C),
    brand: Color(0xFF7BE0B0),
    border: Color(0xFF24392F),
  );

  @override
  LumoraPalette copyWith({
    Color? background, Color? surface, Color? mint, Color? mintStrong,
    Color? text, Color? muted, Color? brand, Color? border,
  }) =>
      LumoraPalette(
        background: background ?? this.background,
        surface: surface ?? this.surface,
        mint: mint ?? this.mint,
        mintStrong: mintStrong ?? this.mintStrong,
        text: text ?? this.text,
        muted: muted ?? this.muted,
        brand: brand ?? this.brand,
        border: border ?? this.border,
      );

  @override
  LumoraPalette lerp(ThemeExtension<LumoraPalette>? other, double t) {
    if (other is! LumoraPalette) return this;
    return LumoraPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      mint: Color.lerp(mint, other.mint, t)!,
      mintStrong: Color.lerp(mintStrong, other.mintStrong, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      border: Color.lerp(border, other.border, t)!,
    );
  }
}

extension PaletteX on BuildContext {
  LumoraPalette get c => Theme.of(this).extension<LumoraPalette>()!;
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final p = dark ? LumoraPalette.dark : LumoraPalette.light;

  final scheme = ColorScheme.fromSeed(
    seedColor: LumoraColors.primary,
    brightness: brightness,
  ).copyWith(
    primary: LumoraColors.primary,
    surface: p.surface,
    onSurface: p.text,
    onSurfaceVariant: p.muted,
    outline: p.border,
  );

  final base = ThemeData(brightness: brightness).textTheme.apply(bodyColor: p.text, displayColor: p.text);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    extensions: [p],
    scaffoldBackgroundColor: p.background,
    canvasColor: p.background,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: p.text,
      centerTitle: true,
    ),
    textTheme: base.copyWith(
      headlineMedium: base.headlineMedium?.copyWith(fontSize: 26, fontWeight: FontWeight.w600, color: p.text),
      titleMedium: base.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w600, color: p.text),
      bodyMedium: base.bodyMedium?.copyWith(fontSize: 15, color: p.text),
      bodySmall: base.bodySmall?.copyWith(fontSize: 13, color: p.muted),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.border)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: LumoraColors.primary, width: 1.5),
      ),
      hintStyle: TextStyle(color: p.muted),
      labelStyle: TextStyle(color: p.muted),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: LumoraColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: LumoraColors.primary.withOpacity(0.5),
        disabledForegroundColor: Colors.white70,
        minimumSize: const Size.fromHeight(52),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.surface,
      indicatorColor: p.mint,
      surfaceTintColor: Colors.transparent,
    ),
    dividerTheme: DividerThemeData(color: p.border),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
