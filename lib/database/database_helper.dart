import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

class DbHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  static Future<Database> _initDb() async {
    String databasePath = await getDatabasesPath();
    // GANTI NAMA FILE DB JADI SOLUSI INSTAN BIAR BISA KLIK SIMPAN LAGI!
    String path = p.join(databasePath, 'pengingat_tugas.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Tabel Users
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT,
            password TEXT,
            nama_lengkap TEXT
          )
        ''');

        // Tabel Tasks (Kolom judul diganti jadi 'tugas' bre!)
        await db.execute('''
          CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tugas TEXT,
            matkul TEXT,
            deadline TEXT,
            status TEXT,
            prioritas TEXT 
          )
        ''');

        // Tabel Baru untuk Menyimpan Daftar Pilihan Mata Kuliah
        await db.execute('''
          CREATE TABLE courses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama_matkul TEXT
          )
        ''');

        // Suntik Akun Demo murni Rian doang
        await db.insert('users', {
          'username': 'rian',
          'password': '0000',
          'nama_lengkap': 'Rian'
        });

        // Suntik Pilihan Mata Kuliah Default biar gak kosong pas awal buka
        await db.insert('courses', {'nama_matkul': 'Teknik Kompilasi'});
        await db.insert('courses', {'nama_matkul': 'Sistem Operasi'});
        await db.insert('courses', {'nama_matkul': 'Basis Data'});
      },
    );
  }
}