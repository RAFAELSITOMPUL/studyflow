import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/app_colors.dart';
import '../../data/models/task_model.dart';
import '../../providers/task_provider.dart';

class TaskScreen extends ConsumerStatefulWidget {
  const TaskScreen({super.key});

  @override
  ConsumerState<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends ConsumerState<TaskScreen> {
  String _filterStatus = 'All';

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(taskProvider);
    final filteredTasks = _filterStatus == 'All' 
        ? tasks 
        : tasks.where((t) => t.status == _filterStatus).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) => setState(() => _filterStatus = value),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'All', child: Text('Semua')),
              const PopupMenuItem(value: 'To Do', child: Text('Belum Selesai')),
              const PopupMenuItem(value: 'In Progress', child: Text('Sedang Dikerjakan')),
              const PopupMenuItem(value: 'Done', child: Text('Selesai')),
            ],
          ),
        ],
      ),
      body: filteredTasks.isEmpty
          ? const Center(child: Text('Tidak ada tugas'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredTasks.length,
              itemBuilder: (context, index) {
                final task = filteredTasks[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getPriorityColor(task.priority).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                task.priority,
                                style: TextStyle(color: _getPriorityColor(task.priority), fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                            Text(task.deadline, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Checkbox(
                              value: task.status == 'Done',
                              onChanged: (val) {
                                final updatedTask = TaskModel(
                                  id: task.id,
                                  title: task.title,
                                  description: task.description,
                                  deadline: task.deadline,
                                  priority: task.priority,
                                  status: val! ? 'Done' : 'To Do',
                                  progress: val ? 1.0 : 0.0,
                                  category: task.category,
                                );
                                ref.read(taskProvider.notifier).updateTask(updatedTask);
                              },
                            ),
                            Expanded(
                              child: Text(
                                task.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  decoration: task.status == 'Done' ? TextDecoration.lineThrough : null,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 20),
                              onPressed: () => ref.read(taskProvider.notifier).deleteTask(task.id),
                            ),
                          ],
                        ),
                        if (task.status != 'Done') ...[
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: task.progress,
                            backgroundColor: Colors.grey[200],
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'High': return AppColors.danger;
      case 'Medium': return AppColors.warning;
      case 'Low': return AppColors.success;
      default: return Colors.grey;
    }
  }

  void _showAddTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    String priority = 'Medium';
    String category = 'Kuliah';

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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Tambah Tugas Baru', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Judul Tugas', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: descController, decoration: const InputDecoration(labelText: 'Deskripsi', border: OutlineInputBorder()), maxLines: 3),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: priority,
                    items: ['Low', 'Medium', 'High'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                    onChanged: (v) => priority = v!,
                    decoration: const InputDecoration(labelText: 'Prioritas', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: category,
                    items: ['Kuliah', 'Organisasi', 'Lainnya'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => category = v!,
                    decoration: const InputDecoration(labelText: 'Kategori', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                final newTask = TaskModel(
                  id: const Uuid().v4(),
                  title: titleController.text,
                  description: descController.text,
                  deadline: 'Besok, 23:59',
                  priority: priority,
                  status: 'To Do',
                  category: category,
                );
                ref.read(taskProvider.notifier).addTask(newTask);
                Navigator.pop(context);
              },
              child: const Text('Simpan Tugas'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
