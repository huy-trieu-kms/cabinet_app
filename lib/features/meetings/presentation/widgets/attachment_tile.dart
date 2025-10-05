// features/meeting/ui/attachment_tile.dart
import 'package:flutter/material.dart';
import '../../../../core/constants/string.dart';

class AttachmentTile extends StatelessWidget {
  final String fileName;
  final int fileSizeBytes;
  final VoidCallback? onTap;
  const AttachmentTile({
    super.key,
    required this.fileName,
    required this.fileSizeBytes,
    this.onTap,
  });

  IconData _iconForFile(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.pdf')) return Icons.picture_as_pdf;
    if (lower.endsWith('.doc') || lower.endsWith('.docx')) {
      return Icons.description;
    }
    if (lower.endsWith('.xls') || lower.endsWith('.xlsx')) return Icons.grid_on;
    if (lower.endsWith('.ppt') || lower.endsWith('.pptx')) {
      return Icons.slideshow;
    }
    if (lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg')) {
      return Icons.image;
    }
    return Icons.attach_file;
  }

  String _humanSize(int bytes) {
    if (bytes <= 0) return '0 ${AppStrings.sizeB}';
    const units = [
      AppStrings.sizeB,
      AppStrings.sizeKB,
      AppStrings.sizeMB,
      AppStrings.sizeGB,
    ];
    int i = 0;
    double size = bytes.toDouble();
    while (size >= 1024 && i < units.length - 1) {
      size /= 1024;
      i++;
    }
    return '${size.toStringAsFixed(size < 10 ? 1 : 0)} ${units[i]}';
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(_iconForFile(fileName)),
      title: Text(fileName, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(_humanSize(fileSizeBytes)),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }
}
