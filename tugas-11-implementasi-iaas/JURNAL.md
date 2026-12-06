# Jurnal Proses — Tugas 11

## Pemilihan skenario otomasi

- **Skenario dipilih:** Backup Otomatis Terjadwal.
- **Alasan:** Backup otomatis membantu perusahaan FoodGo mengurangi risiko kehilangan data tanpa harus melakukan pencadangan secara manual. Sistem menggunakan Cron untuk menjadwalkan backup setiap satu menit dan Rsync untuk menyalin data. Sistem juga menerapkan retensi maksimal lima folder backup untuk menghemat penyimpanan.


## Kendala saat build/run
| Kendala | Solusi |
|---|---|
| Perbedaan format line ending Windows (CRLF) dan Linux (LF). | Menggunakan perintah `sed` pada Dockerfile untuk menghilangkan karakter carriage return. |


## Bukti otomasi berjalan

### Penjelasan bagian provision.sh

| Bagian | Fungsi |
|---|---|
| `set -euo pipefail` | Membantu mendeteksi kesalahan saat script dijalankan. |
| Deklarasi variabel | Menentukan direktori sumber, backup, log, dan batas retensi. |
| `log()` | Mencatat aktivitas sistem beserta timestamp. |
| `mkdir -p` | Membuat direktori sumber dan tujuan backup. |
| Pembuatan data contoh | Menyiapkan file `laporan.txt` dan `menu.csv`. |
| Pembuatan `backup.sh` | Menyiapkan script yang menjalankan proses backup. |
| `rsync -a` | Menyalin data dengan mempertahankan struktur dan atribut file. |
| Timestamp | Membedakan folder berdasarkan waktu backup. |
| `KEEP=5` | Menentukan batas jumlah backup yang dipertahankan. |
| `chmod +x` | Memberikan izin eksekusi pada script backup. |
| Konfigurasi Cron | Menjadwalkan backup setiap satu menit. |
| `cron` | Mengaktifkan daemon Cron. |
| `/usr/local/bin/backup.sh` | Menjalankan backup pertama saat startup. |
| `tail -F` | Menjaga container tetap berjalan dan menampilkan log secara langsung. |

### Ringkasan hasil pengujian

| No. | Pengujian | Hasil |
|---|---|---|
| 1 | Build Docker image | Berhasil |
| 2 | Provisioning container | Berhasil |
| 3 | Backup otomatis terjadwal | Berhasil |
| 4 | Backup setelah penambahan data baru | Berhasil |
| 5 | Retensi lima folder backup | Berhasil |
| 6 | Penyalinan file log | Berhasil |
| 7 | Pemeriksaan isi backup | Berhasil |
| 8 | Pencatatan aktivitas backup | Berhasil |
| 9 | Pemeriksaan status container | Berhasil |
| 10 | Perbandingan kernel Docker dan WSL2 | Versi kernel sama |
| 11 | Pengujian penghapusan konfigurasi Cron | Berhasil |
| 12 | Verifikasi konfigurasi Cron | Berhasil |

Seluruh bukti pengujian tersedia pada folder [bukti/](./bukti/).

### Pengujian penghapusan baris kode

Pengujian dilakukan dengan menonaktifkan sementara bagian konfigurasi jadwal Cron pada `provision.sh`, termasuk perintah pengaturan permission dan pencatatan log terkait.

Tujuannya adalah mengetahui dampak penghapusan konfigurasi tersebut terhadap backup otomatis.

| Parameter | Sebelum | Sesudah |
|---|---|---|
| Waktu (UTC) | 17:10:50 | 17:12:06 |
| Jumlah backup | 1 | 1 |
| Nama folder | backup-20261206-171038 | backup-20261206-171038 |

Setelah pengamatan selama 76 detik, tidak terdapat folder backup baru. Pemeriksaan direktori `/etc/cron.d/` juga menunjukkan bahwa file konfigurasi `backup-job` tidak tersedia.

**Kesimpulan:** tanpa konfigurasi jadwal Cron, backup pertama tetap berjalan saat startup, tetapi backup berikutnya tidak berjalan secara otomatis. Hal ini menunjukkan bahwa konfigurasi penjadwalan merupakan bagian penting dalam sistem backup otomatis.

![Pengujian tanpa Cron](bukti/11_pengujian_tanpa_cron.png.png)

![Verifikasi Cron](bukti/12_verifikasi_cron_nonaktif.png)
## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 7 Des 2026 | Gemini | Bagaimana poin-poin utama untuk membedakan IaaS vs PaaS/SaaS, perbedaan Docker container vs VM sungguhan, serta estimasi biaya AWS EC2 t2.micro/t3.micro jika keluar dari Free Tier? | AI menjelaskan pembagian tanggung jawab di IaaS (OS hingga skrip dikelola pengguna), konsep berbagi kernel pada container dibanding kernel terpisah pada VM, serta kisaran tarif On-Demand AWS EC2 t2.micro/t3.micro di us-east-1 dan ap-southeast-1 di luar biaya EBS/IPv4. | Saya menyesuaikan kerangka tersebut dengan skenario backup otomatis (cron + rsync) di provision.sh, mencocokkan bukti kernel container vs host dari folder bukti/, lalu menulis ulang seluruh analisis di README.md dengan bahasa sendiri. |
| ... | ... | ... | ... | ... |
