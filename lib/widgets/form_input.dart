import 'package:flutter/material.dart';

class FormInput extends StatelessWidget {
  final String title;
  final Widget input;
  final String? errorMessage;
  final String? tooltip;

  const FormInput({
    super.key,
    required this.title,
    required this.input,
    this.errorMessage,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              textAlign: TextAlign.left,
            ),
            if (tooltip != null) ...[
              const SizedBox(width: 4),
              Tooltip(
                message: tooltip!,
                showDuration: const Duration(seconds: 5),
                child: Icon(
                  Icons.info_outline,
                  size: 18,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        input,
        if (errorMessage != null) ...[
          const SizedBox(height: 6),
          Text(
            errorMessage!,
            style: const TextStyle(color: Colors.red, fontSize: 13),
            textAlign: TextAlign.left,
          ),
        ],
      ],
    );
  }
}
