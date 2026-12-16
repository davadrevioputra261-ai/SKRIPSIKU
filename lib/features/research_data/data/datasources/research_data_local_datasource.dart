import '../../../../core/database/database_helper.dart';
import '../models/research_data_model.dart';

class ResearchDataLocalDataSource {
  final DatabaseHelper _helper;
  ResearchDataLocalDataSource(this._helper);

  Future<List<ResearchDataModel>> getAll() async {
    final db = await _helper.database;
    final rows = await db.query(DatabaseHelper.tResearchData, orderBy: 'tanggal_input DESC, id DESC');
    return rows.map(ResearchDataModel.fromMap).toList();
  }

  Future<int> insert(ResearchDataModel m) async =>
      (await _helper.database).insert(DatabaseHelper.tResearchData, m.toMap());

  Future<int> update(ResearchDataModel m) async => (await _helper.database)
      .update(DatabaseHelper.tResearchData, m.toMap(), where: 'id = ?', whereArgs: [m.id]);

  Future<int> delete(int id) async => (await _helper.database)
      .delete(DatabaseHelper.tResearchData, where: 'id = ?', whereArgs: [id]);
}
