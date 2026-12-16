import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../constants/app_constants.dart';

/// Singleton pembuka database SQLite lokal (100% offline).
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'skripsi.db';
  static const _dbVersion = 1;

  static const tChapters = 'chapters';
  static const tResearchData = 'research_data';
  static const tResearchImages = 'research_images';

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      // onUpgrade: tambahkan migrasi di sini saat _dbVersion dinaikkan.
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tChapters (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nomor_bab INTEGER NOT NULL,
        judul_bab TEXT NOT NULL,
        judul_sub_bab TEXT NOT NULL,
        isi_teks TEXT NOT NULL DEFAULT '',
        status_revisi TEXT NOT NULL DEFAULT 'Belum Mulai',
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_chapters_bab ON $tChapters(nomor_bab)');

    await db.execute('''
      CREATE TABLE $tResearchData (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        judul_data TEXT NOT NULL,
        kategori TEXT NOT NULL,
        catatan_parameter TEXT NOT NULL DEFAULT '',
        file_path TEXT,
        tanggal_input TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tResearchImages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        judul_gambar TEXT NOT NULL,
        caption TEXT NOT NULL DEFAULT '',
        image_path TEXT NOT NULL,
        terkait_bab INTEGER,
        tanggal_foto TEXT NOT NULL
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_images_bab ON $tResearchImages(terkait_bab)');

    await _seedChapters(db);
  }

  Future<void> _seedChapters(Database db) async {
    final now = DateTime.now().toIso8601String();
    final batch = db.batch();
    AppConstants.outline.forEach((nomor, bab) {
      for (final sub in bab.subs) {
        batch.insert(tChapters, {
          'nomor_bab': nomor,
          'judul_bab': bab.judul,
          'judul_sub_bab': sub,
          'isi_teks': '',
          'status_revisi': AppConstants.statusBelum,
          'updated_at': now,
        });
      }
    });
    await batch.commit(noResult: true);
  }
}
