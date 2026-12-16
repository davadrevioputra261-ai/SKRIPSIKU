import '../entities/research_image.dart';

abstract class ResearchImageRepository {
  Future<List<ResearchImage>> getAll();
  Future<void> add(ResearchImage image);
  Future<void> update(ResearchImage image);
  Future<void> delete(ResearchImage image);
}
