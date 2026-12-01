# Tugas 10 (Pekan 10) — Arsitektur Cloud yang Skalabel

**Materi terkait:** Workload Distribution, Resource Pooling, Dynamic/Horizontal/Vertical Scalability, Load Balancing.

## Studi Kasus

Situs web tiket konser "TicketGo" **mogok total** karena tidak mampu menangani lonjakan **1 juta pengguna dalam 1 menit** saat penjualan tiket dibuka (fenomena *thundering herd*). Server tunggal mereka kehabisan koneksi dan CPU 100% dalam hitungan detik.

## Tugas Kelompok

Simulasikan (di laptop, memakai Docker Compose) sebuah arsitektur dengan **Load Balancer** di depan **beberapa instance aplikasi identik**, lalu buktikan dengan load test sederhana bahwa distribusi beban benar-benar terjadi.

### Yang Sudah Disediakan

- `app/app.py` — skeleton server HTTP super sederhana yang mengembalikan ID instance-nya sendiri (supaya kalian bisa melihat request mana ditangani instance mana).
- `nginx/nginx.conf` — skeleton konfigurasi Nginx sebagai Load Balancer, dengan 3 backend (`app1`, `app2`, `app3`).
- `docker-compose.yml` — skeleton yang menjalankan 3 instance `app` + 1 `nginx` sebagai LB.
- `load_test.py` — skeleton script pengirim request konkuren untuk menguji distribusi beban.

### Langkah Kerja

1. Lengkapi `# TODO` di `app/app.py` (kembalikan `INSTANCE_ID` dari environment variable di response).
2. Lengkapi `# TODO` di `nginx/nginx.conf` (buat `upstream` block berisi 3 backend, gunakan di `proxy_pass`).
3. Jalankan:
   ```bash
   docker compose up --build
   ```
4. Lengkapi `load_test.py` untuk mengirim **N request konkuren** (mis. 300 request, 30 thread) ke `http://localhost:8080/`, lalu hitung berapa kali masing-masing instance (`app1`/`app2`/`app3`) menangani request — buktikan beban **terdistribusi**, bukan selalu ke satu instance saja.
5. **Simulasikan scale-up manual**: tambah 1 instance lagi (`app4`) di `docker-compose.yml` + `nginx.conf`, restart, ulangi load test, bandingkan distribusi beban.
6. **Simulasikan Vertical Scaling** untuk perbandingan: jalankan **1 instance saja** tapi beri batas resource lebih besar (`docker run --cpus=2 --memory=1g ...` atau field `deploy.resources` di compose), lakukan load test yang sama, catat latensi/kegagalan dibanding skenario horizontal 3 instance.

## Analisis yang Wajib Ditulis di `README.md`

1. Bukti distribusi beban (angka request per instance) dari load test horizontal.

Pada pengujian awal dengan 3 instance (app1, app2, app3) di belakang Nginx Load Balancer, percobaan 6 request berurutan via curl ke http://localhost:8080/ menghasilkan respons bergantian secara round-robin (app1, app2, app3, app1, app2, app3). Ketika diuji menggunakan load_test.py dengan 300 request dan concurrency 30, beban tetap terbagi merata tanpa satu pun error:

- Waktu total eksekusi: 0,82 detik
- app1: 100 request (33,33%)
- app2: 100 request (33,33%)
- app3: 100 request (33,33%)

Untuk simulasi scale-up manual menjadi 4 instance, app4 sudah ditambahkan pada docker-compose.yml dan blok upstream di nginx/nginx.conf, dan kelima container (app1–app4 serta nginx) berhasil berjalan dengan status Up. Tinggal sisipkan angka distribusi app1–app4 dan durasinya di sini setelah menjalankan load_test.py pada mode 4 instance. Data ini membuktikan bahwa Nginx mendistribusikan trafik secara merata sehingga beban tidak bertumpu pada satu backend saja.

2. Perbandingan hasil **Horizontal Scaling (3-4 instance kecil)** vs **Vertical Scaling (1 instance besar)** — mana yang lebih tangguh untuk skenario *thundering herd* seperti TicketGo, dan kenapa.

Pada pengujian skala kecil di laptop menggunakan 300 request dan concurrency 30, waktu eksekusi horizontal dan vertical ternyata hampir sama:

- Horizontal (3 instance): selesai dalam 0,82 detik, beban terbagi masing-masing 100 request per instance, 0 error.
- Vertical (1 instance app-vertical): selesai dalam 0,83 detik, seluruh 300 request ditangani satu container, 0 error.

Hasilnya mirip karena simulasi di app.py cuma menjalankan time.sleep(0.05) di atas ThreadingHTTPServer. Jadi tidak ada beban CPU yang sebenarnya, dan kedua skenario sama-sama hanya menunggu secara paralel dengan durasi yang hampir sama.Meski begitu, kalau dibayangkan untuk kasus thundering herd di TicketGo, yaitu 1 juta pengguna dalam 1 menit, horizontal scaling jelas jauh lebih kuat daripada vertical scaling alasannya:

- Tidak lebih batas satu mesin: Vertical scaling cepat menemui batas atas CPU, RAM, file descriptor, dan antrean soket TCP pada satu server saat jutaan koneksi masuk bersamaan.
- Tidak bergantung pada satu proses. Beban di dunia nyata (validasi, enkripsi, query transaksi) cukup berat di CPU, dan satu proses Python masih dibatasi GIL. Horizontal scaling membagi beban ke banyak proses atau container terpisah.
- Tidak menjadi Single Point of Failure: Pada vertical scaling, jika satu container crash atau kehabisan memori, seluruh layanan TicketGo mati total. Pada horizontal scaling, jika satu instance tumbang, Load Balancer masih bisa mengalihkan request ke instance lain yang sehat.

3. Jelaskan **keterbatasan simulasi ini** dibanding *auto-scaling* cloud sungguhan (mis. AWS Auto Scaling Group): di sini kalian menambah instance **manual**, sedangkan cloud asli menambah/mengurangi instance **otomatis berdasarkan metrik** (CPU, jumlah request) tanpa campur tangan manusia. Jelaskan komponen apa yang dibutuhkan agar proses manual kalian bisa jadi otomatis (mis. metric collector + auto-scaler + health check).

Simulasi Docker Compose di tugas ini masih manual dan statis. Untuk menambah kapasitas, misalnya memasukkan app4, kita harus edit docker-compose.yml dan nginx/nginx.conf sendiri, lalu restart container. Begitu juga kalau trafik turun atau ada instance yang mati, tidak ada mekanisme otomatis untuk mengurangi atau menggantinya. Pada kasus nyata seperti lonjakan 1 juta pengguna TicketGo dalam 1 menit, cara manual begini jelas terlalu lambat. Sistemnya bisa tumbang duluan sebelum admin selesai mengubah konfigurasi

Berbeda dengan auto-scaling di cloud sungguhan, seperti AWS Auto Scaling Group atau Kubernetes HPA, yang menambah dan mengurangi instance secara otomatis sesuai beban aktual. Supaya simulasi ini bisa berjalan otomatis, ada empat komponen yang perlu ditambahkan:

- Metric Collector & Monitoring (misalnya Prometheus atau CloudWatch) untuk memantau metrik CPU, memori, atau jumlah request per second secara real-time.
- Auto-Scaler / Scaling Policy Engine untuk mengambil keputusan otomatis kapan melakukan scale-out maupun scale-in ketika metrik melewati ambang batas (threshold).
- Active Health Check untuk mendeteksi secara berkala apakah backend masih sehat, lalu mengeluarkan atau mengganti instance yang crash secara otomatis.
- Dynamic Service Discovery / Dynamic Upstream agar Load Balancer otomatis mengenali dan mendaftarkan IP instance baru tanpa perlu mengedit konfigurasi Nginx secara manual.

## Struktur Submission

```
tugas-10-arsitektur-cloud-skalabel/
├── README.md
├── JURNAL.md
├── docker-compose.yml
├── app/
│   └── app.py
├── nginx/
│   └── nginx.conf
├── load_test.py
└── bukti/          # Output load test (horizontal vs vertical), screenshot docker compose ps
```

## Rubrik Penilaian (Tugas 10)

| Komponen | Bobot | Kriteria |
|---|---|---|
| LB & multi-instance berjalan | 30% | Nginx berhasil mendistribusikan request ke ≥3 instance berbeda |
| Load test & bukti distribusi | 25% | Angka konkret request per instance, bukan klaim tanpa data |
| Analisis Horizontal vs Vertical | 25% | Perbandingan berbasis hasil eksperimen sendiri, bukan teori generik |
| Analisis keterbatasan vs auto-scaling nyata | 10% | Paham perbedaan simulasi manual vs mekanisme otomatis di cloud asli |
| Proses & kontribusi kelompok | 10% | `JURNAL.md`, commit history |

## Batasan Penggunaan AI (Level 2)

Kebijakan **Level 2 (AI Assisted Idea Generation & Structuring)** berlaku — lihat [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Boleh bertanya konsep umum load balancing ke AI; **tidak boleh** meminta AI menuliskan isi `# TODO` di `app/app.py`, `nginx/nginx.conf`, atau `load_test.py`. Catat pemakaian AI di "Log Penggunaan AI" pada `JURNAL.md`.

- `JURNAL.md` wajib mencatat apa yang terjadi jika satu instance `app` dimatikan saat load test berjalan (jalankan skenario ini dan catat hasilnya, jangan cuma diklaim tanpa data).
