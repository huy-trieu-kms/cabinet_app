import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../meetings/data/meeting_models.dart';

class HomeCalendar extends StatefulWidget {
  final ValueChanged<DateTime> onDaySelected;
  final List<Meeting> meetings;
  final bool isLoading;

  const HomeCalendar({
    super.key,
    required this.onDaySelected,
    required this.meetings,
    this.isLoading = false,
  });

  @override
  State<HomeCalendar> createState() => _HomeCalendarState();
}

class _HomeCalendarState extends State<HomeCalendar>
    with SingleTickerProviderStateMixin {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat =
      CalendarFormat.month; // Start with month view

  @override
  void initState() {
    super.initState();
    // Locale formatting should be initialized at app startup, not here.
  }

  void _toggleCalendarFormat() {
    setState(() {
      _calendarFormat = _calendarFormat == CalendarFormat.month
          ? CalendarFormat.week
          : CalendarFormat.month;
    });
  }

  @override
  Widget build(BuildContext context) {
    final primary = Colors.blue;

    /// Group meetings by date
    Map<DateTime, List<Meeting>> events = {};
    for (var m in widget.meetings) {
      final day = DateTime(
        m.thoiGianBatDau.year,
        m.thoiGianBatDau.month,
        m.thoiGianBatDau.day,
      );
      events.putIfAbsent(day, () => []).add(m);
    }

    Color getDotColor(String status) {
      switch (status.toLowerCase()) {
        case 'waiting':
          return Colors.orange;
        case 'confirmed':
          return Colors.green;
        case 'planned':
          return Colors.purple;
        default:
          return primary;
      }
    }

    Widget buildGrabber() {
      return GestureDetector(
        onTap: _toggleCalendarFormat,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Container(
            width: 80,
            height: 6,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onVerticalDragEnd: (details) {
        if (details.primaryVelocity == null) return;

        if (details.primaryVelocity! < 0) {
          setState(() => _calendarFormat = CalendarFormat.month);
        } else if (details.primaryVelocity! > 0) {
          setState(() => _calendarFormat = CalendarFormat.week);
        }
      },
      child: Card(
        elevation: 4,
        margin: const EdgeInsets.all(12),
        child: Column(
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  TableCalendar(
                    locale: 'vi_VN',
                    startingDayOfWeek: StartingDayOfWeek.monday,
                    daysOfWeekHeight: 42,
                    rowHeight: 52,
                    firstDay: DateTime.utc(2020, 1, 1),
                    lastDay: DateTime.utc(2030, 12, 31),
                    focusedDay: _focusedDay,
                    calendarFormat: _calendarFormat,
                    availableCalendarFormats: const {
                      CalendarFormat.month: 'Tháng',
                      CalendarFormat.week: 'Tuần',
                    },
                    selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = focusedDay;
                      });
                      widget.onDaySelected(selectedDay);
                    },
                    onFormatChanged: (format) {
                      setState(() => _calendarFormat = format);
                    },

                    headerStyle: HeaderStyle(
                      titleCentered: true,
                      formatButtonVisible: false,
                      titleTextStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      leftChevronIcon: Icon(Icons.chevron_left, color: primary),
                      rightChevronIcon: Icon(
                        Icons.chevron_right,
                        color: primary,
                      ),
                    ),
                    calendarStyle: CalendarStyle(
                      weekendTextStyle: const TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w500,
                      ),

                      todayDecoration: BoxDecoration(
                        border: Border.all(color: primary, width: 2),
                        shape: BoxShape.circle,
                      ),
                      todayTextStyle: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.bold,
                      ),

                      selectedDecoration: BoxDecoration(
                        color: primary,
                        shape: BoxShape.circle,
                      ),
                      selectedTextStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),

                      outsideDaysVisible: false,
                    ),

                    daysOfWeekStyle: DaysOfWeekStyle(
                      weekdayStyle: TextStyle(
                        color: Colors.grey[800],
                        fontWeight: FontWeight.w600,
                      ),
                      weekendStyle: const TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    calendarBuilders: CalendarBuilders(
                      markerBuilder: (context, day, _) {
                        final dayEvents =
                            events[DateTime(day.year, day.month, day.day)] ??
                            [];
                        if (dayEvents.isEmpty) return const SizedBox();

                        final dots = dayEvents.take(4).toList();

                        return Positioned(
                          bottom: -2,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: dots.map((e) {
                              return Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                                width: 10,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: getDotColor(e.trangThai),
                                  shape: BoxShape.circle,
                                ),
                              );
                            }).toList(),
                          ),
                        );
                      },
                    ),
                  ),
                  if (widget.isLoading)
                    const Positioned.fill(
                      child: Center(
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            buildGrabber(),
          ],
        ),
      ),
    );
  }
}
