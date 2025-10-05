import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../widgets/secondary_scaffold.dart';
import '../../../core/constants/string.dart';
import '../../../widgets/section.dart';
import '../providers/meeting_detail_provider.dart';
import 'widgets/attachments_section.dart';
import 'widgets/deputy_item.dart';

class MeetingDetailPage extends StatelessWidget {
  final String? meetingId;
  const MeetingDetailPage({super.key, required this.meetingId});

  @override
  Widget build(BuildContext context) {
    return SecondaryScaffold(
      title: AppStrings.meetingDetailTitle,
      onBack: () => Navigator.of(context).pop(),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _MeetingDetailContent(meetingId: meetingId),
      ),
    );
  }
}

class _MeetingDetailContent extends ConsumerWidget {
  final String? meetingId;
  const _MeetingDetailContent({required this.meetingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final family = meetingDetailProvider(meetingId ?? '');
    final asyncData = ref.watch(family);

    Future<void> onRefresh() async {
      await ref.read(family.notifier).reload();
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      color: Theme.of(context).colorScheme.primary,
      child: asyncData.when(
        // keep a scrollable for pull-to-refresh
        loading: () => const _SkeletonList(),
        error: (_, _) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: const [Center(child: Text(AppStrings.meetingDetailError))],
        ),
        data: (bundle) {
          if (bundle.detail == null) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: const [Center(child: Text(AppStrings.meetingNotFound))],
            );
          }

          final meeting = bundle.detail!;
          final deputies = bundle.deputies;
          final attachments = bundle.attachments;
          final hostName = bundle.hostDetail?.hoVaTen ?? AppStrings.dash;

          final hasLink = (meeting.urlMeet?.isNotEmpty ?? false);
          final isOnline =
              hasLink ||
              meeting.hinhThucVi.toLowerCase().contains(
                AppStrings.onlineKeyword,
              );
          final roomLabel = isOnline
              ? AppStrings.online
              : (meeting.dmPhongHopId?.toString() ?? AppStrings.dash);

          String safeText(String? v) =>
              (v == null || v.trim().isEmpty) ? AppStrings.dash : v.trim();

          String formatDate(dynamic date) {
            if (date == null) return AppStrings.dash;
            DateTime? dt;
            if (date is DateTime) {
              dt = date;
            } else if (date is String) {
              dt = DateTime.tryParse(date);
            }
            if (dt == null) return safeText(date.toString());
            return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} '
                '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
          }

          Future<void> openLink(String url) async {
            final uri = Uri.tryParse(url);
            if (uri != null && await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            } else if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(AppStrings.cannotOpenLink)),
              );
            }
          }

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              // ===== Header card =====
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withAlpha(80),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.all(8),
                            child: Icon(
                              Icons.video_chat,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              safeText(meeting.name),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.access_time, size: 18),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${AppStrings.meetingStart}${formatDate(meeting.thoiGianBatDau)}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.timelapse, size: 18),
                          const SizedBox(width: 6),
                          Text(safeText(meeting.gioVaThoiLuongLabel)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            isOnline
                                ? Icons.wifi_tethering
                                : Icons.meeting_room,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${AppStrings.meetingLocation}$roomLabel',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.person_outline, size: 18),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${AppStrings.meetingHost}$hostName',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (hasLink) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.call),
                            label: const Text(AppStrings.joinMeeting),
                            onPressed: () => openLink(meeting.urlMeet!),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        SelectableText(
                          meeting.urlMeet!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ===== Attendees =====
              Section(
                title: AppStrings.attendeesTitle,
                trailing: deputies.isEmpty
                    ? null
                    : TextButton.icon(
                        icon: const Icon(Icons.people_alt_outlined),
                        label: Text(
                          '${AppStrings.viewDetail} (${deputies.length})',
                        ),
                        onPressed: () => _showAllDeputies(context, deputies),
                      ),
                child: deputies.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(AppStrings.noDeputies),
                      )
                    : _AttendeesStrip(deputies: deputies),
              ),

              const SizedBox(height: 12),

              const Section(
                title: AppStrings.agendaTitle,
                child: SizedBox.shrink(),
              ),

              const SizedBox(height: 12),

              // ===== Attachments =====
              AttachmentsSection(
                attachments: attachments,
                meetingId: meetingId,
              ),

              const SizedBox(height: 12),

              if ((meeting.code?.isNotEmpty ?? false) ||
                  meeting.trangThaiVi.isNotEmpty ||
                  meeting.videoQuality.isNotEmpty)
                const Section(
                  title: AppStrings.otherDetailsTitle,
                  collapsible: true,
                  initiallyCollapsed: true,
                  child: SizedBox.shrink(),
                ),
            ],
          );
        },
      ),
    );
  }

  void _showAllDeputies(BuildContext context, List deputies) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, controller) => Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Row(
                  children: [
                    Icon(Icons.people, color: Colors.blue),
                    SizedBox(width: 8),
                    Text(
                      AppStrings.deputiesList,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.separated(
                    controller: controller,
                    itemCount: deputies.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (_, i) => DeputyItem(deputy: deputies[i]),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AttendeesStrip extends StatelessWidget {
  final List deputies;
  const _AttendeesStrip({required this.deputies});

  @override
  Widget build(BuildContext context) {
    final display = deputies.take(6).toList();
    final remain = deputies.length - display.length;

    String initials(String name) {
      final parts = name.trim().split(RegExp(r'\s+'));
      if (parts.isEmpty) return AppStrings.questionMark;
      final first = parts.first.characters.firstOrNull ?? '';
      final last = parts.length > 1
          ? parts.last.characters.firstOrNull ?? ''
          : '';
      return (first + last).toUpperCase();
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final d in display) ...[
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 20,
                    child: Text(
                      initials(d.hoVaTen ?? ''),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: 70,
                    child: Text(
                      d.hoVaTen ?? '',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (remain > 0)
            CircleAvatar(
              radius: 20,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.primary.withAlpha(30),
              child: Text(
                '${AppStrings.plus}$remain',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SkeletonList extends StatelessWidget {
  const _SkeletonList();

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.primary.withAlpha(30);
    Widget bar(double w) => Container(
      height: 14,
      width: w,
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(8),
      ),
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [bar(220), bar(160), bar(180), bar(140)],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                bar(32),
                const SizedBox(width: 8),
                bar(32),
                const SizedBox(width: 8),
                bar(32),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: [bar(240), bar(280), bar(200)]),
          ),
        ),
      ],
    );
  }
}
