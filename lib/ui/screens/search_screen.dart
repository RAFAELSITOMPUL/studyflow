import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/note_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final schedules = ref.watch(scheduleProvider);
    final tasks = ref.watch(taskProvider);
    final notes = ref.watch(noteProvider);

    final filteredSchedules = schedules.where((s) => s.subject.toLowerCase().contains(_query.toLowerCase())).toList();
    final filteredTasks = tasks.where((t) => t.title.toLowerCase().contains(_query.toLowerCase())).toList();
    final filteredNotes = notes.where((n) => n.title.toLowerCase().contains(_query.toLowerCase())).toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Cari jadwal, tugas, atau catatan...',
            border: InputBorder.none,
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
      ),
      body: _query.isEmpty
          ? const Center(child: Text('Ketik sesuatu untuk mencari'))
          : ListView(
              children: [
                if (filteredSchedules.isNotEmpty) ...[
                  _buildSectionHeader('Jadwal'),
                  ...filteredSchedules.map((s) => ListTile(title: Text(s.subject), subtitle: Text(s.day))),
                ],
                if (filteredTasks.isNotEmpty) ...[
                  _buildSectionHeader('Tugas'),
                  ...filteredTasks.map((t) => ListTile(title: Text(t.title), subtitle: Text(t.status))),
                ],
                if (filteredNotes.isNotEmpty) ...[
                  _buildSectionHeader('Catatan'),
                  ...filteredNotes.map((n) => ListTile(title: Text(n.title), subtitle: Text(n.category))),
                ],
                if (filteredSchedules.isEmpty && filteredTasks.isEmpty && filteredNotes.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Center(child: Text('Tidak ada hasil ditemukan')),
                  ),
              ],
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.grey[200],
      child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}
