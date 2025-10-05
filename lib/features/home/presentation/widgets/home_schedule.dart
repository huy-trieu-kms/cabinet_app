import 'package:cabinet_app/features/home/presentation/widgets/meeting_card.dart'
    show MeetingCard;
import 'package:flutter/material.dart';
import '../../../meetings/data/meeting_models.dart';

class HomeSchedule extends StatelessWidget {
  final List<Meeting> meetings;
  final DateTime selectedDay;

  final bool embedded;

  const HomeSchedule({
    super.key,
    required this.meetings,
    required this.selectedDay,
    this.embedded = false,
  });

  @override
  Widget build(BuildContext context) {
    // Filter meetings for the selected day
    final dayMeetings =
        meetings
            .where(
              (m) =>
                  m.thoiGianBatDau.year == selectedDay.year &&
                  m.thoiGianBatDau.month == selectedDay.month &&
                  m.thoiGianBatDau.day == selectedDay.day,
            )
            .toList()
          ..sort((a, b) => a.thoiGianBatDau.compareTo(b.thoiGianBatDau));

    if (dayMeetings.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: Text("Không có cuộc họp")),
      );
    }

    // In embedded mode, avoid ListView entirely to prevent nested scrollables.
    if (embedded) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Column(
          children: List.generate(dayMeetings.length, (index) {
            final meeting = dayMeetings[index];
            final startTime =
                "${meeting.thoiGianBatDau.hour.toString().padLeft(2, '0')}:${meeting.thoiGianBatDau.minute.toString().padLeft(2, '0')}";

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Timeline column
                  Column(
                    children: [
                      Text(
                        startTime,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 14,
                        height: 14,
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                      ),
                      if (index != dayMeetings.length - 1)
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          width: 2,
                          height: 56,
                          color: Colors.grey,
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  // Card
                  Expanded(child: MeetingCard(meeting: meeting)),
                ],
              ),
            );
          }),
        ),
      );
    }

    // Standalone mode (keeps original ListView behaviour)
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      itemCount: dayMeetings.length,
      itemBuilder: (context, index) {
        final meeting = dayMeetings[index];
        final startTime =
            "${meeting.thoiGianBatDau.hour.toString().padLeft(2, '0')}:${meeting.thoiGianBatDau.minute.toString().padLeft(2, '0')}";

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Text(
                    startTime,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: const BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (index != dayMeetings.length - 1)
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      width: 2,
                      height: 56,
                      color: Colors.grey,
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(child: MeetingCard(meeting: meeting)),
            ],
          ),
        );
      },
    );
  }
}
