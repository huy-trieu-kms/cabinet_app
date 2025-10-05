import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/string.dart';
import '../../../../widgets/section.dart';
import '../../../document/data/attachment_models.dart';
import '../../../document/provider/attachment_downloader.dart';
import 'attachment_tile.dart';

class AttachmentsSection extends ConsumerWidget {
  final List<Attachment> attachments;
  final String? meetingId;
  const AttachmentsSection({
    super.key,
    required this.attachments,
    this.meetingId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (attachments.isEmpty) {
      return const Section(
        title: AppStrings.attachmentsTitle,
        child: Text(AppStrings.noAttachments),
      );
    }

    final downloader = ref.watch(attachmentDownloaderProvider);
    return Section(
      title: AppStrings.attachmentsTitle,
      child: Column(
        children: [
          for (final a in attachments)
            AttachmentTile(
              fileName: a.fileName,
              fileSizeBytes: a.fileSize,
              onTap: () => downloader.downloadAndOpen(
                context: context,
                filePath: a.filePath,
                fileName: a.fileName,
              ),
            ),
        ],
      ),
    );
  }
}
