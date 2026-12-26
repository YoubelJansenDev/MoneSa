import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens synced strictly with docs/DESIGN_SYSTEM.md (Dark & Light Liquid Glass).
@immutable
class MoneSaColors extends ThemeExtension<MoneSaColors> {
  const MoneSaColors({
    required this.bgCanvas,
    required this.orb1,
    required this.orb2,
    required this.orb3,
    required this.glassBgStart,
    required this.glassBgEnd,
    required this.glassElevatedStart,
    required this.glassElevatedEnd,
    required this.glassModalBg,
    required this.inputBg,
    required this.inputBorder,
    required this.glassBorder,
    required this.glassSpecular,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accentPrimary,
    required this.accentPrimaryFg,
    required this.emerald,
    required this.emeraldSoft,
    required this.rose,
    required this.roseSoft,
    required this.sky,
    required this.warning,
    required this.barInactive,
  });

  final Color bgCanvas;
  final Color orb1;
  final Color orb2;
  final Color orb3;
  final Color glassBgStart;
  final Color glassBgEnd;
  final Color glassElevatedStart;
  final Color glassElevatedEnd;
  final Color glassModalBg;
  final Color inputBg;
  final Color inputBorder;
  final Color glassBorder;
  final Color glassSpecular;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accentPrimary;
  final Color accentPrimaryFg;
  final Color emerald;
  final Color emeraldSoft;
  final Color rose;
  final Color roseSoft;
  final Color sky;
  final Color warning;
  final Color barInactive;

  static const dark = MoneSaColors(
    bgCanvas: Color(0xFF070A10),
    orb1: Color(0x3834D399),
    orb2: Color(0x2E38BDF8),
    orb3: Color(0x298B5CF6),
    glassBgStart: Color(0x16FFFFFF),
    glassBgEnd: Color(0x09FFFFFF),
    glassElevatedStart: Color(0x1DFFFFFF),
    glassElevatedEnd: Color(0x0DFFFFFF),
    glassModalBg: Color(0xF0121722),
    inputBg: Color(0xB80A0E16),
    inputBorder: Color(0x24FFFFFF),
    glassBorder: Color(0x1FFFFFFF),
    glassSpecular: Color(0x38FFFFFF),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFA1B0C5),
    textMuted: Color(0xFF64748B),
    accentPrimary: Color(0xFFFFFFFF),
    accentPrimaryFg: Color(0xFF090D16),
    emerald: Color(0xFF34D399),
    emeraldSoft: Color(0x2934D399),
    rose: Color(0xFFFB7185),
    roseSoft: Color(0x29FB7185),
    sky: Color(0xFF38BDF8),
    warning: Color(0xFFFBBF24),
    barInactive: Color(0x1FFFFFFF),
  );

  static const light = MoneSaColors(
    bgCanvas: Color(0xFFEFF4FA),
    orb1: Color(0x3610B981),
    orb2: Color(0x3638BDF8),
    orb3: Color(0x30A78BFA),
    glassBgStart: Color(0xD1FFFFFF),
    glassBgEnd: Color(0x94FFFFFF),
    glassElevatedStart: Color(0xF0FFFFFF),
    glassElevatedEnd: Color(0xB8FFFFFF),
    glassModalBg: Color(0xF5FFFFFF),
    inputBg: Color(0xEBF1F5F9),
    inputBorder: Color(0x1F0F172A),
    glassBorder: Color(0xE6FFFFFF),
    glassSpecular: Color(0xF5FFFFFF),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF94A3B8),
    accentPrimary: Color(0xFF0F172A),
    accentPrimaryFg: Color(0xFFFFFFFF),
    emerald: Color(0xFF059669),
    emeraldSoft: Color(0x21059669),
    rose: Color(0xFFE11D48),
    roseSoft: Color(0x1FE11D48),
    sky: Color(0xFF0284C7),
    warning: Color(0xFFD97706),
    barInactive: Color(0x1A0F172A),
  );

  @override
  MoneSaColors copyWith({Color? bgCanvas}) {
    return MoneSaColors(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      orb1: orb1,
      orb2: orb2,
      orb3: orb3,
      glassBgStart: glassBgStart,
      glassBgEnd: glassBgEnd,
      glassElevatedStart: glassElevatedStart,
      glassElevatedEnd: glassElevatedEnd,
      glassModalBg: glassModalBg,
      inputBg: inputBg,
      inputBorder: inputBorder,
      glassBorder: glassBorder,
      glassSpecular: glassSpecular,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      textMuted: textMuted,
      accentPrimary: accentPrimary,
      accentPrimaryFg: accentPrimaryFg,
      emerald: emerald,
      emeraldSoft: emeraldSoft,
      rose: rose,
      roseSoft: roseSoft,
      sky: sky,
      warning: warning,
      barInactive: barInactive,
    );
  }

  @override
  MoneSaColors lerp(ThemeExtension<MoneSaColors>? other, double t) {
    if (other is! MoneSaColors) return this;
    return MoneSaColors(
      bgCanvas: Color.lerp(bgCanvas, other.bgCanvas, t)!,
      orb1: Color.lerp(orb1, other.orb1, t)!,
      orb2: Color.lerp(orb2, other.orb2, t)!,
      orb3: Color.lerp(orb3, other.orb3, t)!,
      glassBgStart: Color.lerp(glassBgStart, other.glassBgStart, t)!,
      glassBgEnd: Color.lerp(glassBgEnd, other.glassBgEnd, t)!,
      glassElevatedStart: Color.lerp(glassElevatedStart, other.glassElevatedStart, t)!,
      glassElevatedEnd: Color.lerp(glassElevatedEnd, other.glassElevatedEnd, t)!,
      glassModalBg: Color.lerp(glassModalBg, other.glassModalBg, t)!,
      inputBg: Color.lerp(inputBg, other.inputBg, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      glassSpecular: Color.lerp(glassSpecular, other.glassSpecular, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accentPrimary: Color.lerp(accentPrimary, other.accentPrimary, t)!,
      accentPrimaryFg: Color.lerp(accentPrimaryFg, other.accentPrimaryFg, t)!,
      emerald: Color.lerp(emerald, other.emerald, t)!,
      emeraldSoft: Color.lerp(emeraldSoft, other.emeraldSoft, t)!,
      rose: Color.lerp(rose, other.rose, t)!,
      roseSoft: Color.lerp(roseSoft, other.roseSoft, t)!,
      sky: Color.lerp(sky, other.sky, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      barInactive: Color.lerp(barInactive, other.barInactive, t)!,
    );
  }
}

extension MoneSaThemeX on BuildContext {
  MoneSaColors get colors => Theme.of(this).extension<MoneSaColors>()!;
}

class MoneSaTheme {
  static ThemeData build(Brightness brightness, {bool useGoogleFonts = true}) {
    final c = brightness == Brightness.dark ? MoneSaColors.dark : MoneSaColors.light;
    final rawTextTheme =
        brightness == Brightness.dark ? ThemeData.dark().textTheme : ThemeData.light().textTheme;
    final baseText = (useGoogleFonts ? GoogleFonts.interTextTheme(rawTextTheme) : rawTextTheme)
        .apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: c.bgCanvas,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.emerald,
        onPrimary: c.accentPrimaryFg,
        secondary: c.sky,
        onSecondary: c.accentPrimaryFg,
        error: c.rose,
        onError: Colors.white,
        surface: c.glassModalBg,
        onSurface: c.textPrimary,
      ),
      textTheme: baseText,
      extensions: [c],
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.inputBg,
        hintStyle: TextStyle(color: c.textMuted, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c.emerald, width: 1.4),
        ),
      ),
    );
  }

  static TextStyle displayNum(
    BuildContext context, {
    double size = 28,
    FontWeight weight = FontWeight.w800,
    Color? color,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color ?? context.colors.textPrimary,
      letterSpacing: -0.6,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
