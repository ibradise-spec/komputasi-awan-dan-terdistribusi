# Jurnal Proses — Tugas 10

## Setup Nginx & multi-instance
- Kendala saat konfigurasi upstream: Awalnya sempat terjadi error saat menjalankan docker compose up karena posisi terminal masih di folder root, belum masuk ke folder tugas-10-arsitektur-cloud-skalabel. Selain itu sempat ada kesalahan tanda kutip pada self.send_header di app/app.py. Setelah diperbaiki dan blok upstream app_backend (app1:8000, app2:8000, app3:8000) diaktifkan di nginx/nginx.conf, keempat container (app1, app2, app3, nginx) berjalan normal. Hasil pengujian 6 request beruntun ke http://localhost:8080/ menunjukkan beban terbagi rata secara round-robin (app1, app2, app3, app1, app2, app3).

## Hasil Load Test Horizontal (3 instance)
- Distribusi request per instance: ...

## Hasil Setelah Scale-up (4 instance)
- Distribusi request per instance: ...

## Hasil Vertical Scaling (1 instance besar)
- Latensi/kegagalan dibanding horizontal: ...

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 1 Des 2026 | Gemini | Bagaimana cara kerja os.environ.get dan pengembalian response bytes di app/app.py serta konfigurasi upstream di nginx/nginx.conf? | AI menjelaskan bahwa BaseHTTPRequestHandler membutuhkan data bytes (.encode("utf-8")) dan Docker Compose memakai nama service (app1–app3) sebagai hostname DNS internal pada blok upstream Nginx. | Saya mengimplementasikan pengambilan INSTANCE_ID dan format respons di app/app.py, mengatur upstream app_backend di nginx/nginx.conf, lalu memverifikasinya langsung dengan docker compose ps dan curl.exe. |
| ... | ... | ... | ... | ... |
| ... | ... | ... | ... | ... |
