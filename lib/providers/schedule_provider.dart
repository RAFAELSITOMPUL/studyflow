import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/schedule_model.dart';
import '../data/sources/local_database.dart';
import 'package:sqflite/sqflite.dart';

class ScheduleNotifier extends StateNotifier<List<ScheduleModel>> {
  ScheduleNotifier() : super([]) {
    loadSchedules();
  }

  Future<void> loadSchedules() async {
    final db = await LocalDatabase.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('schedules');
    state = maps.map((map) => ScheduleModel.fromMap(map)).toList();
  }

  Future<void> addSchedule(ScheduleModel schedule) async {
    final db = await LocalDatabase.instance.database;
    await db.insert('schedules', schedule.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    await loadSchedules();
  }

  Future<void> updateSchedule(ScheduleModel schedule) async {
    final db = await LocalDatabase.instance.database;
    await db.update('schedules', schedule.toMap(), where: 'id = ?', whereArgs: [schedule.id]);
    await loadSchedules();
  }

  Future<void> deleteSchedule(String id) async {
    final db = await LocalDatabase.instance.database;
    await db.delete('schedules', where: 'id = ?', whereArgs: [id]);
    await loadSchedules();
  }
}

final scheduleProvider = StateNotifierProvider<ScheduleNotifier, List<ScheduleModel>>((ref) {
  return ScheduleNotifier();
});
