import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(Space.l), this.color});

  final Widget child;
  final EdgeInsets padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.surface,
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: p.divider),
      ),
      child: child,
    );
  }
}

/// Balance with colour AND a word, never colour alone.
class BalanceTag extends StatelessWidget {
  const BalanceTag({super.key, required this.label, required this.owes, this.settled = false});

  final String label;
  final bool owes;
  final bool settled;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final fg = owes ? p.owes : p.settled;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.s, vertical: 2),
      decoration: BoxDecoration(
        color: owes ? p.owesTint : p.settledTint,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(label, style: TextStyles.caption(p).copyWith(color: fg, fontWeight: FontWeight.w600)),
    );
  }
}

enum ButtonTone { primary, owes, settled, plain }

/// Large, 56pt tall action button with haptics.
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tone = ButtonTone.primary,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final ButtonTone tone;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final (bg, fg) = switch (tone) {
      ButtonTone.primary => (p.primary, p.onPrimary),
      ButtonTone.owes => (p.owes, CupertinoColors.white),
      ButtonTone.settled => (p.settled, CupertinoColors.white),
      ButtonTone.plain => (p.surface, p.text),
    };
    return Semantics(
      button: true,
      label: label,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: const Size(44, 56),
        onPressed: onPressed == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onPressed!();
              },
        child: AnimatedOpacity(
          duration: Motion.tap,
          opacity: onPressed == null ? 0.4 : 1,
          child: Container(
            height: 56,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: Space.l),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(Radii.card),
              border: tone == ButtonTone.plain ? Border.all(color: p.divider) : null,
            ),
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[Icon(icon, color: fg, size: 20), const SizedBox(width: Space.s)],
                  Flexible(
                    child: Text(label,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.headline(p).copyWith(color: fg)),
                  ),
                ],
              ),
            ),
          ),
        ),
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
      padding: const EdgeInsets.all(Space.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(color: p.surface, shape: BoxShape.circle, border: Border.all(color: p.divider)),
            child: Icon(icon, size: 32, color: p.primary),
          ),
          const SizedBox(height: Space.l),
          Text(title, textAlign: TextAlign.center, style: TextStyles.title(p)),
          const SizedBox(height: Space.s),
          Text(body, textAlign: TextAlign.center, style: TextStyles.body(p).copyWith(color: p.muted)),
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

/// Grouped form field with a label above and an error below.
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
        Text(label, style: TextStyles.caption(p).copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: Space.xs),
        child,
        AnimatedSize(
          duration: Motion.tap,
          child: error == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: Space.xs),
                  child: Text(error!, style: TextStyles.caption(p).copyWith(color: p.owes)),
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
  });

  final TextEditingController controller;
  final String placeholder;
  final TextInputType? keyboardType;
  final bool autofocus;
  final int maxLines;
  final TextCapitalization textCapitalization;
  final bool hasError;
  final ValueChanged<String>? onSubmitted;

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
      style: TextStyles.body(p),
      placeholderStyle: TextStyles.body(p).copyWith(color: p.muted.withValues(alpha: 0.7)),
      padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: 14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(Radii.field),
        border: Border.all(color: hasError ? p.owes : p.divider, width: hasError ? 1.5 : 1),
      ),
    );
  }
}
