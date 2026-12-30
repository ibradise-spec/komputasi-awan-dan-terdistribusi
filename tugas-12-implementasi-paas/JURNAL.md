# Jurnal Proses — Tugas 12

## Platform PaaS dipilih
- Nama platform & alasan: **PythonAnywhere (paket Beginner/Free)**. Platform ini dipilih karena menyediakan layanan deployment aplikasi Python berbasis Flask secara gratis tanpa memerlukan kartu pembayaran. PythonAnywhere juga menyediakan URL publik sehingga aplikasi FoodGo dapat diakses melalui internet.

## Kendala saat deploy
- Error build/start yang ditemui dan cara mengatasinya: Pada awalnya, kelompok mencoba melakukan deployment menggunakan Render. Namun, proses tersebut terkendala permintaan verifikasi kartu pembayaran sehingga deployment melalui Render tidak dilanjutkan. Untuk mengatasi kendala tersebut, kelompok beralih ke PythonAnywhere dan melakukan konfigurasi aplikasi pada platform tersebut. Setelah konfigurasi selesai, aplikasi berhasil dijalankan dan kedua endpoint dapat diakses melalui URL publik.


## Link aplikasi aktif
- Endpoint utama: https://paradise.pythonanywhere.com
- Health check: https://paradise.pythonanywhere.com/health
  
## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
|29/12/2026|Chat Gpt|Apa fungsi WSGI dalam deployment aplikasi Flask pada PythonAnywhere?|WSGI menghubungkan server web dengan aplikasi Flask sehingga aplikasi dapat menerima permintaan HTTP|Penjelasan AI digunakan sebagai referensi untuk memahami fungsi WSGI dan meninjau konfigurasi deployment sesuai dengan struktur aplikasi kelompok.|
|29/12/2026|Chat Gpt|Bagaimana cara menentukan platform PaaS yang sesuai untuk aplikasi Flask sederhana tanpa biaya tambahan?|Mempertimbangkan dukungan Python, paket gratis, kemudahan deployment, dan ketersediaan URL publik|Saran AI dijadikan bahan pertimbangan dalam menjelaskan pemilihan PythonAnywhere berdasarkan kebutuhan aplikasi dan kendala verifikasi kartu pembayaran pada Render|
|30/12/2026| Gemini |Dalam model Shared Responsibility, apa saja perbedaan tanggung jawab pengembang dan penyedia layanan saat deploy aplikasi Python di PaaS dibanding IaaS?|AI memetakan pembagian tanggung jawab: pada PaaS, OS patching, runtime, reverse proxy, port binding, dan TLS/HTTPS diurus platform, sedangkan pengembang fokus pada kode aplikasi, dependensi requirements.txt, dan konfigurasi env.|Kerangka pembagian tersebut untuk menyusun tabel perbandingan tanggung jawab di README.md dan membandingkannya dengan pengalaman setup manual Tugas 11 memakai bahasa sendiri.|
