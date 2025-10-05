import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart'; // optional
import '../../../meetings/data/meeting_models.dart';
import 'package:cabinet_app/core/constants/string.dart';

class MeetingCard extends StatefulWidget {
  final Meeting meeting;

  // If you ever want them back, flip these to true.
  final bool showTime = false;
  final bool showRelative = false;
  final bool showChevron = false;

  const MeetingCard({super.key, required this.meeting});

  @override
  State<MeetingCard> createState() => _MeetingCardState();
}

class _MeetingCardState extends State<MeetingCard> {
  bool _pressed = false;

  Color _toneColor(StatusTone tone, BuildContext context) {
    switch (tone) {
      case StatusTone.success:
        return Colors.green;
      case StatusTone.warning:
        return Colors.orange;
      case StatusTone.danger:
        return Colors.redAccent;
      case StatusTone.neutral:
        return Theme.of(context).colorScheme.outline;
    }
  }

  Future<void> _openLink(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.meeting;
    final tone = _toneColor(m.statusTone, context);
    final radius = BorderRadius.circular(16);

    final hasLink = (m.urlMeet != null && m.urlMeet!.isNotEmpty);
    final isOnline =
        hasLink ||
        (m.hinhThucVi.toLowerCase().contains(AppStrings.onlineKeyword) ||
            m.hinhThucVi.toLowerCase().contains(AppStrings.online));

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(_pressed ? 40 : 60),
              blurRadius: _pressed ? 8 : 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: () => context.push('/meetings/${m.id}'),
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: Stack(
              children: [
                // Left tone stripe
                Positioned.fill(
                  left: 0,
                  right: null,
                  child: Container(
                    width: 5,
                    decoration: const BoxDecoration(
                      color:
                          Colors.transparent, // placeholder; overridden below
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(16),
                      ),
                    ),
                  ),
                ),
                // tone color overlay (kept separate so radius is clean)
                Positioned.fill(
                  left: 0,
                  right: null,
                  child: Container(
                    width: 5,
                    decoration: BoxDecoration(
                      color: tone,
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(16),
                      ),
                    ),
                  ),
                ),

                // Content
                Padding(
                  // slightly more left padding since time column is removed
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // (Time/relative column removed)

                      // Main content
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title + status chip
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Hero(
                                    tag: 'meeting-title-${m.id}',
                                    child: Text(
                                      m.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w700,
                                        height: 1.15,
                                      ),
                                    ),
                                  ),
                                ),
                                if (m.trangThaiVi.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 8),
                                    child: _StatusChip(
                                      text: m.trangThaiVi,
                                      color: tone,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Where / format
                            if (m.hinhThucVi.isNotEmpty || isOnline) ...[
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isOnline
                                        ? Icons.wifi_tethering
                                        : Icons.meeting_room,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      isOnline
                                          ? AppStrings.online
                                          : m.hinhThucVi,
                                      style: const TextStyle(fontSize: 12.5),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                            ],

                            // Agenda preview
                            if (m.chuanBiNoiDung.isNotEmpty)
                              Text(
                                m.chuanBiNoiDung,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.color,
                                  height: 1.3,
                                ),
                              ),

                            // Actions
                            if (hasLink) ...[
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () => _openLink(m.urlMeet!),
                                    icon: const Icon(Icons.call),
                                    label: Text(AppStrings.joinMeeting),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      minimumSize: const Size(0, 36),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton.icon(
                                    onPressed: () =>
                                        context.push('/meetings/${m.id}'),
                                    icon: const Icon(Icons.info_outline),
                                    label: Text(AppStrings.meetingDetailTitle),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Chevron removed
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String text;
  final Color color;
  const _StatusChip({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: color.withAlpha(30),
        border: Border.all(color: color.withAlpha(25)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w700,
          letterSpacing: .1,
        ),
      ),
    );
  }
}
