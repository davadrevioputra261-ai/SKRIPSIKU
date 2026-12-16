class ResearchImage {
  final int? id;
  final String judulGambar;
  final String caption;
  final String imagePath;
  final int? terkaitBab;
  final DateTime tanggalFoto;

  const ResearchImage({
    this.id,
    required this.judulGambar,
    this.caption = '',
    required this.imagePath,
    this.terkaitBab,
    required this.tanggalFoto,
  });
}
