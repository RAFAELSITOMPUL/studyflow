import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/task_model.dart';
import '../data/sources/local_database.dart';
import 'package:sqflite/sqflite.dart';

class TaskNotifier extends StateNotifier<List<TaskModel>> {
  TaskNotifier() : super([]) {
    loadTasks();
  }

  Future<void> loadTasks() async {
    final db = await LocalDatabase.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('tasks');
    state = maps.map((map) => TaskModel.fromMap(map)).toList();
  }

  Future<void> addTask(TaskModel task) async {
    final db = await LocalDatabase.instance.database;
    await db.insert('tasks', task.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    await loadTasks();
  }

  Future<void> updateTask(TaskModel task) async {
    final db = await LocalDatabase.instance.database;
    await db.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
    await loadTasks();
  }

  Future<void> deleteTask(String id) async {
    final db = await LocalDatabase.instance.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
    await loadTasks();
  }
}

final taskProvider = StateNotifierProvider<TaskNotifier, List<TaskModel>>((ref) {
  return TaskNotifier();
});
