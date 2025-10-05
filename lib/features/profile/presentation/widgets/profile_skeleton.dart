import 'package:flutter/material.dart';

class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  Widget _box({double h = 16, double r = 10}) => Container(
    height: h,
    decoration: BoxDecoration(
      color: const Color(0x1F000000), // ~8% black
      borderRadius: BorderRadius.circular(r),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: cs.surfaceVariant, // solid tone, no withOpacity
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 32,
                backgroundColor: Color(0x1F000000),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _box(h: 18),
                    const SizedBox(height: 8),
                    _box(),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _box(h: 20, r: 20)),
                        const SizedBox(width: 8),
                        Expanded(child: _box(h: 20, r: 20)),
                        const SizedBox(width: 8),
                        Expanded(child: _box(h: 20, r: 20)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _box(h: 18),
        const SizedBox(height: 8),
        _box(h: 120, r: 16),
        const SizedBox(height: 20),
        _box(h: 18),
        const SizedBox(height: 8),
        _box(h: 96, r: 16),
        const SizedBox(height: 24),
        _box(h: 48, r: 12),
        const SizedBox(height: 12),
        _box(h: 48, r: 12),
      ],
    );
  }
}
