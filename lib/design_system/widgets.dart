import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

/// Borderless surface with continuous corners and a soft shadow.
class Surface extends StatelessWidget {
  const Surface({super.key, required this.child, this.padding = const EdgeInsets.all(Space.l), this.radius = Radii.card});

  final Widget child;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: p.surface,
        shape: squircle(radius, side: p.dark ? BorderSide(color: p.divider, width: 0.5) : BorderSide.none),
        shadows: p.dark
            ? null
            : const [
                BoxShadow(color: Color(0x0A0B0C0E), blurRadius: 2, offset: Offset(0, 1)),
                BoxShadow(color: Color(0x0D0B0C0E), blurRadius: 24, offset: Offset(0, 8)),
              ],
      ),
      child: ClipRSuperellipse(
        borderRadius: BorderRadius.circular(radius),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Tap target with a subtle press scale (no layout shift) + selection haptic.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, required this.onPressed, this.semanticLabel, this.haptic = true});

  final Widget child;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final bool haptic;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapCancel: () => _set(false),
        onTapUp: enabled ? (_) => _set(false) : null,
        onTap: enabled
            ? () {
                if (widget.haptic) HapticFeedback.selectionClick();
                widget.onPressed!();
              }
            : null,
        child: AnimatedScale(
          scale: _down ? 0.97 : 1,
          duration: Motion.of(context, Motion.press),
          curve: Motion.curve,
          child: AnimatedOpacity(
            opacity: !enabled ? 0.38 : (_down ? 0.85 : 1),
            duration: Motion.of(context, Motion.press),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// ink = the one primary action on a screen; tinted = secondary.
/// Semantic red/green live in amounts and icons, not button fills.
enum ButtonTone { ink, tinted }

/// Capsule button, 54pt tall.
class PillButton extends StatelessWidget {
  const PillButton({super.key, required this.label, required this.onPressed, this.icon, this.tone = ButtonTone.ink, this.expand = true, this.iconColor});

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final ButtonTone tone;
  final bool expand;

  /// Optional semantic tint for the icon only (e.g. green for payment).
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final (bg, fg) = switch (tone) {
      ButtonTone.ink => (p.ink, p.onInk),
      ButtonTone.tinted => (p.fill, p.text),
    };
    return Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      child: ExcludeSemantics(
        child: Container(
          height: 54,
          width: expand ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: Space.xl),
          decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, color: iconColor ?? fg, size: 19), const SizedBox(width: Space.s)],
              Flexible(
                child: Text(label, overflow: TextOverflow.ellipsis, style: TextStyles.headline(p).copyWith(color: fg)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Frosted bar pinned to the bottom safe area (closest honest Flutter take on
/// iOS 26 floating controls; no fake refraction).
class GlassBar extends StatelessWidget {
  const GlassBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [p.bg.withValues(alpha: 0.55), p.bg.withValues(alpha: 0.9)],
            ),
          ),
          padding: EdgeInsets.fromLTRB(Space.l, Space.m, Space.l, MediaQuery.paddingOf(context).bottom + Space.m),
          child: child,
        ),
      ),
    );
  }
}

/// Status word with a dot: colour is never the only signal.
class StatusLabel extends StatelessWidget {
  const StatusLabel({super.key, required this.label, required this.color, this.strong = false});
  final String label;
  final Color color;

  /// Overdue: the word itself turns the status colour.
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label,
            style: TextStyles.caption(p).copyWith(
                fontSize: 12, fontWeight: strong ? FontWeight.w700 : FontWeight.w500, color: strong ? color : null)),
      ],
    );
  }
}

class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, required this.seed, this.size = 44});
  final String name;
  final int seed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = Palette.of(context).avatar(seed);
    final initials = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).take(2).map((w) => w.characters.first.toUpperCase()).join();
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: ShapeDecoration(color: bg, shape: squircle(size * 0.36)),
        child: Text(initials,
            style: TextStyle(fontFamily: Fonts.display, fontWeight: FontWeight.w700, fontSize: size * 0.36, color: fg, letterSpacing: -0.3)),
      ),
    );
  }
}

/// Centered message for empty / error / no-results states.
class StateMessage extends StatelessWidget {
  const StateMessage({super.key, required this.icon, required this.title, required this.body, this.action});

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.xxl, vertical: Space.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: ShapeDecoration(color: p.ink, shape: squircle(26)),
            child: Icon(icon, size: 34, color: p.highlight),
          ),
          const SizedBox(height: Space.xl),
          Text(title, textAlign: TextAlign.center, style: TextStyles.title(p).copyWith(fontSize: 24)),
          const SizedBox(height: Space.s),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(body, textAlign: TextAlign.center, style: TextStyles.body(p).copyWith(color: p.muted)),
          ),
          if (action != null) ...[const SizedBox(height: Space.xl), action!],
        ],
      ),
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) =>
      Center(child: Semantics(label: label, child: const CupertinoActivityIndicator(radius: 14)));
}

/// Destructive confirm. Returns true if confirmed.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String body,
  required String confirm,
  required String cancel,
}) async {
  final ok = await showCupertinoDialog<bool>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        CupertinoDialogAction(isDefaultAction: true, onPressed: () => Navigator.pop(ctx, false), child: Text(cancel)),
        CupertinoDialogAction(isDestructiveAction: true, onPressed: () => Navigator.pop(ctx, true), child: Text(confirm)),
      ],
    ),
  );
  if (ok == true) HapticFeedback.mediumImpact();
  return ok == true;
}

Future<void> showMessage(BuildContext context, String message, {required String ok}) =>
    showCupertinoDialog<void>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        content: Text(message),
        actions: [CupertinoDialogAction(onPressed: () => Navigator.pop(ctx), child: Text(ok))],
      ),
    );

/// Label above, error below; label is always visible (not placeholder-only).
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child, this.error});

  final String label;
  final Widget child;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: Space.xs, bottom: Space.s),
          child: Text(label, style: TextStyles.section(p)),
        ),
        child,
        AnimatedSize(
          duration: Motion.of(context, Motion.press),
          child: error == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: Space.s, left: Space.xs),
                  child: Row(
                    children: [
                      Icon(CupertinoIcons.exclamationmark_circle_fill, size: 14, color: p.owes),
                      const SizedBox(width: Space.xs),
                      Expanded(child: Text(error!, style: TextStyles.caption(p).copyWith(color: p.owes))),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.placeholder,
    this.keyboardType,
    this.autofocus = false,
    this.maxLines = 1,
    this.textCapitalization = TextCapitalization.none,
    this.hasError = false,
    this.onSubmitted,
    this.onChanged,
    this.prefix,
  });

  final TextEditingController controller;
  final String placeholder;
  final TextInputType? keyboardType;
  final bool autofocus;
  final int maxLines;
  final TextCapitalization textCapitalization;
  final bool hasError;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final IconData? prefix;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return CupertinoTextField(
      controller: controller,
      placeholder: placeholder,
      keyboardType: keyboardType,
      autofocus: autofocus,
      maxLines: maxLines,
      minLines: 1,
      textCapitalization: textCapitalization,
      onSubmitted: onSubmitted,
      onChanged: onChanged,
      cursorColor: p.ink,
      prefix: prefix == null
          ? null
          : Padding(padding: const EdgeInsets.only(left: Space.m), child: Icon(prefix, size: 18, color: p.muted)),
      style: TextStyles.body(p),
      placeholderStyle: TextStyles.body(p).copyWith(color: p.muted.withValues(alpha: 0.75)),
      padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: 15),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(Radii.field),
        border: hasError ? Border.all(color: p.owes, width: 1.5) : Border.all(color: p.divider),
      ),
    );
  }
}

/// Grouped rows inside one surface with inset hairlines (iOS list style).
class GroupedList extends StatelessWidget {
  const GroupedList({super.key, required this.children, this.inset = 0});
  final List<Widget> children;
  final double inset;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Surface(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Padding(padding: EdgeInsets.only(left: inset), child: Container(height: 0.5, color: p.divider)),
            children[i],
          ],
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.xs, Space.xl, Space.xs, Space.s),
      child: Row(
        children: [
          Expanded(child: Semantics(header: true, child: Text(text, style: TextStyles.title(p).copyWith(fontSize: 20)))),
          ?trailing,
        ],
      ),
    );
  }
}

/// Back control that always works: pops if there is history, otherwise goes
/// home (e.g. after opening a deep link / DEMO_ROUTE directly).
class BackToHome extends StatelessWidget {
  const BackToHome({super.key, required this.label, required this.onHome});
  final String label;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Pressable(
      semanticLabel: label,
      onPressed: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : onHome(),
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: Container(
            width: 36,
            height: 36,
            decoration: ShapeDecoration(color: p.fill, shape: const CircleBorder()),
            child: Icon(CupertinoIcons.chevron_back, size: 18, color: p.text),
          ),
        ),
      ),
    );
  }
}
