import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Color _labelColor(BuildContext ctx) =>
    CupertinoDynamicColor.resolve(CupertinoColors.label, ctx);

SnackBar _baseSnack({
  required BuildContext ctx,
  required Widget child,
  Duration? duration,
}) {
  return SnackBar(
    backgroundColor: Colors.transparent,
    elevation: 0,
    dismissDirection: DismissDirection.horizontal,
    behavior: SnackBarBehavior.floating,
    margin: const EdgeInsets.all(12),
    padding: EdgeInsets.zero,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    duration: duration ?? const Duration(seconds: 4),
    content: SafeArea(
      // ensure not hidden behind the home indicator
      minimum: const EdgeInsets.only(bottom: 12),
      child: CupertinoPopupSurface(
        isSurfacePainted: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          // Force readable text color inside Cupertino surface
          child: DefaultTextStyle.merge(
            style: TextStyle(color: _labelColor(ctx), fontSize: 16),
            child: child,
          ),
        ),
      ),
    ),
  );
}

void showLoadingSnack(BuildContext ctx, String msg) {
  final bar = _baseSnack(
    ctx: ctx,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CupertinoActivityIndicator(radius: 10),
        const SizedBox(width: 12),
        const Flexible(child: Text('')), // style comes from DefaultTextStyle
        // ↑ we’ll pass the text next line to keep code short:
      ]..[2] = Flexible(child: Text(msg)),
    ),
    duration: const Duration(days: 1), // persistent
  );
  final m = ScaffoldMessenger.of(ctx)..hideCurrentSnackBar();
  m.showSnackBar(bar);
}

void showSuccessSnack({
  required BuildContext ctx,
  required String msg,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final bar = _baseSnack(
    ctx: ctx,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          CupertinoIcons.check_mark_circled,
          color: CupertinoColors.activeGreen,
          size: 20,
        ),
        const SizedBox(width: 12),
        Flexible(child: Text(msg)),
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(width: 8),
          CupertinoButton(
            padding: EdgeInsets.zero,
            minSize: 0,
            onPressed: () {
              ScaffoldMessenger.of(ctx).hideCurrentSnackBar();
              onAction();
            },
            child: const Text(
              'MỞ',
              style: TextStyle(color: CupertinoColors.activeBlue),
            ),
          ),
        ],
      ],
    ),
  );
  final m = ScaffoldMessenger.of(ctx)..hideCurrentSnackBar();
  m.showSnackBar(bar);
}

void showErrorSnack(BuildContext ctx, String msg) {
  final bar = _baseSnack(
    ctx: ctx,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          CupertinoIcons.clear_circled,
          color: CupertinoColors.systemRed,
          size: 20,
        ),
        const SizedBox(width: 12),
        Flexible(child: Text(msg)),
      ],
    ),
  );
  final m = ScaffoldMessenger.of(ctx)..hideCurrentSnackBar();
  m.showSnackBar(bar);
}
