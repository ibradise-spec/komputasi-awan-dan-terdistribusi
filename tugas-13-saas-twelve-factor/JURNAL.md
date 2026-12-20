# Jurnal Proses — Tugas 13

## Proses audit
- Pelanggaran yang ditemukan pertama kali vs yang baru ketemu setelah diskusi ulang: ...

## Proses perbaikan
- Beberapa kendala yang ditemukan berdasarkan dokumentasi pengujian:
- Aplikasi gagal berjalan karena path log tidak tersedia pada komputer yang digunakan.
- Library `requests` belum terpasang pada virtual environment.
- Aplikasi menghasilkan `KeyError` ketika environment variable yang dibutuhkan belum diatur.

Perbaikan dilakukan dengan memindahkan konfigurasi ke environment variable, membuat `requirements.txt`, dan memasang dependency pada virtual environment.

Setelah konfigurasi dilengkapi, aplikasi berhasil dijalankan sebagaimana didokumentasikan pada folder `bukti/`.

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |
