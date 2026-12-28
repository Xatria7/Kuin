# Kuin — Kuis Seberapa UIN Kamu 🎓

Game kuis Flutter bergaya *Who Wants to Be a Millionaire* tentang **UIN Sunan Gunung Djati Bandung**.
Jawab 15 soal (makin sulit, makin besar nilainya), dapatkan skor 0–100% dan julukan lucu.

Dokumen acuan: [PRD.md](PRD.md) · [design.md](design.md) · [AGENTS.md](AGENTS.md)

## Status: M4 — Fitur Lengkap (Persiapan Konten & QA / M5)

Sudah jalan:
- **Splash**, **Buat/Pilih/Edit/Hapus Profil** (8 avatar lokal), dan **Onboarding / Cara Main** (4 slide)
- **Main Solo** 15 level (5 mudah 4% · 5 sedang 6% · 5 sulit 10%), timer 30 detik, intro 3-2-1, prioritas soal belum dilihat (`SEEN_QUESTIONS`)
- Pilih jawaban → **Jawaban Final!** → jeda dramatis 2 detik (musik duck 30%, glow pulse) → ungkap
- Animasi panggung: dual spotlight bergerak + pola islami tipis, stagger opsi, efek benar/salah, 50:50 pudar/menyusut, konfeti hasil (≥ 80%), serta dukungan `disableAnimations`
- Audio: BGM menu & game + SFX (lock, benar, salah, detak 5 dtk, bantuan, dering telepon, hasil 100%) + pengaturan volume tersimpan via `shared_preferences`
- Bantuan **50:50** dan **Telepon Dosen/Senior** (masing-masing 1× per sesi)
- Auto-jeda, audio pause, & soal di-blur saat aplikasi ke background
- **Layar Hasil** (persentase + julukan + banner lencana baru terbuka), **Pembahasan**, dan **Bagikan Hasil** (kartu gambar lokal)
- **Leaderboard Lokal** (Top 10 solo, filter Semua / Profil saya; hasil duel dikecualikan)
- **Riwayat & Statistik** (total main, skor tertinggi, rata-rata skor/waktu, grafik akurasi per kategori)
- **Galeri Lencana / Achievement** (evaluasi & unlock otomatis, termasuk perbaikan syarat `duel_win`)
- **Tantang Teman** (2 pemain, 1 HP, seed sama, layar serah terima & perbandingan)
- **Pengaturan & Tentang** (audio, tema Terang/Gelap persisten, kelola profil, reset data 2 langkah, kredit & lisensi)
- Bank soal 31 soal di `assets/data/questions.json` (semua masih `verified: false`)

Belum (tahap M5 — Konten & Rilis):
- Penambahan & verifikasi bank soal menuju target 150 soal (`verified: true`), lalu ubah `GameConfig.requireVerifiedQuestions = true`
- Bundel font **Cinzel** dan **Poppins** di `assets/fonts/` (sementara memakai font sistem)
- Konversi audio `.wav` ke `.ogg` ≤ 128 kbps bila diperlukan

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
