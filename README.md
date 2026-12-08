# Kuin — Kuis Seberapa UIN Kamu 🎓

**Kuin** adalah aplikasi kuis interaktif berbasis **Flutter** yang menguji seberapa paham kamu tentang dunia kampus UIN, mulai dari sejarah, istilah akademik, budaya ormawa, hingga drama KRS & munaqasyah.

---

## 🎨 Fitur Utama & Layar Aplikasi

1. **Layar Utama (Home)**:
   - Profile Pill (Nama & IPK Terbaik).
   - Strip preview 3 Stage (Maba, Aktif, Abadi).
   - Navigasi utama: Play, Leaderboard, dan Setting.
2. **Setting**:
   - Pengaturan Nama Pemain.
   - Pilihan Tema Tampilan (Terang / Gelap).
   - Toggle Efek Suara, Musik Latar, dan Getar.
   - Fitur Reset Progres.
3. **Leaderboard**:
   - Peringkat 10 besar mahasiswa terbaik.
   - Highlight posisi & IPK pemain saat ini.
4. **Alur Kuis & Gameplay**:
   - **Stage 1 (Maba)**: 10 soal, 20 detik/soal, 2 SKS.
   - **Stage 2 (Mahasiswa Aktif)**: 10 soal, 15 detik/soal, 3 SKS.
   - **Stage 3 (Mahasiswa Abadi)**: 10 soal, 10 detik/soal, 4 SKS.
   - Timer countdown real-time (berwarna merah urgen saat $\le$ 4s).
   - Feedback langsung (benar/salah beserta penjelasan lengkap).
5. **Hasil & Evaluasi**:
   - Transkrip Nilai per Stage (Huruf & Mutu SKS).
   - Penghitungan **IPK Kumulatif** & Stempel Predikat (*Cumlaude*, *Sangat Memuaskan*, *Memuaskan*).
   - Kepribadian Mahasiswa UIN berdasarkan IPK.
   - **Kartu Hasil Studi (KHS)** resmi yang dapat dilihat kapan saja.

---

## 💻 Panduan Menjalankan & Preview Aplikasi

### 1. Preview Lewat Browser (Flutter Web) 🌐

#### A. Lewat GUI Android Studio
1. Pilih target device **`Chrome (web)`** pada dropdown device di bar bagian atas Android Studio.
2. Klik tombol hijau **Run / Play (▶️)** atau tekan `Shift + F10`.
3. Jendela Google Chrome akan otomatis terbuka menampilkan aplikasi.

#### B. Lewat Terminal / Command Line
1. Buka tab **Terminal** di Android Studio.
2. Jalankan perintah:
   ```bash
   flutter run -d chrome
   ```
3. Tekan `q` di terminal untuk menghentikan preview.

---

### 2. Preview Langsung di HP via USB (Android Device) 📱

#### A. Persiapan Perangkat HP
1. Buka **Pengaturan (Settings)** di HP Android > **Tentang Ponsel (About Phone)**.
2. Ketuk **Nomor Bentukan (Build Number)** sebanyak 7 kali hingga opsi pengembang aktif.
3. Buka **Pengaturan** > **Opsi Pengembang (Developer Options)** > Aktifkan **Debugging USB (USB Debugging)**.
4. Hubungkan HP ke PC/Laptop menggunakan kabel USB dan pilih **Izinkan (Allow)** pada pop-up di HP.

#### B. Jalankan Aplikasi
1. Di Android Studio, pilih nama HP kamu dari dropdown target device.
2. Klik tombol hijau **Run / Play (▶️)**.
3. Atau lewat terminal dengan perintah:
   ```bash
   flutter run
   ```
