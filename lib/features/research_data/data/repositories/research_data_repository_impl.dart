import '../../../../core/utils/data_notifier.dart';
import '../../../../core/utils/file_storage.dart';
import '../../domain/entities/research_data.dart';
import '../../domain/repositories/research_data_repository.dart';
import '../datasources/research_data_local_datasource.dart';
import '../models/research_data_model.dart';

class ResearchDataRepositoryImpl implements ResearchDataRepository {
  final ResearchDataLocalDataSource _ds;
  ResearchDataRepositoryImpl(this._ds);

  @override
  Future<List<ResearchData>> getAll() => _ds.getAll();

  @override
  Future<void> add(ResearchData d) async {
    await _ds.insert(ResearchDataModel.fromEntity(d));
    notifyDataChanged();
  }

  @override
  Future<void> update(ResearchData d) async {
    await _ds.update(ResearchDataModel.fromEntity(d));
    notifyDataChanged();
  }

  @override
  Future<void> delete(ResearchData d) async {
    await _ds.delete(d.id!);
    await FileStorage.deleteIfExists(d.filePath);
    notifyDataChanged();
  }
}
