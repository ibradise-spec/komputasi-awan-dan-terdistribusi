# Laporan Audit Twelve-Factor App — `bad_app.py`

**Kelompok:** [nama kelompok]

## Factor I — Codebase

**Temuan:** (1) kredensial yang dicommit tersimpan permanen di riwayat git. (2) karena config menempel di kode, satu codebase tidak bisa dipakai untuk banyak deploy (dev/staging/prod) tanpa mengedit kode. (3) path /Users/developer-a/... membuat kode hanya berjalan di mesin satu developer.
**Perbaikan:** [...]

## Factor II — Dependencies

**Temuan:** Library requests diimpor tetapi tidak dideklarasikan di file dependency manapun, tidak ada requirements.txt, tidak ada versi terkunci, dan tidak ada virtualenv.

**Perbaikan:** [tunjukkan isi `requirements.txt` yang kalian buat, dengan versi terkunci]

## Factor III — Config

**Temuan 1:** DATABASE_URL (berisi username dan password), PAYMENT_API_KEY, dan URL endpoint payment gateway ditulis langsung di kode. Selain itu, print di blok utama menampilkan DATABASE_URL lengkap dengan password.
**Perbaikan 1:** [bagaimana caranya lewat environment variable]

**Temuan 2:** LOG_PATH = "/Users/developer-a/foodgo/logs/app.log" adalah path milik satu developer dan tidak ada di server lain.
**Perbaikan 2:** [...]

## Ringkasan Perubahan di `fixed_app.py`

[Daftar singkat semua perubahan dibanding `bad_app.py`]
