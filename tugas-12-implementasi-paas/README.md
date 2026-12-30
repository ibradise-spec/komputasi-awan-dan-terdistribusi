# Tugas 12 (Pekan 12) — Implementasi PaaS

**Materi terkait:** Platform as a Service (PaaS).

## Studi Kasus

Pengembang FoodGo ingin fokus menulis **kode aplikasi Python** tanpa mau mengurus sistem operasi server, *patching* keamanan, atau konfigurasi web server — inilah nilai jual utama PaaS dibanding IaaS (Tugas 11).

## Catatan Biaya (Baca Sebelum Mulai)

Berbeda dari tugas lain di repo ini, tugas ini **memang perlu mendaftar akun** di penyedia PaaS — tapi tetap **gratis, tanpa tagihan**, selama kalian pakai tingkatan *free tier* dan tidak memasukkan data kartu pembayaran ke fitur berbayar. Rekomendasi platform yang **tidak meminta kartu kredit sama sekali** untuk tier gratis:

- **[Render](https://render.com/)** — free tier "Web Service", cukup daftar pakai akun GitHub, tidak perlu kartu kredit.
- **[PythonAnywhere](https://www.pythonanywhere.com/)** — free tier "Beginner", tidak perlu kartu kredit.

Jika kelompok kalian ingin coba platform lain (Railway, Fly.io, dll.) yang mungkin meminta verifikasi kartu, itu **pilihan opsional dan risiko kalian sendiri** — pastikan paham batas *free tier*-nya dan set budget alert, jangan sampai tertagih. Dosen **tidak mewajibkan** platform yang meminta kartu kredit.

## Tugas Kelompok

1. Gunakan skeleton aplikasi web sederhana di `app/app.py` (Flask) — lengkapi TODO agar aplikasi menampilkan info dasar (mis. nama kelompok, waktu server, dan endpoint `/health`).
2. **Uji lokal dulu** sebelum deploy:
   ```bash
   cd app
   python3 -m venv venv && source venv/bin/activate
   pip install -r requirements.txt
   python3 app.py
   # buka http://localhost:5000
   ```
3. Deploy ke platform PaaS pilihan kalian (ikuti tutorial resmi platform tsb — umumnya: hubungkan repo GitHub kalian, platform otomatis build & jalankan tanpa kalian mengatur OS/web server).
4. Catat **link aplikasi yang aktif** (URL publik) di `README.md`.
   
**Jawaban:**

   **Kelompok FoodGo:** Ibrahimovich Paradise, Ical Helmizar Tambunan, Calvin Imanuel Lado
   
   **Platform:** PythonAnywhere (free tier "Beginner")

   | URL | Fungsi |
   |---|---|
   | https://paradise.pythonanywhere.com | Info layanan, nama kelompok, dan waktu server (UTC) |
   | https://paradise.pythonanywhere.com/health | Status kesehatan aplikasi |
   
5. Tulis analisis: apa saja yang **tidak perlu kalian urus sendiri** dibanding jika ini dideploy manual sebagai IaaS di Tugas 11 (mis. OS patching, instalasi web server, konfigurasi port, TLS/HTTPS otomatis).

 **Jawaban:**
 
   Dibanding deploy manual di IaaS (Tugas 11), di PythonAnywhere kami tidak perlu:
   
   - Memasang dan melakukan patching OS.
   - Memasang dan mengatur web server serta application server. Kami hanya mengedit file WSGI.
   - Mengatur port dan firewall.
   - Mengurus sertifikat TLS, karena HTTPS sudah tersedia di subdomain `*.pythonanywhere.com`.
   - Mengatur proses agar berjalan kembali setelah crash atau server reboot.

## Analisis yang Wajib Ditulis di `README.md`

1. Link aplikasi yang aktif + screenshot aplikasi diakses dari browser.

   **Jawaban:**

   | URL | Fungsi |
   |---|---|
   | https://paradise.pythonanywhere.com | Info layanan, nama kelompok, dan waktu server (UTC) |
   | https://paradise.pythonanywhere.com/health | Status kesehatan aplikasi |

   ![Halaman utama](bukti/PythonAnywhere_Web_Test.png)

   ![Endpoint health](bukti/PythonAnywhere_Web_Health_Test.png)

2. Tabel perbandingan **tanggung jawab kalian vs tanggung jawab platform** (kaitkan ke *Shared Responsibility* yang akan dibahas lebih dalam di Tugas 14).

   **Jawaban:**

   Pembanding IaaS adalah deploy manual di VM seperti pada Tugas 11.

   | Aspek | Jika manual di IaaS | Di PythonAnywhere (PaaS) |
   |---|---|---|
   | Hardware, jaringan fisik, virtualisasi | Penyedia cloud | Platform |
   | Instalasi dan patching OS | **Kelompok** | Platform |
   | Instalasi runtime Python | **Kelompok** | Platform menyediakan, **kami** memilih versi (3.13) |
   | Web server dan application server | **Kelompok** memasang dan mengatur (mis. Nginx + Gunicorn) | Platform. **Kami** hanya mengedit file WSGI |
   | Port dan firewall | **Kelompok** | Platform. `app.run()` dan variabel `PORT` tidak dipakai di sini |
   | Domain dan sertifikat TLS/HTTPS | **Kelompok** | Platform, lewat subdomain `*.pythonanywhere.com` |
   | Menjalankan ulang proses saat crash atau server reboot | **Kami** (mis. systemd) | Platform |
   | Virtualenv dan dependensi (`requirements.txt`) | **Kelompok** | **Kelompok** |
   | Kode aplikasi dan keamanannya | **Kelompok** | **Kelompok** |
   | Konfigurasi aplikasi (environment variable) | **Kelompok** | **Kelompok**, diset di file WSGI |
   | Update kode | **Kelompok** | **Kelompok**: `git pull` lalu **Reload** (tidak otomatis pada setup kami) |
   | Keamanan akun (password, 2FA) | **Kelompok** | **Kelompok** |
   | Memantau log dan memperbaiki error aplikasi | **Kelompok** | Platform menyediakan log, **Kelompok** yang membaca dan memperbaiki |
   | Menjaga aplikasi tetap aktif | **Kelompok** menjaga VM tetap hidup | **Kelompok** memperpanjang masa aktif web app gratis tiap bulan |

   Kesimpulannya, PaaS memindahkan urusan OS, web server, jaringan, dan TLS ke platform. Kami tetap bertanggung jawab atas kode, dependensi, konfigurasi, dan akun. Sebagai gantinya, kontrol kami atas server jauh lebih terbatas.

   
3. Apa yang terjadi jika aplikasi kalian butuh **library sistem operasi khusus** yang tidak didukung platform PaaS (mis. driver khusus) — jelaskan kapan justru IaaS/kontainer custom (Tugas 11) lebih tepat dibanding PaaS.

   **Jawaban:**

   Di PythonAnywhere kami tidak punya akses root (sudo), sehingga tidak bisa memasang paket sistem dengan apt-get, driver, atau modul kernel. Paket Python masih bisa dipasang dengan, tetapi jika paket tersebut membutuhkan library sistem yang tidak tersedia, instalasi atau saat dijalankan bisa gagal.

   Pilihan yang tersedia:

   - Mencari library pengganti yang murni Python atau menyediakan wheel siap pakai.
   - Meminta penyedia platform menambahkan library tersebut, tanpa jaminan dipenuhi.
   - Pindah ke kontainer custom: semua library sistem ditulis di Dockerfile, lalu dijalankan di layanan yang mendukung Docker.
   - Pindah ke IaaS: kami mengatur OS sendiri di VM.

   | Kebutuhan | Pilihan yang lebih tepat | Alasan |
   |---|---|---|
   | Aplikasi web Python biasa, seperti tugas ini | PaaS | Cepat, tanpa mengurus server |
   | Paket sistem tambahan (mis. library OCR) | Kontainer custom | Lingkungan bisa diatur dan direproduksi, host tetap diurus penyedia jika memakai layanan kontainer terkelola |
   | Driver perangkat keras, modul kernel, konfigurasi OS atau jaringan khusus | IaaS | Butuh akses root ke mesin, kontainer pun memakai kernel host |

   Konsekuensinya, di IaaS kami kembali harus mengurus patching, firewall, web server, dan TLS sendiri.

## Struktur Submission

```
tugas-12-implementasi-paas/
├── README.md      # Link aplikasi aktif + analisis
├── JURNAL.md       # Kendala saat deploy (error build, dsb)
├── app/
│   ├── app.py
│   └── requirements.txt
└── bukti/          # Screenshot aplikasi live + dashboard platform PaaS
```

## Rubrik Penilaian (Tugas 12)

| Komponen | Bobot | Kriteria |
|---|---|---|
| Aplikasi berhasil di-deploy & aktif | 40% | Link diakses dosen/asisten dan benar-benar berfungsi saat penilaian |
| Analisis tanggung jawab PaaS vs IaaS | 30% | Perbandingan konkret, bukan definisi umum |
| Bukti proses deploy | 15% | Screenshot dashboard platform, log build |
| Proses & kontribusi kelompok | 15% | `JURNAL.md`, commit history |

## Batasan Penggunaan AI (Level 2)

Kebijakan **Level 2 (AI Assisted Idea Generation & Structuring)** berlaku — lihat [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Boleh bertanya ke AI langkah umum deploy ke platform PaaS untuk orientasi awal; **tidak boleh** meminta AI menuliskan isi `# TODO` di `app/app.py` atau menuliskan analisis akhir tanggung jawab PaaS vs IaaS. Catat pemakaian AI di "Log Penggunaan AI" pada `JURNAL.md`.

- Karena hasil akhirnya adalah link publik yang bisa dicek langsung, dosen/asisten akan mengakses aplikasi kalian **secara langsung saat penilaian** — pastikan tetap aktif (tidak di-sleep karena tidak dipakai lama, atau kalian tahu cara membangunkannya) sampai jadwal penilaian selesai.
- `JURNAL.md` wajib mencatat langkah konfigurasi apa saja yang dilakukan di dashboard platform (bukan cuma "klik deploy") beserta screenshot tiap langkah penting di `bukti/`.
