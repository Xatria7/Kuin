import '../models/quiz_models.dart';

const List<QuizStage> quizStagesData = [
  QuizStage(
    id: 'stage1',
    name: 'Maba',
    difficulty: 'Tingkat Mudah',
    sks: 2,
    timePerQuestion: 20,
    description:
        'Pemanasan dulu! Soal-soal dasar seputar kampus UIN dan kehidupan mahasiswa baru.',
    questions: [
      Question(
        q: 'Kepanjangan resmi dari singkatan UIN adalah...',
        options: [
          'Universitas Islam Nasional',
          'Universitas Islam Negeri',
          'Universitas Ilmu Nusantara',
          'Universitas Indonesia Negeri',
        ],
        correct: 1,
        explain:
            'UIN adalah Universitas Islam Negeri, perguruan tinggi keagamaan Islam negeri di bawah naungan Kemenag RI.',
      ),
      Question(
        q: 'Sebelum bertransformasi menjadi UIN, sebagian besar kampus UIN dulunya bernama...',
        options: ['IAIN', 'IKIP', 'STMIK', 'AKPER'],
        correct: 0,
        explain:
            'Mayoritas UIN berawal dari Institut Agama Islam Negeri (IAIN) sebelum berstatus universitas.',
      ),
      Question(
        q: 'Kegiatan orientasi atau pengenalan kampus bagi mahasiswa baru di UIN umumnya dikenal dengan sebutan...',
        options: ['PBAK', 'MOS', 'LDKM', 'Wisuda'],
        correct: 0,
        explain:
            'PBAK (Pengenalan Budaya Akademik dan Kemahasiswaan) adalah gerbang resmi maba kenalan sama budaya kampus UIN.',
      ),
      Question(
        q: 'Kartu yang berisi daftar mata kuliah yang kamu ambil di awal semester disebut...',
        options: ['KHS', 'KRS', 'KTM', 'KTP'],
        correct: 1,
        explain:
            'KRS (Kartu Rencana Studi) itu momen deg-degan tiap awal semester pas rebutan kelas dan dosen.',
      ),
      Question(
        q: 'Fakultas yang secara khusus mengkaji ilmu pendidikan dan keguruan di UIN biasanya bernama...',
        options: [
          'Fakultas Syariah dan Hukum',
          'Fakultas Ilmu Tarbiyah dan Keguruan',
          'Fakultas Ushuluddin',
          'Fakultas Adab dan Humaniora',
        ],
        correct: 1,
        explain:
            'Tarbiyah berasal dari kata Arab yang berarti pendidikan, jadi rumah bagi calon guru dan pendidik.',
      ),
      Question(
        q: 'Di lingkungan UIN, istilah Ma\'had Al-Jami\'ah merujuk pada...',
        options: [
          'Kantin kejujuran kampus',
          'Asrama atau pesantren mahasiswa milik kampus',
          'Gedung rektorat utama',
          'Tempat parkir khusus dosen',
        ],
        correct: 1,
        explain:
            'Ma\'had Al-Jami\'ah adalah asrama berbasis pesantren di kampus UIN, biasanya wajib untuk maba di beberapa UIN.',
      ),
      Question(
        q: 'Surat atau dokumen yang merangkum nilai akhir semua mata kuliah dalam satu semester disebut...',
        options: ['KHS', 'KRS', 'SPJ', 'SKCK'],
        correct: 0,
        explain:
            'KHS (Kartu Hasil Studi) adalah rapor semesteran yang bikin jantung berdebar tiap kali portal akademik dibuka.',
      ),
      Question(
        q: 'Sebutan akrab untuk mahasiswa yang kegiatannya cuma kuliah lalu langsung pulang tanpa ikut organisasi adalah...',
        options: [
          'Mahasiswa Kura-Kura',
          'Mahasiswa Kupu-Kupu',
          'Mahasiswa Kunang-Kunang',
          'Mahasiswa Kuda-Kuda',
        ],
        correct: 1,
        explain:
            'Kupu-Kupu alias Kuliah Pulang-Kuliah Pulang, kebalikan dari Kura-Kura (Kuliah Rapat-Kuliah Rapat).',
      ),
      Question(
        q: 'Untuk lulus dan meraih gelar sarjana (S1), mahasiswa UIN umumnya wajib menempuh program pengabdian masyarakat yang disebut...',
        options: ['PKL', 'KKN', 'PPL', 'OSPEK'],
        correct: 1,
        explain:
            'KKN (Kuliah Kerja Nyata) jadi ajang mengabdi di desa sekaligus ujian kekompakan sekelompok mahasiswa.',
      ),
      Question(
        q: 'Fakultas Adab dan Humaniora di UIN identik dengan kajian di bidang...',
        options: [
          'Kedokteran dan farmasi',
          'Bahasa, sastra, sejarah, dan peradaban Islam',
          'Teknik sipil dan arsitektur',
          'Akuntansi dan perbankan',
        ],
        correct: 1,
        explain:
            'Kata \'Adab\' merujuk pada sastra, budaya, dan humaniora, jadi gudangnya anak bahasa dan sejarah Islam.',
      ),
    ],
  ),
  QuizStage(
    id: 'stage2',
    name: 'Mahasiswa Aktif',
    difficulty: 'Tingkat Sedang',
    sks: 3,
    timePerQuestion: 15,
    description:
        'Masuk fase sibuk organisasi, istilah akademik, dan kultur kampus yang makin kental.',
    questions: [
      Question(
        q: 'Dalam struktur organisasi kemahasiswaan (Ormawa) UIN, lembaga eksekutif mahasiswa di tingkat universitas atau fakultas disebut...',
        options: ['SEMA', 'DEMA', 'UKM', 'LSO'],
        correct: 1,
        explain:
            'DEMA (Dewan Eksekutif Mahasiswa) itu setara BEM, sedangkan SEMA (Senat Mahasiswa) menjalankan fungsi legislatif.',
      ),
      Question(
        q: 'Sidang akhir untuk mempertanggungjawabkan skripsi di hadapan dewan penguji di UIN sering disebut...',
        options: ['Munaqasyah', 'Yudisium', 'Matrikulasi', 'Studium Generale'],
        correct: 0,
        explain:
            'Sidang Munaqasyah adalah momen sakral penentu kelulusan sebelum resmi menyandang gelar sarjana.',
      ),
      Question(
        q: 'Fakultas Ushuluddin di UIN secara khusus mendalami bidang keilmuan...',
        options: [
          'Hukum perdata dan pidana Islam',
          'Ilmu akidah, filsafat Islam, tasawuf, dan tafsir hadis',
          'Manajemen bisnis syariah',
          'Ilmu komunikasi dan penyiaran',
        ],
        correct: 1,
        explain:
            'Ushuluddin berarti pokok-pokok agama, tempatnya mahasiswa mendalami teologi, filsafat, dan pemikiran Islam.',
      ),
      Question(
        q: 'Pengesahan kelulusan secara administratif di tingkat fakultas setelah sidang skripsi dan revisi tuntas disebut...',
        options: ['Wisuda', 'Yudisium', 'Registrasi Ulang', 'Drop Out'],
        correct: 1,
        explain:
            'Yudisium menandai status kamu resmi lulus secara akademik sebelum seremoni wisuda digelar.',
      ),
      Question(
        q: 'Istilah IPK merupakan singkatan dari...',
        options: [
          'Indeks Prestasi Kuliah',
          'Indeks Prestasi Kumulatif',
          'Indeks Penilaian Kampus',
          'Ikatan Pelajar Kampus',
        ],
        correct: 1,
        explain:
            'IPK adalah rata-rata nilai dari seluruh semester yang sudah ditempuh, bukan cuma satu semester (IPS).',
      ),
      Question(
        q: 'Mahasiswa yang tidak bisa menuntaskan kuliah tepat waktu dan harus mengambil semester tambahan di akhir masa studi sering berseloroh sedang masuk fase...',
        options: [
          'Semester Pendek',
          'Semester Ekstensi / Perpanjangan',
          'Semester Akselerasi',
          'Semester Sisipan',
        ],
        correct: 1,
        explain:
            'Masuk semester 9 ke atas berarti mulai masuk fase perpanjangan studi yang butuh ekstra kesabaran dan kopi.',
      ),
      Question(
        q: 'Kuliah umum perdana yang biasanya menghadirkan tokoh nasional atau guru besar di awal tahun akademik disebut...',
        options: ['Studium Generale', 'Kuliah Lapangan', 'Responsi', 'Praktikum'],
        correct: 0,
        explain:
            'Studium Generale selalu jadi agenda wajib di auditorium utama buat membuka wawasan mahasiswa baru maupun lama.',
      ),
      Question(
        q: 'Dalam penulisan karya ilmiah dan skripsi di UIN yang mengutip teks Arab, mahasiswa wajib memperhatikan pedoman...',
        options: [
          'Transliterasi Arab-Latin',
          'Daftar Pustaka Gaya MLA saja',
          'Notasi Musik Nusantara',
          'Kode Etik Jurnalistik',
        ],
        correct: 0,
        explain:
            'Salah satu ciri khas skripsi anak UIN adalah ketelitian pedoman transliterasi Arab-Latin sesuai SKB 2 Menteri.',
      ),
      Question(
        q: 'Jika seorang mahasiswa UIN mengambil mata kuliah di luar jadwal reguler saat liburan semester untuk memperbaiki nilai atau mempercepat lulus, itu disebut...',
        options: [
          'Semester Antara / Semester Pendek',
          'Cuti Akademik',
          'Pindah Jalur',
          'Magang Merdeka',
        ],
        correct: 0,
        explain:
            'Semester Pendek (SP) atau Semester Antara jadi jurus andalan buat ngejar SKS atau menebus nilai C.',
      ),
      Question(
        q: 'Organisasi mahasiswa ekstra kampus yang paling sering mewarnai dinamika diskusi dan pergerakan di lingkungan UIN antara lain...',
        options: [
          'PMII, HMI, IMM, dan KAMMI',
          'OSIS dan Pramuka',
          'Karang Taruna',
          'PSSI dan PBSI',
        ],
        correct: 0,
        explain:
            'Dinamika diskusi di warung kopi sekitar UIN hampir selalu diramaikan kader PMII, HMI, IMM, hingga KAMMI.',
      ),
    ],
  ),
  QuizStage(
    id: 'stage3',
    name: 'Mahasiswa Abadi',
    difficulty: 'Tingkat Sulit',
    sks: 4,
    timePerQuestion: 10,
    description:
        'Waktunya pembuktian! Sejarah mendalam, tokoh pemikir, dan detail yang cuma diketahui orang dalam.',
    questions: [
      Question(
        q: 'Perguruan tinggi Islam pertama yang menjadi cikal bakal berdirinya UIN di Indonesia (didirikan tahun 1957 sebagai ADIA sebelum menjadi IAIN) berada di kota...',
        options: [
          'Jakarta dan Yogyakarta',
          'Bandung dan Surabaya',
          'Makassar dan Medan',
          'Malang dan Aceh',
        ],
        correct: 0,
        explain:
            'ADIA (Akademi Dinas Ilmu Agama) di Jakarta dan PTAIN di Yogyakarta adalah dua pilar berdirinya IAIN pertama di Indonesia.',
      ),
      Question(
        q: 'Tokoh cendekiawan Muslim sekaligus Rektor IAIN/UIN Syarif Hidayatullah Jakarta yang mempelopori transformasi IAIN menjadi UIN pada 2002 adalah...',
        options: [
          'Prof. Dr. Azyumardi Azra',
          'Prof. Dr. Nurcholish Madjid',
          'Prof. Dr. Quraish Shihab',
          'Prof. Dr. Mukti Ali',
        ],
        correct: 0,
        explain:
            'Prof. Azyumardi Azra memimpin transformasi bersejarah IAIN Jakarta menjadi UIN Syarif Hidayatullah Jakarta pada Mei 2002.',
      ),
      Question(
        q: 'UIN Sunan Kalijaga Yogyakarta dikenal luas dengan paradigma keilmuan yang disebut...',
        options: [
          'Integrasi-Interkoneksi',
          'Pohon Ilmu',
          'Wahyu Memandu Ilmu',
          'Roda Ilmu',
        ],
        correct: 0,
        explain:
            'Konsep Integrasi-Interkoneksi ala UIN Suka digagas Prof. Amin Abdullah untuk menjembatani ilmu agama dan sains.',
      ),
      Question(
        q: 'Sementara itu, UIN Maulana Malik Ibrahim Malang memopulerkan metafora integrasi ilmu dalam bentuk...',
        options: [
          'Pohon Ilmu',
          'Jaring Laba-Laba',
          'Menara Kembar',
          'Roda Berputar',
        ],
        correct: 0,
        explain:
            'Metafora Pohon Ilmu di UIN Malang menempatkan Al-Qur\'an dan Sunnah sebagai akar yang menopang cabang sains modern.',
      ),
      Question(
        q: 'Di UIN Sunan Gunung Djati Bandung, paradigma keilmuan khas kampusnya dikenal dengan istilah...',
        options: [
          'Wahyu Memandu Ilmu',
          'Horizon Ilmu',
          'Islamisasi Sains',
          'Tri Dharma Nusantara',
        ],
        correct: 0,
        explain:
            '\'Wahyu Memandu Ilmu\' menjadi semboyan dan kerangka filosofis UIN SGD Bandung dalam memadukan wahyu dan riset.',
      ),
      Question(
        q: 'Rektor legendaris IAIN Yogyakarta yang juga pernah menjabat Menteri Agama RI serta dikenal sebagai pelopor studi perbandingan agama di Indonesia adalah...',
        options: [
          'Prof. Dr. H. A. Mukti Ali',
          'K.H. Saifuddin Zuhri',
          'Prof. Dr. Harun Nasution',
          'Buya Hamka',
        ],
        correct: 0,
        explain:
            'Prof. Mukti Ali membawa pendekatan ilmiah-komparatif ke dalam kajian agama di IAIN Yogyakarta sejak era 1970-an.',
      ),
      Question(
        q: 'Tokoh pemikir Islam rasional yang sangat berpengaruh di IAIN Jakarta era 1970–1980-an dan menulis buku legendaris \'Islam Ditinjau dari Berbagai Aspeknya\' adalah...',
        options: [
          'Prof. Dr. Harun Nasution',
          'Prof. Dr. Dawam Rahardjo',
          'Prof. Dr. Kuntowijoyo',
          'Prof. Dr. Syafii Maarif',
        ],
        correct: 0,
        explain:
            'Harun Nasution memperkenalkan kajian Islam yang rasional dan multidisipliner yang menjadi fondasi pemikiran mahasiswa UIN Jakarta.',
      ),
      Question(
        q: 'Dalam aturan masa studi S1 di perguruan tinggi termasuk UIN, batas maksimal tempuh studi sebelum mahasiswa terancam sanksi Drop Out (DO) umumnya adalah...',
        options: [
          '10 semester (5 tahun)',
          '12 semester (6 tahun)',
          '14 semester (7 tahun)',
          '16 semester (8 tahun)',
        ],
        correct: 2,
        explain:
            'Batas maksimal 14 semester (7 tahun) adalah garis finis paling menegangkan bagi para pejuang gelar \'Mahasiswa Abadi\'.',
      ),
      Question(
        q: 'Istilah TOAFL yang sering menjadi syarat kelulusan atau yudisium di lingkungan UIN merupakan tes standar kemahiran untuk bahasa...',
        options: ['Inggris', 'Arab', 'Indonesia', 'Persia'],
        correct: 1,
        explain:
            'TOAFL (Test of Arabic as a Foreign Language) dan TOEFL sama-sama jadi syarat wajib sebelum mendaftar sidang munaqasyah.',
      ),
      Question(
        q: 'Transformasi PTKIN menjadi UIN secara nasional berada di bawah koordinasi Direktorat...',
        options: [
          'Diktis (Pendidikan Tinggi Keagamaan Islam) Kemenag RI',
          'Dikti Kemendikbudristek saja',
          'Bappenas RI',
          'LIPI / BRIN',
        ],
        correct: 0,
        explain:
            'Direktorat Pendidikan Tinggi Keagamaan Islam (Diktis) Kemenag RI adalah induk koordinasi seluruh UIN, IAIN, dan STAIN.',
      ),
    ],
  ),
];

const List<LeaderboardItem> defaultLeaderboard = [
  LeaderboardItem(name: 'Nadia Putri (UIN JKT)', ipk: 3.92, predikat: 'Cumlaude'),
  LeaderboardItem(name: 'Fajar Ramadhan (UIN SUKA)', ipk: 3.84, predikat: 'Cumlaude'),
  LeaderboardItem(name: 'Siti Aisyah (UIN MALIKI)', ipk: 3.76, predikat: 'Cumlaude'),
  LeaderboardItem(name: 'Bagas Prakoso (UIN SGD)', ipk: 3.63, predikat: 'Cumlaude'),
  LeaderboardItem(name: 'Rizky Hidayat (UIN Walisongo)', ipk: 3.52, predikat: 'Cumlaude'),
  LeaderboardItem(name: 'Zahra Amalia (UIN Alauddin)', ipk: 3.41, predikat: 'Sangat Memuaskan'),
  LeaderboardItem(name: 'Dimas Nugroho (UIN Raden Fatah)', ipk: 3.28, predikat: 'Sangat Memuaskan'),
  LeaderboardItem(name: 'Laila Sari (UIN Ar-Raniry)', ipk: 3.12, predikat: 'Sangat Memuaskan'),
  LeaderboardItem(name: 'Ilham Maulana (UIN Sumut)', ipk: 2.89, predikat: 'Memuaskan'),
  LeaderboardItem(name: 'Taufik Akbar (UIN Imam Bonjol)', ipk: 2.67, predikat: 'Memuaskan'),
];

Map<String, dynamic> scoreToGrade(int score) {
  if (score >= 9) return {'letter': 'A', 'mutu': 4.0};
  if (score == 8) return {'letter': 'A-', 'mutu': 3.7};
  if (score == 7) return {'letter': 'B+', 'mutu': 3.3};
  if (score == 6) return {'letter': 'B', 'mutu': 3.0};
  if (score == 5) return {'letter': 'B-', 'mutu': 2.7};
  if (score == 4) return {'letter': 'C+', 'mutu': 2.3};
  if (score == 3) return {'letter': 'C', 'mutu': 2.0};
  if (score == 2) return {'letter': 'D', 'mutu': 1.0};
  return {'letter': 'E', 'mutu': 0.0};
}

String getPredikat(double ipk) {
  if (ipk >= 3.51) return 'Cumlaude';
  if (ipk >= 3.00) return 'Sangat Memuaskan';
  if (ipk >= 2.50) return 'Memuaskan';
  return 'Perlu Remedial';
}

Personality getPersonality(double ipk) {
  if (ipk >= 3.75) {
    return const Personality(
      title: 'Anak UIN Sejati',
      desc:
          'Dari urusan KRS sampai sejarah rektor, kamu hafal luar kepala. Tinggal nunggu jadwal wisuda aja nih!',
    );
  }
  if (ipk >= 3.51) {
    return const Personality(
      title: 'Aktivis Kampus Idaman',
      desc:
          'Akademik jalan, organisasi paham, diskusi warung kopi pun nyambung. Paket lengkap anak UIN!',
    );
  }
  if (ipk >= 3.00) {
    return const Personality(
      title: 'Pejuang KRS Tangguh',
      desc:
          'Kamu cukup paham seluk-beluk UIN. Sedikit lagi ngopi bareng senior, bakal makin khatam.',
    );
  }
  if (ipk >= 2.50) {
    return const Personality(
      title: 'Mahasiswa Kupu-Kupu Santai',
      desc:
          'Yang penting hadir kelas dan lulus tepat waktu, urusan sejarah kampus nyusul belakangan.',
    );
  }
  return const Personality(
    title: 'Maba Nyasar Gedung',
    desc:
        'Kayaknya kamu baru banget mampir ke UIN, atau lagi butuh Semester Pendek buat kenalan lagi!',
  );
}

String formatIpk(double ipk) {
  return ipk.toStringAsFixed(2).replaceAll('.', ',');
}
