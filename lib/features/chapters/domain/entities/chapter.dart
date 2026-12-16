class Chapter {
  final int? id;
  final int nomorBab;
  final String judulBab;
  final String judulSubBab;
  final String isiTeks;
  final String statusRevisi;
  final DateTime updatedAt;

  const Chapter({
    this.id,
    required this.nomorBab,
    required this.judulBab,
    required this.judulSubBab,
    this.isiTeks = '',
    this.statusRevisi = 'Belum Mulai',
    required this.updatedAt,
  });

  int get jumlahKata {
    final t = isiTeks.trim();
    return t.isEmpty ? 0 : t.split(RegExp(r'\s+')).length;
  }

  Chapter copyWith({
    String? judulSubBab,
    String? isiTeks,
    String? statusRevisi,
    DateTime? updatedAt,
  }) =>
      Chapter(
        id: id,
        nomorBab: nomorBab,
        judulBab: judulBab,
        judulSubBab: judulSubBab ?? this.judulSubBab,
        isiTeks: isiTeks ?? this.isiTeks,
        statusRevisi: statusRevisi ?? this.statusRevisi,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
