class ResearchData {
  final int? id;
  final String judulData;
  final String kategori;
  final String catatanParameter;
  final String? filePath;
  final DateTime tanggalInput;

  const ResearchData({
    this.id,
    required this.judulData,
    required this.kategori,
    this.catatanParameter = '',
    this.filePath,
    required this.tanggalInput,
  });
}
