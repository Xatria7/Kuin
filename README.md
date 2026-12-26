# Kuin — Kuis Seberapa UIN Kamu 🎓

Game kuis Flutter bergaya *Who Wants to Be a Millionaire* tentang **UIN Sunan Gunung Djati Bandung**.
Jawab 15 soal (makin sulit, makin besar nilainya), dapatkan skor 0–100% dan julukan lucu.

Dokumen acuan: [PRD.md](PRD.md) · [design.md](design.md) · [AGENTS.md](AGENTS.md)

## Status: M2 — Rasa Millionaire (Animasi & Audio)

Sudah jalan:
- Main Solo 15 level (5 mudah 4% · 5 sedang 6% · 5 sulit 10%), timer 30 detik, intro 3-2-1
- Pilih jawaban → **Jawaban Final!** → jeda dramatis 2 detik (musik duck 30%, glow pulse) → ungkap
- Animasi panggung: dual spotlight bergerak + pola islami tipis, stagger opsi, efek benar (kilau + `+X%`), salah (shake + jawaban benar berkedip 2×), 50:50 pudar/menyusut, konfeti hasil (≥ 80%), serta dukungan `disableAnimations`
- Audio: BGM menu & game + SFX (lock, benar, salah, detak 5 dtk, bantuan, dering telepon, hasil 100%) + pengaturan volume musik & SFX
- Bantuan **50:50** dan **Telepon Dosen/Senior** (masing-masing 1× per sesi)
- Auto-jeda, audio pause, & soal di-blur saat aplikasi ke background
- Layar Hasil (persentase + julukan) dan Pembahasan
- Tema **Terang (default)** dan **Gelap**
- Bank soal 31 soal di `assets/data/questions.json` (semua masih `verified: false`)

Belum (milestone berikutnya): persistensi lokal (`sqflite` & `shared_preferences`), profil, riwayat/statistik, leaderboard, achievement, Tantang Teman, bagikan hasil.

## Perintah

```bash
flutter pub get
flutter run                          # emulator / HP
flutter run -d chrome                # preview browser
dart format .
flutter analyze                      # harus 0 issue
flutter test
dart run tool/validate_questions.dart
```

## Catatan
- Aplikasi **offline penuh**; tidak ada backend.
- Selama prototype, `GameConfig.requireVerifiedQuestions = false`. Set `true` setelah soal diverifikasi.
- Font Cinzel/Poppins belum dibundel; sementara memakai font sistem.
