/// Semua teks UI (Bahasa Indonesia santai). Siap untuk i18n.
class Strings {
  const Strings._();

  static const appName = 'Kuin';
  static const appTagline = 'Kuis Seberapa UIN Kamu';
  static const homeBadge = 'EDISI KAMPUS UIN';
  static const homeDescription =
      'Jawab 15 soal seputar UIN Sunan Gunung Djati Bandung. '
      'Makin akhir makin sulit, makin besar nilainya!';
  static const playSolo = 'Main Solo';
  static const howToPlayTitle = 'Cara Main';
  static const howToPlay = [
    '15 soal, makin lama makin sulit. Nilai: 4% · 6% · 10% per soal.',
    'Waktu 30 detik per soal. Salah atau waktu habis tidak menghentikan game.',
    'Pilih jawaban, lalu kunci dengan "Jawaban Final!".',
    'Bantuan 50:50 dan Telepon masing-masing hanya 1× per sesi.',
  ];
  static const themeLight = 'Terang';
  static const themeDark = 'Gelap';
  static const themeToggleTooltip = 'Ganti tema';
  static const audioTooltip = 'Pengaturan audio';
  static const audioTitle = 'Pengaturan Audio';
  static const musicLabel = 'Musik Latar';
  static const sfxLabel = 'Efek Suara (SFX)';
  static const closeLabel = 'Tutup';

  static const introTitle = 'Siap jadi UIN Sejati?';
  static const introGo = 'Hayu urang mulai!';

  static String levelLabel(int level, int total) => 'Level $level/$total';
  static String scoreLabel(int percent) => 'UIN: $percent%';
  static const categoryPrefix = 'KATEGORI';
  static const finalAnswer = 'JAWABAN FINAL!';
  static const next = 'Lanjut';
  static const seeResult = 'Lihat Hasil';
  static const timeUp = 'Waktu habis!';
  static const correct = 'Tepat sekali!';
  static const wrong = 'Kurang tepat nih.';
  static String pointsGained(int p) => '+$p%';
  static const fiftyFifty = '50:50';
  static const phone = 'Telepon';
  static const lifelineUsed = 'Sudah dipakai';

  static const pickWhoToCall = 'Telepon siapa?';
  static const callDosen = 'Dosen';
  static const callDosenDesc = 'Memberi petunjuk, tapi tidak menyebut jawaban.';
  static const callSenior = 'Senior';
  static const callSeniorDesc =
      'Langsung menyebut jawaban (belum tentu benar).';
  static const ringing = 'Berdering…';
  static const closeCall = 'Tutup telepon';

  static String dosenSays(String hint) =>
      'Hmm, coba pikirkan ini ya: "$hint" Semoga membantu!';
  static const seniorTemplates = [
    'Wah, kalau nggak salah sih {L}, soalnya dulu pas PBAK dibahas... '
        'tapi jangan percaya 100% ya, hehe.',
    'Kayaknya {L} deh. Kemarin sempat dibahas di tongkrongan. Semoga bener!',
    'Feeling Akang/Teteh sih {L}. Yakin nggak yakin, hehe.',
  ];

  static const paused = 'Game dijeda';
  static const pausedDesc = 'Soal disembunyikan selama aplikasi tidak aktif.';
  static const resume = 'Lanjut Main';

  static const exitTitle = 'Keluar dari permainan?';
  static const exitBody =
      'Kalau keluar, permainan ini hangus dan tidak tercatat.';
  static const exitStay = 'Lanjut main';
  static const exitLeave = 'Keluar';

  static const resultTitle = 'Hasil Kamu';
  static const resultYouAre = 'Kamu ternyata';
  static const resultCorrect = 'Benar';
  static const resultWrong = 'Salah';
  static const resultTimeout = 'Waktu habis';
  static const resultTotalTime = 'Total waktu';
  static const resultLifelines = 'Bantuan dipakai';
  static const seeReview = 'Lihat Pembahasan';
  static const shareResult = 'Bagikan Hasil';
  static const playAgain = 'Main Lagi';
  static const backHome = 'Beranda';

  static const reviewTitle = 'Pembahasan';
  static const yourAnswer = 'Jawabanmu';
  static const rightAnswer = 'Jawaban benar';
  static const noAnswer = 'Tidak menjawab';
  static const explanation = 'Penjelasan';

  static const errorTitle = 'Waduh, ada masalah';
  static const errorInsufficient =
      'Bank soal belum cukup untuk membuat satu sesi permainan.';
  static const loadingQuestions = 'Memuat soal…';
  static const noSession = 'Belum ada hasil permainan.';
}
