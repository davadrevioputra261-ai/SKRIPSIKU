import '../../../../core/database/database_helper.dart';
import '../models/research_image_model.dart';

class ResearchImageLocalDataSource {
  final DatabaseHelper _helper;
  ResearchImageLocalDataSource(this._helper);

  Future<List<ResearchImageModel>> getAll() async {
    final db = await _helper.database;
    final rows = await db.query(DatabaseHelper.tResearchImages, orderBy: 'tanggal_foto DESC, id DESC');
    return rows.map(ResearchImageModel.fromMap).toList();
  }

  Future<int> insert(ResearchImageModel m) async =>
      (await _helper.database).insert(DatabaseHelper.tResearchImages, m.toMap());

  Future<int> update(ResearchImageModel m) async => (await _helper.database)
      .update(DatabaseHelper.tResearchImages, m.toMap(), where: 'id = ?', whereArgs: [m.id]);

  Future<int> delete(int id) async => (await _helper.database)
      .delete(DatabaseHelper.tResearchImages, where: 'id = ?', whereArgs: [id]);
}
