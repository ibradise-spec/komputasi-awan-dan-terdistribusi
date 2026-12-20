# Jurnal Proses — Tugas 13

## Proses audit
- Pelanggaran yang ditemukan pertama kali vs yang baru ketemu setelah diskusi ulang: ...

## Proses perbaikan
- Beberapa kendala yang ditemukan berdasarkan dokumentasi pengujian:
- Aplikasi gagal berjalan karena path log tidak tersedia pada komputer yang digunakan.
- Library `requests` belum terpasang pada virtual environment.
- Aplikasi menghasilkan `KeyError` ketika environment variable yang dibutuhkan belum diatur.

Perbaikan dilakukan dengan memindahkan konfigurasi ke environment variable, membuat `requirements.txt`, dan memasang dependency pada virtual environment.


## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 20/12/2026 | ChatGPT | Apa perbedaan Factor I, II, dan III dalam Twelve-Factor App? | Menjelaskan konsep Codebase, Dependencies, dan Config. | Konsep tersebut dijadikan acuan untuk mengelompokkan temuan dalam laporan audit. |
| 20/12/2026 | ChatGPT | Apa manfaat penggunaan environment variable? | Menjelaskan pemisahan konfigurasi dari source code. | Konsep tersebut diterapkan melalui penggunaan `os.environ` pada `fixed_app.py`. |
