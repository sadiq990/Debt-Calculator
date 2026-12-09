import 'package:cupertino_ui/cupertino_ui.dart';

/// "Ink" design tokens. See DESIGN.md.
abstract final class Space {
  static const xs = 4.0, s = 8.0, m = 12.0, l = 16.0, xl = 24.0, xxl = 32.0, xxxl = 48.0;
}

abstract final class Radii {
  static const field = 14.0, tile = 18.0, card = 24.0, hero = 30.0;
}

abstract final class Motion {
  static const press = Duration(milliseconds: 120);
  static const standard = Duration(milliseconds: 240);
  static const curve = Curves.easeOutCubic;

  /// Respects iOS Reduce Motion.
  static Duration of(BuildContext context, Duration d) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : d;
}

abstract final class Fonts {
  static const display = 'BricolageGrotesque';
  static const body = 'Inter';
}

/// iOS-style continuous corners.
ShapeBorder squircle(double radius, {BorderSide side = BorderSide.none}) =>
    RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(radius), side: side);

/// Semantic colours, resolved per brightness.
class Palette {
  const Palette._({
    required this.dark,
    required this.bg,
    required this.surface,
    required this.fill,
    required this.text,
    required this.muted,
    required this.divider,
    required this.ink,
    required this.onInk,
    required this.hero,
    required this.heroTop,
    required this.highlight,
    required this.highlightInk,
    required this.owes,
    required this.settled,
    required this.owesTint,
    required this.settledTint,
  });

  final bool dark;
  final Color bg, surface, fill, text, muted, divider;

  /// Primary action colour (near-black in light, near-white in dark).
  final Color ink, onInk;

  /// Summary card gradient + its accent.
  final Color hero, heroTop, highlight;

  /// Readable 'scheduled' accent on normal surfaces (amber).
  final Color highlightInk;
  final Color owes, settled, owesTint, settledTint;

  static const light = Palette._(
    dark: false,
    bg: Color(0xFFF4F5F7),
    surface: Color(0xFFFFFFFF),
    fill: Color(0xFFEBEDF0),
    text: Color(0xFF0B0C0E),
    muted: Color(0xFF656B76),
    divider: Color(0xFFE6E8EC),
    ink: Color(0xFF0B0C0E),
    onInk: Color(0xFFFFFFFF),
    hero: Color(0xFF0B0C0E),
    heroTop: Color(0xFF262A33),
    highlight: Color(0xFFD4F75A),
    highlightInk: Color(0xFFB54708),
    owes: Color(0xFFD92D20),
    settled: Color(0xFF067647),
    owesTint: Color(0xFFFEEEEC),
    settledTint: Color(0xFFE7F8EE),
  );

  static const darkMode = Palette._(
    dark: true,
    bg: Color(0xFF000000),
    surface: Color(0xFF151518),
    fill: Color(0xFF232327),
    text: Color(0xFFF5F5F7),
    muted: Color(0xFFA1A6AF),
    divider: Color(0xFF2A2A2F),
    ink: Color(0xFFF5F5F7),
    onInk: Color(0xFF0B0C0E),
    hero: Color(0xFF16171B),
    heroTop: Color(0xFF2A2D36),
    highlight: Color(0xFFD4F75A),
    highlightInk: Color(0xFFFDB022),
    owes: Color(0xFFFF7B6E),
    settled: Color(0xFF43D98E),
    owesTint: Color(0xFF3A1A17),
    settledTint: Color(0xFF11301F),
  );

  static Palette of(BuildContext context) =>
      CupertinoTheme.brightnessOf(context) == Brightness.dark ? darkMode : light;

  /// Soft, stable avatar colours per customer.
  static const _avatarHues = [24.0, 200.0, 152.0, 280.0, 340.0, 44.0, 176.0, 228.0];
  (Color bg, Color fg) avatar(int seed) {
    final hue = _avatarHues[seed % _avatarHues.length];
    return dark
        ? (HSLColor.fromAHSL(1, hue, 0.35, 0.22).toColor(), HSLColor.fromAHSL(1, hue, 0.70, 0.78).toColor())
        : (HSLColor.fromAHSL(1, hue, 0.70, 0.93).toColor(), HSLColor.fromAHSL(1, hue, 0.55, 0.32).toColor());
  }
}

/// Text styles. Numbers use tabular figures so columns line up.
abstract final class TextStyles {
  static const _tnum = [FontFeature.tabularFigures()];

  static TextStyle hero(Color c) => TextStyle(
      fontFamily: Fonts.display, fontSize: 48, fontWeight: FontWeight.w700,
      letterSpacing: -1.8, height: 1.0, color: c, fontFeatures: _tnum);
  static TextStyle display(Palette p) => TextStyle(
      fontFamily: Fonts.display, fontSize: 40, fontWeight: FontWeight.w700,
      letterSpacing: -1.4, height: 1.05, color: p.text, fontFeatures: _tnum);
  static TextStyle title(Palette p) => TextStyle(
      fontFamily: Fonts.display, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: p.text);
  static TextStyle section(Palette p) => TextStyle(
      fontFamily: Fonts.body, fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.2, color: p.muted);
  static TextStyle headline(Palette p) =>
      TextStyle(fontFamily: Fonts.body, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: -0.2, color: p.text);
  static TextStyle body(Palette p) =>
      TextStyle(fontFamily: Fonts.body, fontSize: 16, height: 1.4, letterSpacing: -0.1, color: p.text);
  static TextStyle caption(Palette p) =>
      TextStyle(fontFamily: Fonts.body, fontSize: 13, color: p.muted);
  static TextStyle amount(Color color, {double size = 17}) => TextStyle(
      fontFamily: Fonts.display, fontSize: size, fontWeight: FontWeight.w600,
      letterSpacing: -0.3, color: color, fontFeatures: _tnum);
}
