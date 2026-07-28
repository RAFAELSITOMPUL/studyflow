import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDatabase {
  static final LocalDatabase instance = LocalDatabase._init();
  static Database? _database;

  LocalDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('studyflow.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const textNullable = 'TEXT';
    const boolType = 'INTEGER NOT NULL';
    const intType = 'INTEGER NOT NULL';
    const doubleType = 'REAL NOT NULL';

    await db.execute('''
CREATE TABLE users (
  id $idType,
  name $textType,
  email $textType,
  nim $textNullable,
  major $textNullable,
  semester $textNullable,
  university $textNullable,
  phone $textNullable,
  address $textNullable,
  birthDate $textNullable,
  profilePhoto $textNullable,
  token $textNullable
)
''');

    await db.execute('''
CREATE TABLE schedules (
  id $idType,
  subject $textType,
  lecturer $textType,
  day $textType,
  startTime $textType,
  endTime $textType,
  room $textType,
  color $intType,
  notes $textNullable,
  reminderEnabled $boolType,
  syncStatus $intType
)
''');

    await db.execute('''
CREATE TABLE tasks (
  id $idType,
  title $textType,
  description $textType,
  subjectId $textNullable,
  deadline $textType,
  priority $textType,
  status $textType,
  progress $doubleType,
  category $textType,
  syncStatus $intType
)
''');

    await db.execute('''
CREATE TABLE notes (
  id $idType,
  title $textType,
  content $textType,
  category $textType,
  tags $textType,
  color $intType,
  isFavorite $boolType,
  createdAt $textType,
  updatedAt $textType,
  syncStatus $intType
)
''');

    await db.execute('''
CREATE TABLE reminders (
  id $idType,
  title $textType,
  type $textType,
  time $textType,
  isEnabled $boolType
)
''');
  }
}
