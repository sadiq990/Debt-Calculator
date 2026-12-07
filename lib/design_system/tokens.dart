import 'package:cupertino_ui/cupertino_ui.dart';

/// Ledger Ink design tokens. See DESIGN.md.
abstract final class Space {
  static const xs = 4.0, s = 8.0, m = 12.0, l = 16.0, xl = 24.0, xxl = 32.0;
}

abstract final class Radii {
  static const field = 10.0, card = 16.0, sheet = 28.0;
}

abstract final class Motion {
  static const tap = Duration(milliseconds: 150);
  static const sheet = Duration(milliseconds: 250);
  static const curve = Curves.easeOutCubic;
}

abstract final class Fonts {
  static const display = 'BricolageGrotesque';
  static const body = 'Inter';
}

/// Resolved per brightness.
class Palette {
  const Palette._({
    required this.bg,
    required this.surface,
    required this.primary,
    required this.onPrimary,
    required this.text,
    required this.muted,
    required this.divider,
    required this.owes,
    required this.settled,
    required this.accent,
    required this.owesTint,
    required this.settledTint,
  });

  final Color bg, surface, primary, onPrimary, text, muted, divider, owes, settled, accent, owesTint, settledTint;

  static const light = Palette._(
    bg: Color(0xFFF7F4EE),
    surface: Color(0xFFFFFFFF),
    primary: Color(0xFF1D3557),
    onPrimary: Color(0xFFFFFFFF),
    text: Color(0xFF1A1D21),
    muted: Color(0xFF5F646B),
    divider: Color(0xFFE6E1D8),
    owes: Color(0xFFC8312B),
    settled: Color(0xFF1F7A4D),
    accent: Color(0xFF1C8A5A),
    owesTint: Color(0xFFFBEAE8),
    settledTint: Color(0xFFE6F3EC),
  );

  static const dark = Palette._(
    bg: Color(0xFF111315),
    surface: Color(0xFF1A1D21),
    primary: Color(0xFF8FB3E8),
    onPrimary: Color(0xFF0E1A2B),
    text: Color(0xFFF2F0EC),
    muted: Color(0xFF9AA0A8),
    divider: Color(0xFF2A2E34),
    owes: Color(0xFFFF7A70),
    settled: Color(0xFF5CCB8F),
    accent: Color(0xFF5CCB8F),
    owesTint: Color(0xFF3A1F1D),
    settledTint: Color(0xFF173226),
  );

  static Palette of(BuildContext context) =>
      CupertinoTheme.brightnessOf(context) == Brightness.dark ? dark : light;
}

/// Text styles. Numbers use tabular figures so columns line up.
abstract final class TextStyles {
  static const _tnum = [FontFeature.tabularFigures()];

  static TextStyle display(Palette p) => TextStyle(
      fontFamily: Fonts.display, fontSize: 40, fontWeight: FontWeight.w700,
      letterSpacing: -1, height: 1.05, color: p.text, fontFeatures: _tnum);
  static TextStyle title(Palette p) => TextStyle(
      fontFamily: Fonts.display, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.3, color: p.text);
  static TextStyle headline(Palette p) =>
      TextStyle(fontFamily: Fonts.body, fontSize: 17, fontWeight: FontWeight.w600, color: p.text);
  static TextStyle body(Palette p) =>
      TextStyle(fontFamily: Fonts.body, fontSize: 16, height: 1.35, color: p.text);
  static TextStyle caption(Palette p) =>
      TextStyle(fontFamily: Fonts.body, fontSize: 13, color: p.muted, letterSpacing: 0.1);
  static TextStyle amount(Palette p, Color color, {double size = 17}) => TextStyle(
      fontFamily: Fonts.display, fontSize: size, fontWeight: FontWeight.w700, color: color, fontFeatures: _tnum);
}
