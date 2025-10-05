import 'package:flutter/material.dart';
import '../../data/deputy_models.dart';

class DeputyItem extends StatelessWidget {
  final Deputy deputy;
  final VoidCallback? onTap;
  const DeputyItem({super.key, required this.deputy, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.person)),
        title: Text(
          deputy.hoVaTen,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email: ${deputy.email}'),
            Text('Đơn vị: ${deputy.donVi}'),
            Text('SĐT: ${deputy.phoneNumber}'),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
