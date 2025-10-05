import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../theme/app_theme.dart';

Widget appOutlinedTextField({
  required TextEditingController controller,
  String? hintText,
  bool obscureText = false,
  TextInputType? keyboardType,
  String? Function(String?)? validator,
  String? helperText,
  String? labelText,
}) {
  return AppTextField(
    controller: controller,
    hintText: hintText,
    obscureText: obscureText,
    keyboardType: keyboardType,
    validator: validator,
    style: AppFieldStyle.outline,
    helperText: helperText,
    labelText: labelText,
  );
}

enum AppFieldStyle { outline, filled }

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    this.hintText,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.style = AppFieldStyle.outline,
    this.helperText,
    this.labelText,
  });

  final TextEditingController controller;
  final String? hintText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final AppFieldStyle style;
  final String? helperText;
  final String? labelText;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscure;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    final isFilled = widget.style == AppFieldStyle.filled;

    return CupertinoTextField(
      controller: widget.controller,
      obscureText: _obscure,
      keyboardType: widget.keyboardType,
      placeholder: widget.hintText,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      decoration: BoxDecoration(
        color: isFilled ? AppColors.fieldFill : Colors.transparent,
        border: Border.all(
          color: isFilled ? Colors.transparent : Colors.grey.shade400,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      suffix: widget.obscureText
          ? GestureDetector(
              onTap: () {
                setState(() {
                  _obscure = !_obscure;
                });
              },
              child: Container(
                margin: const EdgeInsets.only(right: 10),
                child: Icon(
                  _obscure ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                ),
              ),
            )
          : null,
    );
  }
}
