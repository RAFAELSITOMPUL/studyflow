import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/note_model.dart';
import '../data/sources/local_database.dart';
import 'package:sqflite/sqflite.dart';

class NoteNotifier extends StateNotifier<List<NoteModel>> {
  NoteNotifier() : super([]) {
    loadNotes();
  }

  Future<void> loadNotes() async {
    final db = await LocalDatabase.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('notes');
    state = maps.map((map) => NoteModel.fromMap(map)).toList();
  }

  Future<void> addNote(NoteModel note) async {
    final db = await LocalDatabase.instance.database;
    await db.insert('notes', note.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    await loadNotes();
  }

  Future<void> updateNote(NoteModel note) async {
    final db = await LocalDatabase.instance.database;
    await db.update('notes', note.toMap(), where: 'id = ?', whereArgs: [note.id]);
    await loadNotes();
  }

  Future<void> deleteNote(String id) async {
    final db = await LocalDatabase.instance.database;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
    await loadNotes();
  }
}

final noteProvider = StateNotifierProvider<NoteNotifier, List<NoteModel>>((ref) {
  return NoteNotifier();
});
