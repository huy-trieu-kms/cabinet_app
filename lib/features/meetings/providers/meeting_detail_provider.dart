import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/meeting_repository.dart';
import '../data/meeting_models.dart';
import '../data/deputy_models.dart';
import '../../document/data/attachment_repository.dart';
import '../../document/data/attachment_models.dart';

final meetingRepositoryProvider = Provider<MeetingRepository>((ref) {
  return MeetingRepository(ref);
});

class MeetingDetailWithDeputies {
  final MeetingDetailModel? detail;
  final List<Deputy> deputies;
  final List<Attachment> attachments;
  final DeputyDetail? hostDetail;

  const MeetingDetailWithDeputies({
    required this.detail,
    required this.deputies,
    required this.attachments,
    required this.hostDetail,
  });
}

final meetingDetailProvider = AsyncNotifierProvider.autoDispose
    .family<MeetingDetailNotifier, MeetingDetailWithDeputies, String>(
      (id) => MeetingDetailNotifier(id),
    );

class MeetingDetailNotifier extends AsyncNotifier<MeetingDetailWithDeputies> {
  final String id;
  MeetingDetailNotifier(this.id);

  @override
  Future<MeetingDetailWithDeputies> build() async {
    ref.keepAlive();
    return _fetch();
  }

  Future<MeetingDetailWithDeputies> _fetch() async {
    final repo = ref.read(meetingRepositoryProvider);
    final attachmentRepo = ref.read(attachmentRepositoryProvider);

    // Nullable again
    final MeetingDetailModel detail = await repo.fetchMeetingDetail(id);

    List<Deputy> deputies = const [];
    try {
      deputies = await repo.fetchDeputiesByMeeting(id);
    } catch (_) {}

    List<Attachment> attachments = const [];
    if (detail.fileId?.isNotEmpty == true) {
      try {
        final resp = await attachmentRepo.getAttachmentByMeeting(
          detail.fileId!,
        );
        attachments = resp.resultObj ?? const [];
      } catch (_) {}
    }

    DeputyDetail? hostDetail;
    if (detail.chuTriId?.isNotEmpty == true) {
      try {
        hostDetail = await repo.fetchDeputyDetail(detail.chuTriId!);
      } catch (_) {}
    }

    return MeetingDetailWithDeputies(
      detail: detail,
      deputies: deputies,
      attachments: attachments,
      hostDetail: hostDetail,
    );
  }

  /// For pull-to-refresh
  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }
}
