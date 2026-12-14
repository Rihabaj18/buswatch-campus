import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'demo_seeder.dart';

/// Ouvre la base SQLite et crée les 3 tables au premier lancement.
class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  Future<Database>? _database;

  // On garde le Future : la base n'est ouverte qu'une seule fois.
  Future<Database> get database => _database ??= _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'buswatch.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createDb,
    );
  }

  Future<void> _createDb(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bus_lines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL,
        name TEXT NOT NULL,
        color_hex TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE bus_stops (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        line_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        stop_order INTEGER NOT NULL,
        mins_from_prev INTEGER NOT NULL,
        FOREIGN KEY (line_id) REFERENCES bus_lines (id)
      )
    ''');
    await db.execute('''
      CREATE TABLE reports (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        line_id INTEGER NOT NULL,
        stop_id INTEGER NOT NULL,
        status TEXT NOT NULL,
        crowd_level INTEGER NOT NULL CHECK (crowd_level BETWEEN 1 AND 3),
        created_at TEXT NOT NULL,
        FOREIGN KEY (line_id) REFERENCES bus_lines (id),
        FOREIGN KEY (stop_id) REFERENCES bus_stops (id)
      )
    ''');
    await DemoSeeder.seed(db);
  }
}
