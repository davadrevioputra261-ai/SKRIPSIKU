class AppConstants {
  static const statusBelum = 'Belum Mulai';
  static const statusDraft = 'Draft';
  static const statusRevisi = 'Revisi';
  static const statusSelesai = 'Selesai';
  static const statusList = [statusBelum, statusDraft, statusRevisi, statusSelesai];

  /// Kategori data riset (sesuaikan dengan bidang ilmu Anda).
  static const kategoriData = [
    'Pengamatan Lapangan',
    'Hasil Laboratorium',
    'Data Sekunder',
    'Kuesioner / Wawancara',
    'Lainnya',
  ];

  /// Kerangka bawaan Bab 1-5 (otomatis dibuat saat database pertama kali dibuat).
  static const outline = <int, ({String judul, List<String> subs})>{
    1: (judul: 'Pendahuluan', subs: [
      '1.1 Latar Belakang',
      '1.2 Rumusan Masalah',
      '1.3 Tujuan Penelitian',
      '1.4 Manfaat Penelitian',
      '1.5 Batasan Masalah',
    ]),
    2: (judul: 'Tinjauan Pustaka', subs: [
      '2.1 Landasan Teori',
      '2.2 Penelitian Terdahulu',
      '2.3 Kerangka Pemikiran',
      '2.4 Hipotesis',
    ]),
    3: (judul: 'Metodologi Penelitian', subs: [
      '3.1 Waktu dan Tempat',
      '3.2 Alat dan Bahan',
      '3.3 Rancangan Percobaan',
      '3.4 Prosedur Penelitian',
      '3.5 Parameter Pengamatan',
      '3.6 Analisis Data',
    ]),
    4: (judul: 'Hasil dan Pembahasan', subs: [
      '4.1 Hasil Penelitian',
      '4.2 Pembahasan',
    ]),
    5: (judul: 'Penutup', subs: [
      '5.1 Kesimpulan',
      '5.2 Saran',
    ]),
  };
}
