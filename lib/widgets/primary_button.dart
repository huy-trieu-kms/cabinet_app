import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../theme/app_theme.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.loadingWidget,
    this.loadingColor,
    this.loadingSize = 22.0,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final Widget? loadingWidget;
  final Color? loadingColor;
  final double loadingSize;

  @override
  Widget build(BuildContext context) {
    final spinner =
        loadingWidget ??
        SizedBox(
          height: loadingSize,
          width: loadingSize,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(
              loadingColor ?? Colors.white,
            ),
          ),
        );

    final buttonBg = loading
        ? AppColors.primary.withAlpha(80)
        : AppColors.primary;

    Widget buttonChild = AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) =>
          FadeTransition(opacity: animation, child: child),
      child: loading
          ? spinner
          : Text(
              label,
              key: const ValueKey('label'),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
    );

    return Container(
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Color(0x331D4ED8), // blue shadow, subtle
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: SizedBox(
        height: 52,
        width: double.infinity,
        child: CupertinoButton(
          color: buttonBg,
          borderRadius: BorderRadius.circular(12),
          disabledColor: buttonBg.withAlpha(80),
          onPressed: loading ? null : onPressed,
          child: buttonChild,
        ),
      ),
    );
  }
}
