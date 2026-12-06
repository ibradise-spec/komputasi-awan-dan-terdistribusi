# Tugas 11 (Pekan 11) — Implementasi IaaS

**Materi terkait:** Infrastructure as a Service (IaaS).

## Studi Kasus

Sebuah perusahaan butuh **server Linux kustom** untuk menjalankan script otomasi internal (mis. backup rutin, pembersihan log, health check) dengan **biaya minimal**.

## Kenapa Docker, Bukan AWS/Azure Free Tier?

Materi IaaS biasanya diajarkan dengan provisioning VM sungguhan di AWS EC2/Azure Free Tier. Di kelas ini, kita **sengaja mengganti dengan Docker container** sebagai simulasi VM, supaya:
- Tidak ada risiko tidak sengaja kena biaya (VM cloud tetap bisa menagih walau "free tier" jika lupa dimatikan, kena data transfer, dsb).
- Tidak perlu kartu kredit/verifikasi identitas untuk daftar akun cloud.
- Semua bisa dikerjakan offline di laptop, kapan saja, tanpa kuota internet besar.

**Konsekuensi yang harus kalian sadari dan analisis** (bagian penting dari penilaian tugas ini): container Docker **bukan virtualisasi penuh** seperti VM sungguhan — container berbagi kernel dengan host, sedangkan VM (baik on-premise via VirtualBox maupun di cloud) punya kernel sendiri yang terisolasi penuh lewat hypervisor. Ini akan kalian bahas di bagian analisis.

## Tugas Kelompok

1. Buat `Dockerfile` yang mensimulasikan "VM Linux kustom" — mulai dari base image OS penuh (bukan `-slim`/`-alpine`), lalu install tools yang dibutuhkan skrip otomasi kalian (mis. `cron`, `rsync`, `curl`).
2. Tulis `provision.sh` — script Bash otomasi **perusahaan** yang benar-benar berguna, pilih salah satu skenario (atau buat versi kalian sendiri, jelaskan di README):
   - **Backup otomatis**: mem-backup sebuah folder ke folder lain terjadwal (pakai `cron`).
   - **Log rotation & cleanup**: menghapus/mengompres log lebih dari N hari.
   - **Health check**: mengecek periodik apakah sebuah service (mis. port tertentu) masih hidup, dan mencatat ke file log jika mati.
3. `Dockerfile` harus meng-copy `provision.sh` ke dalam image dan menjalankannya sebagai bagian dari startup container (simulasi: begitu "VM" menyala, otomasi langsung aktif — seperti *user data script* di EC2).
4. Buktikan otomasi benar-benar berjalan di dalam container (mis. tunjukkan file backup baru muncul, atau log rotation terjadi, atau health check mendeteksi service mati) — screenshot/log di `bukti/`.

## Cara Menjalankan

```bash
docker build -t foodgo-custom-vm .
docker run --rm -it foodgo-custom-vm
```

## Analisis yang Wajib Ditulis di `README.md`

Ringkasan Skenario Implementasi

Pada tugas ini kami simulasikan VM Linux kustom berbasis ubuntu:22.04 dengan menginstal paket cron, rsync, dan curl di Dockerfile, serta menjalankan provision.sh sebagai entrypoint saat container hidup . Skenario otomasi yang dipilih adalah Backup Otomatis Terjadwal dengan Retensi 5 Backup Terakhir

1. Jelaskan mengapa skenario ini termasuk **IaaS** (bukan PaaS/SaaS) — kaitkan dengan siapa yang bertanggung jawab mengelola apa (OS, runtime, aplikasi) di model IaaS.

Skenario ini termasuk model Infrastructure as a Service (IaaS) karena yang disediakan hanyalah lingkungan infrastruktur komputasi dasar, sementara seluruh konfigurasi sistem operasi hingga skrip otomasi di dalamnya dikelola sendiri.

Pembagian tanggung jawab dalam model IaaS pada skenario ini adalah sebagai berikut:

Tanggung jawab Penyedia Cloud / Host: Mengelola perangkat keras fisik (CPU, RAM, penyimpanan), jaringan dasar, dan lapisan virtualisasi untuk menjalankan VM atau container.
Tanggung jawab Pengguna : Memilih image OS ubuntu:22.04, memperbarui repositori dan menginstal paket OS , mengatur izin eksekusi file (chmod +x), membuat folder sistem /data/penting, /data/backup, menulis jadwal /etc/cron.d/backup-job, menyalakan daemon cron, serta menjalankan skrip backup.sh dan memantau log-nya.

Model ini jelas berbeda dari PaaS maupun SaaS. Pada PaaS, sistem operasi, package manager, dan daemon sistem seperti cron atau direktori root sudah dikelola penyedia—pengembang cukup mengunggah kode aplikasi tanpa perlu memodifikasi konfigurasi level OS. Sedangkan pada SaaS, pengguna hanya memakai aplikasi siap pakai lewat antarmuka pengguna tanpa akses ke terminal, OS, maupun infrastruktur sama sekali

2. Jelaskan **perbedaan Docker container vs VM sungguhan** (isolasi kernel, overhead, use case mana yang lebih cocok untuk container vs VM) — dan kapan simulasi Docker ini **tidak cukup** merepresentasikan IaaS asli (mis. jika perusahaan butuh kernel Linux custom atau OS berbeda dari host).

VM sungguhan berjalan di atas hypervisor dan punya kernel OS sendiri yang terpisah total dari komputer host. Sebaliknya, Docker container berbagi kernel yang sama dengan host dan hanya memisahkan ruang prosesnya saja. Hal ini kelihatan langsung di bukti 10_kernel_container_vs_host.png, di mana perintah docker exec vm uname -r di dalam container dan wsl uname -r di host sama-sama memunculkan kernel 6.6.114.1-microsoft-standard-WSL2. Karena tidak perlu menyalakan satu OS penuh beserta kernelnya, container jadi jauh lebih ringan dan cepat menyala dibanding VM. Container paling pas dipakai untuk menjalankan aplikasi web atau tugas otomasi ringan yang butuh cepat jalan, sedangkan VM lebih cocok kalau kita butuh isolasi keamanan yang ketat atau butuh OS yang benar-benar terpisah.

Karena sifatnya yang berbagi kernel itulah, simulasi Docker ini belum bisa menggantikan IaaS asli kalau perusahaan punya kebutuhan khusus di level sistem. Misalnya saat perusahaan perlu mengubah konfigurasi kernel atau memakai kernel Linux kustom, menjalankan sistem operasi yang berbeda dari host seperti server Windows di atas host Linux, atau menjalankan layanan sistem penuh seperti systemd serta pengaturan jaringan dan partisi disk di level hypervisor.

3. Estimasi kasar: jika ini benar-benar di-deploy ke VM cloud (mis. AWS EC2 t2.micro Free Tier), instance seperti apa yang dibutuhkan dan berapa biayanya jika keluar dari batas free tier?

Karena skrip backup dengan cron dan rsync di tugas ini hanya menyalin file kecil secara berkala, beban servernya sangat ringan. Kalau dipindahkan ke cloud seperti AWS EC2 dengan OS Ubuntu 22.04 LTS, kita cukup memakai instance kecil seperti t2.micro (1 vCPU, 1 GiB RAM) atau t3.micro (2 vCPU, 1 GiB RAM) dengan penyimpanan disk EBS sekitar 8–20 GB. Selama masih masuk kuota AWS Free Tier (gratis 750 jam per bulan di 12 bulan pertama untuk akun baru), biaya komputasinya $0 per bulan.

Kalau kuota Free Tier sudah habis dan VM menyala terus 24 jam selama sebulan (720 jam) dengan harga On-Demand Linux, perkiraan biaya sewanya di region US East (us-east-1) sekitar $8,35/bulan untuk t2.micro ($0,0116/jam) atau $7,49/bulan untuk t3.micro ($0,0104/jam). Kalau memilih region yang lebih dekat seperti Singapura (ap-southeast-1), biayanya sekitar $10,51/bulan untuk t2.micro ($0,0146/jam) atau $9,50/bulan untuk t3.micro ($0,0132/jam). Di luar biaya jam sewa instance itu, di cloud nyata tetap ada biaya tambahan terpisah untuk kapasitas disk EBS (tempat menyimpan OS dan hasil backup), pemakaian IPv4 publik jika diaktifkan, serta biaya transfer data keluar kalau file backup dikirim ke luar region atau internet.

## Struktur Submission

```
tugas-11-implementasi-iaas/
├── README.md      # Analisis IaaS + perbedaan Docker vs VM
├── JURNAL.md
├── Dockerfile
├── provision.sh
└── bukti/          # Bukti otomasi berjalan (log, screenshot)
```

## Rubrik Penilaian (Tugas 11)

| Komponen | Bobot | Kriteria |
|---|---|---|
| `Dockerfile` valid & ter-build | 20% | Image berhasil dibangun dari base OS penuh |
| Script otomasi benar-benar berfungsi | 35% | Bukti nyata (log/screenshot) otomasi berjalan sesuai skenario dipilih |
| Analisis IaaS & keterbatasan simulasi Docker | 30% | Paham perbedaan container vs VM, bukan sekadar definisi |
| Proses & kontribusi kelompok | 15% | `JURNAL.md`, commit history |

## Batasan Penggunaan AI (Level 2)

Kebijakan **Level 2 (AI Assisted Idea Generation & Structuring)** berlaku — lihat [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Boleh bertanya opsi skenario otomasi apa saja yang umum dipakai; **tidak boleh** meminta AI menuliskan isi `provision.sh` atau `Dockerfile` secara lengkap. Catat pemakaian AI di "Log Penggunaan AI" pada `JURNAL.md`.

- `JURNAL.md` wajib menjelaskan fungsi tiap bagian `provision.sh` yang kalian tulis, termasuk apa yang terjadi jika salah satu baris dihapus (coba sendiri dan catat hasilnya).
