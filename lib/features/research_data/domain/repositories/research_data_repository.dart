import '../entities/research_data.dart';

abstract class ResearchDataRepository {
  Future<List<ResearchData>> getAll();
  Future<void> add(ResearchData data);
  Future<void> update(ResearchData data);
  Future<void> delete(ResearchData data);
}
