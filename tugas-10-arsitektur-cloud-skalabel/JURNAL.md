# Jurnal Proses — Tugas 10

## Setup Nginx & multi-instance
Pada tahap awal terdapat kendala saat menjalankan Docker Compose karena terminal masih berada pada folder root repository. Selain itu, terdapat kesalahan penulisan kode pada `app/app.py`, yaitu penggunaan tanda titik dua pada deklarasi variabel `body` yang menyebabkan `UnboundLocalError` ketika aplikasi menerima request.

Perbaikan dilakukan dengan mengubah deklarasi variabel tersebut dan melakukan build ulang image Docker tanpa menggunakan cache. Konfigurasi Nginx menggunakan blok `upstream app_backend` yang berisi instance aplikasi dengan port 8000. Nginx menerima request melalui port 8080 dan meneruskannya kepada instance aplikasi yang tersedia.

Pengujian awal menggunakan enam request secara berurutan menunjukkan bahwa mekanisme round-robin berhasil berjalan pada tiga instance.
## Hasil Load Test Horizontal (3 instance)
Pengujian dilakukan menggunakan `load_test.py` dengan jumlah 300 request dan concurrency 30 melalui Nginx Load Balancer.

| Instance | Jumlah Request | Persentase |
|---|---:|---:|
| app1 | 100 | 33,33% |
| app2 | 100 | 33,33% |
| app3 | 100 | 33,33% |
| Total | 300 | 100% |

- Waktu total eksekusi: 0,82 detik.
- Jumlah request berhasil: 300.
- Jumlah request gagal: 0.

Hasil pengujian menunjukkan bahwa seluruh request berhasil didistribusikan secara merata kepada tiga instance aplikasi menggunakan mekanisme round-robin.

## Hasil Setelah Scale-up (4 instance)
Horizontal scaling dilakukan dengan menambahkan service `app4` pada `docker-compose.yml` dan blok upstream pada `nginx/nginx.conf`. Service `app4` juga ditambahkan pada bagian `depends_on` Nginx.

Setelah melakukan build ulang, keempat instance aplikasi dan Nginx berhasil berjalan. Pengujian menggunakan delapan request secara berurutan menunjukkan bahwa setiap instance memperoleh giliran untuk menangani request.

Pengujian dilanjutkan menggunakan 300 request dengan concurrency 30.

| Instance | Jumlah Request | Persentase |
|---|---:|---:|
| app1 | 75 | 25% |
| app2 | 75 | 25% |
| app3 | 75 | 25% |
| app4 | 75 | 25% |
| Total | 300 | 100% |

- Waktu total eksekusi: 2,13 detik.
- Jumlah request berhasil: 300.
- Jumlah request gagal: 0.

Penambahan instance berhasil mengurangi jumlah request yang ditangani masing-masing instance dari 100 menjadi 75 request. Hal ini menunjukkan bahwa penambahan instance dapat membagi beban aplikasi secara lebih merata.

## Hasil Vertical Scaling (1 instance besar)
Pengujian vertical scaling dilakukan dengan menghentikan seluruh container horizontal dan menjalankan satu container bernama `app-vertical` dengan batas resource sebesar 2 CPU dan 1 GiB RAM.

Container dijalankan menggunakan perintah berikut:

```bash
docker run -d --name app-vertical --cpus=2 --memory=1g -e INSTANCE_ID=app-vertical -e PORT=8000 -p 8080:8000 ticketgo-app
```

Konfigurasi resource diperiksa menggunakan `docker inspect` untuk memastikan bahwa batas CPU dan RAM telah diterapkan.

| Parameter | Hasil |
|---|---|
| Jumlah instance | 1 |
| Batas CPU | 2 CPU |
| Batas RAM | 1 GiB |
| Total request | 300 |
| Concurrency | 30 |
| Request berhasil | 300 |
| Request gagal | 0 |
| Waktu total eksekusi | 2,32 detik |

Seluruh request berhasil ditangani oleh satu instance tanpa mengalami kegagalan.

### Perbandingan Horizontal dan Vertical Scaling

| Parameter | Horizontal 3 Instance | Horizontal 4 Instance | Vertical Scaling |
|---|---:|---:|---:|
| Jumlah instance | 3 | 4 | 1 |
| Total request | 300 | 300 | 300 |
| Concurrency | 30 | 30 | 30 |
| Request per instance | 100 | 75 | 300 |
| Request gagal | 0 | 0 | 0 |
| Waktu total eksekusi | 0,82 detik | 2,13 detik | 2,32 detik |

Berdasarkan hasil pengujian, horizontal scaling berhasil membagi beban kepada beberapa instance, sedangkan vertical scaling memusatkan seluruh beban pada satu instance aplikasi.

Pengujian horizontal dengan empat instance memiliki waktu eksekusi yang sedikit lebih rendah dibandingkan pengujian vertical scaling pada perangkat yang sama. Namun, hasil tersebut belum cukup untuk menyimpulkan bahwa horizontal scaling selalu memiliki performa yang lebih baik.

Pengujian tiga instance dilakukan pada perangkat anggota kelompok yang berbeda. Selain itu, batas resource pada instance horizontal belum ditentukan secara eksplisit dan simulasi beban aplikasi menggunakan `time.sleep(0.05)`, sehingga tidak merepresentasikan beban komputasi CPU yang berat.

## Pengujian Kegagalan Salah Satu Instance

Pengujian dilakukan untuk mengetahui kemampuan Load Balancer dalam menangani request ketika salah satu instance aplikasi mengalami kegagalan.

Jumlah request pada `load_test.py` sementara diubah menjadi 600 request dengan concurrency 5 agar pengujian berlangsung lebih lama.

Pengujian dilakukan menggunakan dua terminal. Terminal pertama menjalankan load test, sedangkan terminal kedua digunakan untuk menghentikan instance `app3` secara paksa menggunakan perintah berikut:

```bash
docker compose kill app3
```

Hasil pengujian yang diperoleh adalah sebagai berikut.

| Instance | Jumlah Request | Persentase |
|---|---:|---:|
| app1 | 153 | 25,5% |
| app2 | 153 | 25,5% |
| app3 | 141 | 23,5% |
| app4 | 153 | 25,5% |
| Total | 600 | 100% |

- Waktu total eksekusi: 7,88 detik.
- Jumlah request berhasil: 600.
- Jumlah request gagal: 0.

Pemeriksaan menggunakan `docker compose ps -a` menunjukkan bahwa `app3` berstatus `Exited (137)`, sedangkan ketiga instance lainnya dan Nginx tetap berjalan.

Distribusi request menunjukkan bahwa instance `app3` menerima jumlah request yang lebih sedikit dibandingkan instance lainnya. Hasil tersebut sesuai dengan mekanisme pengalihan beban kepada instance yang masih tersedia. Namun, waktu penghentian instance relatif terhadap waktu pengujian belum tercatat secara terperinci.

Pengujian ini menunjukkan potensi horizontal scaling dalam menyediakan redundansi pada tingkat backend aplikasi. Meskipun demikian, Nginx masih menjadi single point of failure karena hanya terdapat satu Load Balancer.


## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 1 Des 2026 | Gemini | Bagaimana cara kerja os.environ.get dan pengembalian response bytes di app/app.py serta konfigurasi upstream di nginx/nginx.conf? | AI menjelaskan bahwa BaseHTTPRequestHandler membutuhkan data bytes (.encode("utf-8")) dan Docker Compose memakai nama service (app1–app3) sebagai hostname DNS internal pada blok upstream Nginx. | Saya mengimplementasikan pengambilan INSTANCE_ID dan format respons di app/app.py, mengatur upstream app_backend di nginx/nginx.conf, lalu memverifikasinya langsung dengan docker compose ps dan curl.exe. |
| ... | ... | ... | ... | ... |
| ... | ... | ... | ... | ... |
