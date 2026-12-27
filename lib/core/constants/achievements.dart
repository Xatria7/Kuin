import '../../data/models/achievement.dart';

const Map<AchievementId, Achievement> allAchievements = {
  AchievementId.firstGame: Achievement(
    id: AchievementId.firstGame,
    title: 'Selamat Datang, Maba!',
    description: 'Menyelesaikan sesi permainan pertama.',
    iconName: 'school',
  ),
  AchievementId.uinSejati: Achievement(
    id: AchievementId.uinSejati,
    title: 'UIN Sejati',
    description: 'Mencapai skor sempurna 100%.',
    iconName: 'emoji_events',
  ),
  AchievementId.noLifeline: Achievement(
    id: AchievementId.noLifeline,
    title: 'Mandiri Sejak Dini',
    description: 'Mencapai skor ≥ 80% tanpa menggunakan bantuan.',
    iconName: 'psychology',
  ),
  AchievementId.speedster: Achievement(
    id: AchievementId.speedster,
    title: 'Kilat Cibiru',
    description:
        'Menjawab benar dalam < 5 detik sebanyak 5× dalam satu sesi.',
    iconName: 'bolt',
  ),
  AchievementId.perfectHard: Achievement(
    id: AchievementId.perfectHard,
    title: 'Lulus Cumlaude',
    description: 'Menjawab benar seluruh soal sulit (level 11–15).',
    iconName: 'workspace_premium',
  ),
  AchievementId.islamic: Achievement(
    id: AchievementId.islamic,
    title: 'Anak Masjid Ikomah',
    description: 'Menjawab 10 soal kategori Keislaman dengan benar.',
    iconName: 'mosque',
  ),
  AchievementId.sundanese: Achievement(
    id: AchievementId.sundanese,
    title: 'Urang Bandung Asli',
    description: 'Menjawab 10 soal kategori Budaya Sunda dengan benar.',
    iconName: 'nature_people',
  ),
  AchievementId.historian: Achievement(
    id: AchievementId.historian,
    title: 'Sejarawan Kampus',
    description: 'Menjawab 10 soal kategori Sejarah dengan benar.',
    iconName: 'menu_book',
  ),
  AchievementId.loyal: Achievement(
    id: AchievementId.loyal,
    title: 'Mahasiswa Abadi',
    description: 'Menyelesaikan 20 sesi permainan.',
    iconName: 'auto_stories',
  ),
  AchievementId.duelWin: Achievement(
    id: AchievementId.duelWin,
    title: 'Juara Tongkrongan',
    description: 'Memenangkan sesi di mode Tantang Teman.',
    iconName: 'sports_kabaddi',
  ),
};
