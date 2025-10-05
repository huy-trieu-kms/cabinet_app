import 'package:flutter/material.dart';

class SecondaryScaffold extends StatelessWidget {
  final String title;
  final VoidCallback onBack;
  final Widget child;

  const SecondaryScaffold({
    super.key,
    required this.title,
    required this.onBack,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: onBack,
        ),
        centerTitle: true,
        title: Text(
          title,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(child: child),
    );
  }
}
