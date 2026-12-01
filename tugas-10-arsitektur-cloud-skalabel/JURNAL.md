# Jurnal Proses — Tugas 10

## Setup Nginx & multi-instance
Pada tahap awal sempat terjadi error saat menjalankan `docker compose up` karena terminal masih berada di folder root repository. Selain itu, terdapat kesalahan tanda kutip pada `self.send_header` di `app/app.py`. Setelah konfigurasi diperbaiki, Nginx menggunakan blok `upstream app_backend` yang berisi `app1:8000`, `app2:8000`, dan `app3:8000`. Docker Compose menggunakan nama service sebagai hostname dalam jaringan internal Docker. Nginx menerima request melalui port 8080 pada host dan meneruskannya ke salah satu instance aplikasi pada port 8000.

Hasil `docker compose ps` menunjukkan ketiga instance aplikasi dan Nginx berstatus Up. Pengujian dengan enam request berturut-turut menggunakan `curl.exe` menghasilkan urutan app1, app2, app3, app1, app2, app3. Hasil tersebut menunjukkan bahwa mekanisme round-robin berjalan.

Bukti: [Setup Nginx dan round-robin](bukti/setup_nginx_round_robin.png).

Catatan pemeriksaan repository: ditemukan kesalahan pada deklarasi `body` di `app/app.py` (`body:` seharusnya `body =`). Perbaikan diperlukan agar versi yang tersimpan di repository dapat dijalankan ulang. Hasil pengujian terdahulu berasal dari screenshot kelompok.

## Hasil Load Test Horizontal (3 instance)
Pengujian menggunakan `load_test.py` dilakukan dengan 300 request dan concurrency 30 melalui Nginx di `http://localhost:8080/`.

| Instance | Jumlah request | Persentase |
|---|---:|---:|
| app1 | 100 | 33,33% |
| app2 | 100 | 33,33% |
| app3 | 100 | 33,33% |
| Total | 300 | 100% |

Seluruh request berhasil ditangani tanpa error dengan waktu total eksekusi 0,82 detik. Distribusi yang merata menunjukkan bahwa request tidak hanya ditangani oleh satu instance aplikasi.

Bukti: [Load test horizontal](bukti/Screenshot%202026-12-01%20132803.png).

## Hasil Setelah Scale-up (4 instance)
Kapasitas aplikasi ditambah secara manual dengan menambahkan service `app4` pada `docker-compose.yml` dan `server app4:8000;` pada blok upstream Nginx. Setelah menjalankan kembali Docker Compose, empat instance aplikasi dan satu container Nginx berstatus Up.

Bukti: [Build empat instance](bukti/Screenshot%202026-12-01%20133049.png) dan [Status lima container](bukti/Screenshot%202026-12-01%20133515.png).

Pengujian distribusi menggunakan 300 request dan concurrency 30 perlu dilengkapi karena screenshot yang tersedia belum memuat output load test empat instance.

| Instance | Jumlah request |
|---|---:|
| app1 | Belum tercatat |
| app2 | Belum tercatat |
| app3 | Belum tercatat |
| app4 | Belum tercatat |
| Error | Belum tercatat |
| Waktu total | Belum tercatat |

Secara teori, round-robin dengan empat backend yang sehat akan membagi beban mendekati 25% per instance. Angka tersebut merupakan perkiraan, bukan hasil pengujian.

## Hasil Vertical Scaling (1 instance besar)
Pada skenario vertical scaling, pengujian dilakukan dengan satu instance bernama `app-vertical`. Beban pengujian tetap menggunakan 300 request dengan concurrency 30.

| Parameter | Horizontal (3 instance) | Vertical (1 instance) |
|---|---:|---:|
| Jumlah request | 300 | 300 |
| Request per instance | 100 | 300 |
| Waktu total eksekusi | 0,82 detik | 0,83 detik |
| Error | 0 | 0 |

Selisih waktu total eksekusi hanya 0,01 detik. Kedua skenario memiliki hasil yang hampir sama karena aplikasi menggunakan `ThreadingHTTPServer` dan `time.sleep(0.05)` untuk menyimulasikan beban. Operasi tersebut bukan beban komputasi CPU yang berat, sehingga hasil ini belum cukup untuk membuktikan bahwa horizontal scaling lebih cepat daripada vertical scaling. Horizontal scaling memiliki kelebihan berupa pembagian beban dan redundansi backend, sedangkan vertical scaling bergantung pada satu instance. Nginx sendiri tetap merupakan titik kegagalan tunggal pada simulasi ini.

Waktu di atas merupakan durasi total load test, bukan latensi rata-rata per request. Batas CPU/RAM skenario vertical tidak terlihat pada screenshot output yang tersedia; konfirmasikan dari perintah atau bukti konfigurasi kelompok.

Bukti: [Load test vertical](bukti/Screenshot%202026-12-01%20133824.png).

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 1 Des 2026 | Gemini | Bagaimana cara kerja os.environ.get dan pengembalian response bytes di app/app.py serta konfigurasi upstream di nginx/nginx.conf? | AI menjelaskan bahwa BaseHTTPRequestHandler membutuhkan data bytes (.encode("utf-8")) dan Docker Compose memakai nama service (app1–app3) sebagai hostname DNS internal pada blok upstream Nginx. | Saya mengimplementasikan pengambilan INSTANCE_ID dan format respons di app/app.py, mengatur upstream app_backend di nginx/nginx.conf, lalu memverifikasinya langsung dengan docker compose ps dan curl.exe. |
| ... | ... | ... | ... | ... |
| ... | ... | ... | ... | ... |
