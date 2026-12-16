import '../../domain/entities/research_image.dart';

class ResearchImageModel extends ResearchImage {
  const ResearchImageModel({
    super.id,
    required super.judulGambar,
    required super.caption,
    required super.imagePath,
    super.terkaitBab,
    required super.tanggalFoto,
  });

  factory ResearchImageModel.fromEntity(ResearchImage i) => ResearchImageModel(
        id: i.id,
        judulGambar: i.judulGambar,
        caption: i.caption,
        imagePath: i.imagePath,
        terkaitBab: i.terkaitBab,
        tanggalFoto: i.tanggalFoto,
      );

  factory ResearchImageModel.fromMap(Map<String, Object?> m) => ResearchImageModel(
        id: m['id'] as int?,
        judulGambar: m['judul_gambar'] as String,
        caption: (m['caption'] as String?) ?? '',
        imagePath: m['image_path'] as String,
        terkaitBab: m['terkait_bab'] as int?,
        tanggalFoto: DateTime.parse(m['tanggal_foto'] as String),
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'judul_gambar': judulGambar,
        'caption': caption,
        'image_path': imagePath,
        'terkait_bab': terkaitBab,
        'tanggal_foto': tanggalFoto.toIso8601String(),
      };
}
