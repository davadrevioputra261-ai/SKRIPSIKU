import '../../../../core/database/database_helper.dart';
import '../models/chapter_model.dart';

class ChapterLocalDataSource {
  final DatabaseHelper _helper;
  ChapterLocalDataSource(this._helper);

  Future<List<ChapterModel>> getAll() async {
    final db = await _helper.database;
    final rows = await db.query(DatabaseHelper.tChapters, orderBy: 'nomor_bab ASC, id ASC');
    return rows.map(ChapterModel.fromMap).toList();
  }

  Future<int> insert(ChapterModel m) async {
    final db = await _helper.database;
    return db.insert(DatabaseHelper.tChapters, m.toMap());
  }

  Future<int> update(ChapterModel m) async {
    final db = await _helper.database;
    return db.update(DatabaseHelper.tChapters, m.toMap(), where: 'id = ?', whereArgs: [m.id]);
  }

  Future<int> delete(int id) async {
    final db = await _helper.database;
    return db.delete(DatabaseHelper.tChapters, where: 'id = ?', whereArgs: [id]);
  }
}
