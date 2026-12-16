import '../../../../core/constants/app_constants.dart';
import '../../../chapters/domain/entities/chapter.dart';
import '../../../chapters/domain/repositories/chapter_repository.dart';
import '../../../research_data/domain/repositories/research_data_repository.dart';
import '../../../research_images/domain/repositories/research_image_repository.dart';

class BabProgress {
  final int nomor;
  final String judul;
  final int total;
  final int selesai;
  const BabProgress(this.nomor, this.judul, this.total, this.selesai);
  double get ratio => total == 0 ? 0 : selesai / total;
}

class DashboardStats {
  final int totalSubBab, selesai, revisi, draft, belumMulai, totalKata, totalData, totalFoto;
  final List<BabProgress> perBab;
  final List<Chapter> revisiTerakhir;

  const DashboardStats({
    required this.totalSubBab,
    required this.selesai,
    required this.revisi,
    required this.draft,
    required this.belumMulai,
    required this.totalKata,
    required this.totalData,
    required this.totalFoto,
    required this.perBab,
    required this.revisiTerakhir,
  });

  double get progress => totalSubBab == 0 ? 0 : selesai / totalSubBab;
}

class GetDashboardStats {
  final ChapterRepository _chapters;
  final ResearchDataRepository _data;
  final ResearchImageRepository _images;
  GetDashboardStats(this._chapters, this._data, this._images);

  Future<DashboardStats> call() async {
    final chapters = await _chapters.getAll();
    final data = await _data.getAll();
    final images = await _images.getAll();

    int count(String s) => chapters.where((c) => c.statusRevisi == s).length;

    final grouped = <int, List<Chapter>>{};
    for (final c in chapters) {
      grouped.putIfAbsent(c.nomorBab, () => []).add(c);
    }
    final perBab = grouped.entries
        .map((e) => BabProgress(
              e.key,
              e.value.first.judulBab,
              e.value.length,
              e.value.where((c) => c.statusRevisi == AppConstants.statusSelesai).length,
            ))
        .toList();

    final revisi = chapters.where((c) => c.statusRevisi == AppConstants.statusRevisi).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return DashboardStats(
      totalSubBab: chapters.length,
      selesai: count(AppConstants.statusSelesai),
      revisi: count(AppConstants.statusRevisi),
      draft: count(AppConstants.statusDraft),
      belumMulai: count(AppConstants.statusBelum),
      totalKata: chapters.fold(0, (s, c) => s + c.jumlahKata),
      totalData: data.length,
      totalFoto: images.length,
      perBab: perBab,
      revisiTerakhir: revisi.take(5).toList(),
    );
  }
}
