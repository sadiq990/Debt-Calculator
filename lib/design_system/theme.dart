import 'package:cupertino_ui/cupertino_ui.dart';

import 'tokens.dart';

CupertinoThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? Palette.dark : Palette.light;
  return CupertinoThemeData(
    brightness: brightness,
    primaryColor: p.primary,
    scaffoldBackgroundColor: p.bg,
    barBackgroundColor: p.bg.withValues(alpha: 0.85),
    textTheme: CupertinoTextThemeData(
      primaryColor: p.primary,
      textStyle: TextStyles.body(p),
      navTitleTextStyle: TextStyles.headline(p),
      navLargeTitleTextStyle: TextStyle(
          fontFamily: Fonts.display, fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: -0.8, color: p.text),
      actionTextStyle: TextStyles.body(p).copyWith(color: p.primary),
    ),
  );
}
