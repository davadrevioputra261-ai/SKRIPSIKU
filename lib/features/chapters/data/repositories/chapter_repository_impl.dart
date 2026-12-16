import '../../../../core/utils/data_notifier.dart';
import '../../domain/entities/chapter.dart';
import '../../domain/repositories/chapter_repository.dart';
import '../datasources/chapter_local_datasource.dart';
import '../models/chapter_model.dart';

class ChapterRepositoryImpl implements ChapterRepository {
  final ChapterLocalDataSource _ds;
  ChapterRepositoryImpl(this._ds);

  @override
  Future<List<Chapter>> getAll() => _ds.getAll();

  @override
  Future<void> add(Chapter c) async {
    await _ds.insert(ChapterModel.fromEntity(c));
    notifyDataChanged();
  }

  @override
  Future<void> update(Chapter c) async {
    await _ds.update(ChapterModel.fromEntity(c));
    notifyDataChanged();
  }

  @override
  Future<void> delete(int id) async {
    await _ds.delete(id);
    notifyDataChanged();
  }
}
