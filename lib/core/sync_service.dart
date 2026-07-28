import 'package:connectivity_plus/connectivity_plus.dart';
import '../data/sources/local_database.dart';
import 'package:http/http.dart' as http;

class SyncService {
  static final SyncService instance = SyncService._init();
  SyncService._init();

  Future<void> syncData() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult.contains(ConnectivityResult.none)) return;

    // Simulate syncing schedules
    await _syncSchedules();
    // Simulate syncing tasks
    await _syncTasks();
    // Simulate syncing notes
    await _syncNotes();
  }

  Future<void> _syncSchedules() async {
    final db = await LocalDatabase.instance.database;
    final unsynced = await db.query('schedules', where: 'syncStatus = ?', whereArgs: [0]);
    
    for (var item in unsynced) {
      // Logic to POST to API
      // if (success) {
      await db.update('schedules', {'syncStatus': 1}, where: 'id = ?', whereArgs: [item['id']]);
      // }
    }
  }

  Future<void> _syncTasks() async {
    final db = await LocalDatabase.instance.database;
    final unsynced = await db.query('tasks', where: 'syncStatus = ?', whereArgs: [0]);
    for (var item in unsynced) {
      await db.update('tasks', {'syncStatus': 1}, where: 'id = ?', whereArgs: [item['id']]);
    }
  }

  Future<void> _syncNotes() async {
    final db = await LocalDatabase.instance.database;
    final unsynced = await db.query('notes', where: 'syncStatus = ?', whereArgs: [0]);
    for (var item in unsynced) {
      await db.update('notes', {'syncStatus': 1}, where: 'id = ?', whereArgs: [item['id']]);
    }
  }
}
