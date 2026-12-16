import '../../domain/entities/chapter.dart';

class ChapterModel extends Chapter {
  const ChapterModel({
    super.id,
    required super.nomorBab,
    required super.judulBab,
    required super.judulSubBab,
    required super.isiTeks,
    required super.statusRevisi,
    required super.updatedAt,
  });

  factory ChapterModel.fromEntity(Chapter c) => ChapterModel(
        id: c.id,
        nomorBab: c.nomorBab,
        judulBab: c.judulBab,
        judulSubBab: c.judulSubBab,
        isiTeks: c.isiTeks,
        statusRevisi: c.statusRevisi,
        updatedAt: c.updatedAt,
      );

  factory ChapterModel.fromMap(Map<String, Object?> m) => ChapterModel(
        id: m['id'] as int?,
        nomorBab: m['nomor_bab'] as int,
        judulBab: m['judul_bab'] as String,
        judulSubBab: m['judul_sub_bab'] as String,
        isiTeks: (m['isi_teks'] as String?) ?? '',
        statusRevisi: (m['status_revisi'] as String?) ?? 'Belum Mulai',
        updatedAt: DateTime.parse(m['updated_at'] as String),
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'nomor_bab': nomorBab,
        'judul_bab': judulBab,
        'judul_sub_bab': judulSubBab,
        'isi_teks': isiTeks,
        'status_revisi': statusRevisi,
        'updated_at': updatedAt.toIso8601String(),
      };
}
