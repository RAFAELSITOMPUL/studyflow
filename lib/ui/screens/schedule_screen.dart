import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/app_colors.dart';
import '../../data/models/schedule_model.dart';
import '../../providers/schedule_provider.dart';
import 'calendar_view_screen.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  String _searchQuery = '';
  String _selectedDay = 'Semua';
  final List<String> _days = ['Semua', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

  @override
  Widget build(BuildContext context) {
    final schedules = ref.watch(scheduleProvider);
    
    final filteredSchedules = schedules.where((s) {
      final matchesSearch = s.subject.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          s.lecturer.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesDay = _selectedDay == 'Semua' || s.day == _selectedDay;
      return matchesSearch && matchesDay;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Kuliah', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CalendarViewScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Cari mata kuliah atau dosen...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: _days.map((day) {
                final isSelected = _selectedDay == day;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(day),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _selectedDay = day);
                    },
                    selectedColor: AppColors.primary.withOpacity(0.2),
                    checkmarkColor: AppColors.primary,
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: filteredSchedules.isEmpty
                ? const Center(child: Text('Tidak ada jadwal ditemukan'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredSchedules.length,
                    itemBuilder: (context, index) {
                      final schedule = filteredSchedules[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: Container(
                            width: 12,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Color(schedule.color),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          title: Text(schedule.subject, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${schedule.day} • ${schedule.startTime} - ${schedule.endTime}\n${schedule.lecturer} • ${schedule.room}'),
                          isThreeLine: true,
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                              const PopupMenuItem(value: 'edit', child: Text('Edit')),
                              const PopupMenuItem(value: 'delete', child: Text('Hapus')),
                            ],
                            onSelected: (value) {
                              if (value == 'delete') {
                                ref.read(scheduleProvider.notifier).deleteSchedule(schedule.id);
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddScheduleDialog(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showAddScheduleDialog(BuildContext context) {
    final subjectController = TextEditingController();
    final lecturerController = TextEditingController();
    final roomController = TextEditingController();
    String day = 'Senin';
    TimeOfDay startTime = const TimeOfDay(hour: 8, minute: 0);
    TimeOfDay endTime = const TimeOfDay(hour: 10, minute: 0);
    int selectedColor = AppColors.primary.value;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tambah Jadwal Baru', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextField(
                controller: subjectController,
                decoration: const InputDecoration(labelText: 'Mata Kuliah', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: lecturerController,
                decoration: const InputDecoration(labelText: 'Nama Dosen', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: day,
                      items: _days.where((d) => d != 'Semua').map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                      onChanged: (v) => day = v!,
                      decoration: const InputDecoration(labelText: 'Hari', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: roomController,
                      decoration: const InputDecoration(labelText: 'Ruangan', border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      title: const Text('Mulai'),
                      subtitle: Text(startTime.format(context)),
                      onTap: () async {
                        final picked = await showTimePicker(context: context, initialTime: startTime);
                        if (picked != null) setState(() => startTime = picked);
                      },
                    ),
                  ),
                  Expanded(
                    child: ListTile(
                      title: const Text('Selesai'),
                      subtitle: Text(endTime.format(context)),
                      onTap: () async {
                        final picked = await showTimePicker(context: context, initialTime: endTime);
                        if (picked != null) setState(() => endTime = picked);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  final newSchedule = ScheduleModel(
                    id: const Uuid().v4(),
                    subject: subjectController.text,
                    lecturer: lecturerController.text,
                    day: day,
                    startTime: startTime.format(context),
                    endTime: endTime.format(context),
                    room: roomController.text,
                    color: selectedColor,
                  );
                  ref.read(scheduleProvider.notifier).addSchedule(newSchedule);
                  Navigator.pop(context);
                },
                child: const Text('Simpan Jadwal'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
