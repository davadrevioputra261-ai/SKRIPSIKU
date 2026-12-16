import '../../../../core/utils/data_notifier.dart';
import '../../../../core/utils/file_storage.dart';
import '../../domain/entities/research_image.dart';
import '../../domain/repositories/research_image_repository.dart';
import '../datasources/research_image_local_datasource.dart';
import '../models/research_image_model.dart';

class ResearchImageRepositoryImpl implements ResearchImageRepository {
  final ResearchImageLocalDataSource _ds;
  ResearchImageRepositoryImpl(this._ds);

  @override
  Future<List<ResearchImage>> getAll() => _ds.getAll();

  @override
  Future<void> add(ResearchImage i) async {
    await _ds.insert(ResearchImageModel.fromEntity(i));
    notifyDataChanged();
  }

  @override
  Future<void> update(ResearchImage i) async {
    await _ds.update(ResearchImageModel.fromEntity(i));
    notifyDataChanged();
  }

  @override
  Future<void> delete(ResearchImage i) async {
    await _ds.delete(i.id!);
    await FileStorage.deleteIfExists(i.imagePath);
    notifyDataChanged();
  }
}
