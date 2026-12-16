import '../entities/chapter.dart';

abstract class ChapterRepository {
  Future<List<Chapter>> getAll();
  Future<void> add(Chapter chapter);
  Future<void> update(Chapter chapter);
  Future<void> delete(int id);
}
