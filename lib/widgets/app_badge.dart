import 'package:flutter/material.dart';

class AppBadge extends StatelessWidget {
  final String? _text;
  final bool _isDot;

  const AppBadge.count(int count, {super.key})
    : _text = (count > 99 ? '99+' : '$count'),
      _isDot = false;

  const AppBadge.dot({super.key}) : _text = null, _isDot = true;

  @override
  Widget build(BuildContext context) {
    if (_isDot) {
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Colors.white, width: 1.5),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white, width: 1.2),
      ),
      child: Text(
        _text!,
        style: const TextStyle(
          fontSize: 10,
          height: 1.1,
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
