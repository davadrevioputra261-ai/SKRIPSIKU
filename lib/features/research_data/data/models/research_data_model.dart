import '../../domain/entities/research_data.dart';

class ResearchDataModel extends ResearchData {
  const ResearchDataModel({
    super.id,
    required super.judulData,
    required super.kategori,
    required super.catatanParameter,
    super.filePath,
    required super.tanggalInput,
  });

  factory ResearchDataModel.fromEntity(ResearchData d) => ResearchDataModel(
        id: d.id,
        judulData: d.judulData,
        kategori: d.kategori,
        catatanParameter: d.catatanParameter,
        filePath: d.filePath,
        tanggalInput: d.tanggalInput,
      );

  factory ResearchDataModel.fromMap(Map<String, Object?> m) => ResearchDataModel(
        id: m['id'] as int?,
        judulData: m['judul_data'] as String,
        kategori: m['kategori'] as String,
        catatanParameter: (m['catatan_parameter'] as String?) ?? '',
        filePath: m['file_path'] as String?,
        tanggalInput: DateTime.parse(m['tanggal_input'] as String),
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'judul_data': judulData,
        'kategori': kategori,
        'catatan_parameter': catatanParameter,
        'file_path': filePath,
        'tanggal_input': tanggalInput.toIso8601String(),
      };
}
