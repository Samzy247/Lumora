import 'package:flutter/material.dart';

/// Colours that never change between light and dark.
class LumoraColors {
  static const primary = Color(0xFF1BA97F);
  static const primaryLight = Color(0xFF2CCB9C);
  static const primaryDeep = Color(0xFF14946E);
  static const error = Color(0xFFD64545);
  static const brandDark = Color(0xFF0A5C2E); // logo green
}

/// Colours that DO change. Read them with `context.c.mint`, `context.c.text`, ...
class LumoraPalette extends ThemeExtension<LumoraPalette> {
  const LumoraPalette({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.inset,
    required this.mint,
    required this.mintStrong,
    required this.text,
    required this.muted,
    required this.brand,
    required this.border,
    required this.shadowLight,
    required this.shadowDark,
  });

  final bool isDark;
  final Color background;
  final Color surface; // face of raised cards
  final Color inset; // face of pressed-in areas / inputs
  final Color mint;
  final Color mintStrong;
  final Color text;
  final Color muted;
  final Color brand;
  final Color border;
  final Color shadowLight; // highlight (top-left light source)
  final Color shadowDark; // shade (bottom-right)

  static const light = LumoraPalette(
    isDark: false,
    background: Color(0xFFE7EEEA),
    surface: Color(0xFFEDF3EF),
    inset: Color(0xFFDFE8E3),
    mint: Color(0xFFDCEEE4),
    mintStrong: Color(0xFFC6E4D4),
    text: Color(0xFF1F2D2A),
    muted: Color(0xFF66756F),
    brand: Color(0xFF0A5C2E),
    border: Color(0xFFD0E0D7),
    shadowLight: Color(0xFFFFFFFF),
    shadowDark: Color(0xFFA7BBB1),
  );

  static const dark = LumoraPalette(
    isDark: true,
    background: Color(0xFF111915),
    surface: Color(0xFF17211D),
    inset: Color(0xFF0E1511),
    mint: Color(0xFF1C2D26),
    mintStrong: Color(0xFF284036),
    text: Color(0xFFE8F1ED),
    muted: Color(0xFF93A39C),
    brand: Color(0xFF7BE0B0),
    border: Color(0xFF22332B),
    shadowLight: Color(0xFF243229),
    shadowDark: Color(0xFF070B09),
  );

  @override
  LumoraPalette copyWith({Color? background, Color? surface}) => LumoraPalette(
        isDark: isDark,
        background: background ?? this.background,
        surface: surface ?? this.surface,
        inset: inset,
        mint: mint,
        mintStrong: mintStrong,
        text: text,
        muted: muted,
        brand: brand,
        border: border,
        shadowLight: shadowLight,
        shadowDark: shadowDark,
      );

  @override
  LumoraPalette lerp(ThemeExtension<LumoraPalette>? other, double t) {
    if (other is! LumoraPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return LumoraPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      background: l(background, other.background),
      surface: l(surface, other.surface),
      inset: l(inset, other.inset),
      mint: l(mint, other.mint),
      mintStrong: l(mintStrong, other.mintStrong),
      text: l(text, other.text),
      muted: l(muted, other.muted),
      brand: l(brand, other.brand),
      border: l(border, other.border),
      shadowLight: l(shadowLight, other.shadowLight),
      shadowDark: l(shadowDark, other.shadowDark),
    );
  }
}

extension PaletteX on BuildContext {
  LumoraPalette get c => Theme.of(this).extension<LumoraPalette>()!;
}

/// Raised-letter look: a highlight on the top-left edge, a shade on the bottom-right.
List<Shadow> embossShadows(LumoraPalette p, {double strength = 1}) => [
      Shadow(
        color: p.shadowLight.withOpacity(p.isDark ? 0.35 * strength : 0.95 * strength),
        offset: const Offset(-1, -1),
        blurRadius: 1,
      ),
      Shadow(
        color: p.shadowDark.withOpacity(p.isDark ? 0.9 * strength : 0.55 * strength),
        offset: const Offset(1.5, 1.5),
        blurRadius: 2,
      ),
    ];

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
  OutlineInputBorder field(Color color, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: w),
      );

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
      headlineMedium: base.headlineMedium?.copyWith(
          fontSize: 27, fontWeight: FontWeight.w700, color: p.text, shadows: embossShadows(p)),
      titleMedium: base.titleMedium?.copyWith(
          fontSize: 17, fontWeight: FontWeight.w700, color: p.text, shadows: embossShadows(p, strength: 0.8)),
      bodyMedium: base.bodyMedium?.copyWith(fontSize: 15, color: p.text),
      bodySmall: base.bodySmall?.copyWith(fontSize: 13, color: p.muted),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.inset,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
      border: field(p.shadowDark.withOpacity(dark ? 0.6 : 0.28)),
      enabledBorder: field(p.shadowDark.withOpacity(dark ? 0.6 : 0.28)),
      focusedBorder: field(LumoraColors.primary, 1.6),
      hintStyle: TextStyle(color: p.muted),
      labelStyle: TextStyle(color: p.muted),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? LumoraColors.primary : p.inset),
        foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Colors.white : p.text),
        side: WidgetStatePropertyAll(BorderSide(color: p.shadowDark.withOpacity(dark ? 0.5 : 0.25))),
      ),
    ),
    dividerTheme: DividerThemeData(color: p.shadowDark.withOpacity(dark ? 0.5 : 0.2), thickness: 1),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
