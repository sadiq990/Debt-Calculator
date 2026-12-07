import 'package:cupertino_ui/cupertino_ui.dart';

import 'tokens.dart';

CupertinoThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? Palette.darkMode : Palette.light;
  return CupertinoThemeData(
    brightness: brightness,
    primaryColor: p.ink,
    scaffoldBackgroundColor: p.bg,
    barBackgroundColor: p.bg.withValues(alpha: 0.8),
    textTheme: CupertinoTextThemeData(
      primaryColor: p.ink,
      textStyle: TextStyles.body(p),
      navTitleTextStyle: TextStyles.headline(p).copyWith(fontSize: 17),
      navLargeTitleTextStyle: TextStyle(
          fontFamily: Fonts.display, fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: -1.2, color: p.text),
      actionTextStyle: TextStyles.body(p).copyWith(color: p.ink, fontWeight: FontWeight.w500),
    ),
  );
}
