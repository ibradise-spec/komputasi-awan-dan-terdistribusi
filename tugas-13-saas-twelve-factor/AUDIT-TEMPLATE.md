# Laporan Audit Twelve-Factor App — `bad_app.py`

**Kelompok:** [nama kelompok]

## Factor I — Codebase

**Temuan:** (1) kredensial yang dicommit tersimpan permanen di riwayat git. (2) karena config menempel di kode, satu codebase tidak bisa dipakai untuk banyak deploy (dev/staging/prod) tanpa mengedit kode. (3) path /Users/developer-a/... membuat kode hanya berjalan di mesin satu developer.

**Perbaikan:** Semua nilai yang berbeda antar deploy (`DATABASE_URL`, `PAYMENT_API_KEY`, `PAYMENT_GATEWAY_URL`, dan `LOG_PATH`) tidak lagi ditulis di dalam kode, diambil dari environment variable saat runtime menggunakan os.environ["..."]. Dengan begitu, satu codebase yang sama dapat dipakai di dev, staging, maupun produksi tanpa mengedit kode (lihat bukti/06-jalan-dengan-env.png dan bukti/07-grep-kosong.png). Kredensial yang sudah telanjur ter-commit di bad_app.py (password database dan PAYMENT_API_KEY) wajib segera diganti karena riwayat git tetap menyimpannya secara permanen meskipun sudah dihapus dari fixed_app.py.

## Factor II — Dependencies

**Temuan:** Library requests diimpor tetapi tidak dideklarasikan di file dependency manapun, tidak ada requirements.txt, tidak ada versi terkunci, dan tidak ada virtualenv.

**Perbaikan:** Membuat virtual environment (`venv`) dan mendeklarasikan semua dependency beserta versi terkuncinya di app/requirements.txt (lihat bukti/02-error-tanpa-requests.png, bukti/03-requirements-terkunci.png, dan bukti/04-install-requirements-berhasil.png):

```text
certifi==2026.11.20
charset-normalizer==3.5.3
idna==3.22
requests==2.34.2
urllib3==2.8.1 
```

## Factor III — Config

**Temuan 1:** DATABASE_URL (berisi username dan password), PAYMENT_API_KEY, dan URL endpoint payment gateway ditulis langsung di kode. Selain itu, print di blok utama menampilkan DATABASE_URL lengkap dengan password.

**Perbaikan 1:** Memindahkan DATABASE_URL, PAYMENT_API_KEY, dan PAYMENT_GATEWAY_URL ke environment variable yang dibaca dengan os.environ["..."]. Di PowerShell, pengaturannya dilakukan sebelum menjalankan aplikasi (lihat bukti/06-jalan-dengan-env.png)

Selain itu, baris print di blok utama diubah menjadi print("Menghubungkan ke database") agar tidak lagi mencetak DATABASE_URL beserta password ke stdout (lihat bukti/08-git-diff.png)

**Temuan 2:** LOG_PATH = "/Users/developer-a/foodgo/logs/app.log" adalah path milik satu developer dan tidak ada di server lain.

**Perbaikan 2:** LOG_PATH sekarang dibaca dari environment variable os.environ["LOG_PATH"]. Karena struktur direktori berbeda di tiap mesin dan server, path file log tidak boleh ditulis langsung di dalam kode. Saat dijalankan dengan $env:LOG_PATH="app.log", aplikasi tidak lagi gagal FileNotFoundError seperti pada bukti/01-error-logpath-hardcoded.png (lihat bukti/06-jalan-dengan-env.png)

## Ringkasan Perubahan di `fixed_app.py`

Berdasarkan bukti/08-git-diff.png:

- Menambahkan import os dan menghapus komentar lama pada import requests.

- Memindahkan empat nilai konfigurasi (DATABASE_URL, PAYMENT_API_KEY, PAYMENT_GATEWAY_URL, dan LOG_PATH) ke os.environ["..."].

- Mengeluarkan URL endpoint payment gateway dari dalam fungsi kirim_notifikasi_pembayaran() dan menggantinya dengan variabel PAYMENT_GATEWAY_URL.

- Mengubah print(f"Menghubungkan ke database: {DATABASE_URL}") menjadi print("Menghubungkan ke database") agar URL database tidak ditampilkan ke stdout.

 - Memilih os.environ["..."] dibanding os.getenv(...) agar aplikasi langsung berhenti cepat (fail-fast) dengan KeyError saat variabel wajib belum diatur (lihat bukti/05-error-tanpa-env.png), bukan diam-diam bernilai None dan menimbulkan error membingungkan di tengah proses.
