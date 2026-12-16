import 'core/database/database_helper.dart';
import 'features/chapters/data/datasources/chapter_local_datasource.dart';
import 'features/chapters/data/repositories/chapter_repository_impl.dart';
import 'features/chapters/domain/repositories/chapter_repository.dart';
import 'features/home/domain/usecases/get_dashboard_stats.dart';
import 'features/research_data/data/datasources/research_data_local_datasource.dart';
import 'features/research_data/data/repositories/research_data_repository_impl.dart';
import 'features/research_data/domain/repositories/research_data_repository.dart';
import 'features/research_images/data/datasources/research_image_local_datasource.dart';
import 'features/research_images/data/repositories/research_image_repository_impl.dart';
import 'features/research_images/domain/repositories/research_image_repository.dart';

// Dependency injection sederhana (tanpa package tambahan).
final _db = DatabaseHelper.instance;

final ChapterRepository chapterRepo =
    ChapterRepositoryImpl(ChapterLocalDataSource(_db));
final ResearchDataRepository researchDataRepo =
    ResearchDataRepositoryImpl(ResearchDataLocalDataSource(_db));
final ResearchImageRepository researchImageRepo =
    ResearchImageRepositoryImpl(ResearchImageLocalDataSource(_db));

final GetDashboardStats getDashboardStats =
    GetDashboardStats(chapterRepo, researchDataRepo, researchImageRepo);
