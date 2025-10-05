// lib/features/document/attachment_downloader.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';

import '../../../widgets/snacks.dart';
import '../data/attachment_repository.dart';

final attachmentDownloaderProvider = Provider.autoDispose<AttachmentDownloader>(
  (ref) {
    return AttachmentDownloader(ref);
  },
);

class AttachmentDownloader {
  final Ref _ref;
  AttachmentDownloader(this._ref);

  bool _busy = false;

  /// Handles: loading snack → download → success snack with OPEN → open_filex
  Future<void> downloadAndOpen({
    required BuildContext context,
    required String filePath,
    required String fileName,
  }) async {
    if (_busy) return; // debounce
    _busy = true;

    try {
      showLoadingSnack(context, 'Đang tải tệp…');
      final repo = _ref.read(attachmentRepositoryProvider);
      final localPath = await repo.downloadAttachment(filePath);

      if (context.mounted) {
        showSuccessSnack(
          ctx: context,
          msg: 'Đã tải xuống: $fileName',
          actionLabel: 'MỞ',
          onAction: () => OpenFilex.open(localPath),
        );
      }
    } catch (e) {
      if (context.mounted) {
        showErrorSnack(context, 'Tải xuống thất bại: $e');
      }
    } finally {
      _busy = false;
    }
  }
}
