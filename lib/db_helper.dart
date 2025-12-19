import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'note.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'notes.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notes(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            text TEXT NOT NULL,
            date TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertNote(Note note) async {
    final database = await db;
    return await database.insert('notes', note.toMap());
  }

  Future<List<Note>> getNotes() async {
    final database = await db;
    final List<Map<String, dynamic>> maps =
    await database.query('notes', orderBy: 'id DESC'); // LIFO
    return List.generate(maps.length, (i) => Note.fromMap(maps[i]));
  }
}
