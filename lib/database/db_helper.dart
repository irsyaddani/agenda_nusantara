import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/tugas.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();

  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('agenda_nusantara.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Membuat tabel tugas saat database pertama kali dibuka
    await db.execute('''
      CREATE TABLE tugas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        judul TEXT,
        deskripsi TEXT,
        tanggal_jatuh_tempo TEXT,
        kategori TEXT,
        is_selesai INTEGER,
        created_at TEXT
      )
    ''');
  }

  Future<int> tambahTugas(Tugas tugas) async {
    final db = await instance.database;

    return await db.insert(
      'tugas',
      tugas.toMap(),
    );
  }

  Future<List<Tugas>> ambilSemuaTugas() async {
    final db = await instance.database;

    final result = await db.query(
      'tugas',
      orderBy: 'created_at DESC',
    );

    return result.map((map) => Tugas.fromMap(map)).toList();
  }

  Future<List<Tugas>> ambilTugasBerdasarkanKategori(String kategori) async {
    final db = await instance.database;

    final result = await db.query(
      'tugas',
      where: 'kategori = ?',
      whereArgs: [kategori],
      orderBy: 'created_at DESC',
    );

    return result.map((map) => Tugas.fromMap(map)).toList();
  }

  Future<int> updateStatusTugas(int id, int isSelesai) async {
    final db = await instance.database;

    return await db.update(
      'tugas',
      {
        'is_selesai': isSelesai,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> hapusTugas(int id) async {
    final db = await instance.database;

    return await db.delete(
      'tugas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    final db = await instance.database;
    await db.close();
    _database = null;
  }
}
