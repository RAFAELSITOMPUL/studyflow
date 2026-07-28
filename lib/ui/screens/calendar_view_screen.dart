import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/app_colors.dart';
import '../../providers/schedule_provider.dart';
import '../../data/models/schedule_model.dart';

class CalendarViewScreen extends ConsumerStatefulWidget {
  const CalendarViewScreen({super.key});

  @override
  ConsumerState<CalendarViewScreen> createState() => _CalendarViewScreenState();
}

class _CalendarViewScreenState extends ConsumerState<CalendarViewScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  List<ScheduleModel> _getSchedulesForDay(DateTime day, List<ScheduleModel> allSchedules) {
    // Mapping day names from table_calendar to Indonesian day names in ScheduleModel
    final dayNames = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    final dayName = dayNames[day.weekday - 1];
    return allSchedules.where((s) => s.day == dayName).toList();
  }

  @override
  Widget build(BuildContext context) {
    final allSchedules = ref.watch(scheduleProvider);
    final selectedSchedules = _getSchedulesForDay(_selectedDay!, allSchedules);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender Akademik', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },
            eventLoader: (day) => _getSchedulesForDay(day, allSchedules),
            calendarStyle: const CalendarStyle(
              todayDecoration: BoxDecoration(color: AppColors.secondary, shape: BoxShape.circle),
              selectedDecoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              markerDecoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            ),
            headerStyle: const HeaderStyle(
              formatButtonVisible: true,
              titleCentered: true,
              formatButtonShowsNext: false,
            ),
          ),
          const Divider(),
          Expanded(
            child: selectedSchedules.isEmpty
                ? const Center(child: Text('Tidak ada jadwal untuk hari ini'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: selectedSchedules.length,
                    itemBuilder: (context, index) {
                      final schedule = selectedSchedules[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: Container(
                            width: 12,
                            decoration: BoxDecoration(
                              color: Color(schedule.color),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          title: Text(schedule.subject, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${schedule.startTime} - ${schedule.endTime} • ${schedule.room}'),
                          trailing: const Icon(Icons.chevron_right),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
