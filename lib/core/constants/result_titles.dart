class ResultTitle {
  const ResultTitle(this.minPercent, this.title, this.message);

  final int minPercent;
  final String title;
  final String message;
}

/// Urut naik berdasarkan [ResultTitle.minPercent]. Lihat PRD §4.5.
const List<ResultTitle> resultTitles = [
  ResultTitle(
    0,
    'Nyasar ke Cibiru',
    'Kamu yakin pernah ke UIN? Atau cuma lewat Jl. A.H. Nasution?',
  ),
  ResultTitle(
    20,
    'Mahasiswa Numpang Lewat',
    'Kuliah iya, kenal kampus belum.',
  ),
  ResultTitle(
    40,
    'Maba Baru Kelar PBAK',
    'Lumayan! Masih perlu banyak nongkrong di kampus.',
  ),
  ResultTitle(
    60,
    'Mahasiswa Aktif (Kadang-kadang)',
    'Sudah paham kampus, tinggal rajin ikut kegiatan.',
  ),
  ResultTitle(
    80,
    'Aktivis Kampus',
    'Hampir sempurna! Kurang sedikit lagi jadi legenda.',
  ),
  ResultTitle(
    100,
    'UIN Sejati 🏆',
    'Wahyu Memandu Ilmu, dan kamu memandu kampus!',
  ),
];
