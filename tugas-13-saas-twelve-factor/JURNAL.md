# Jurnal Proses — Tugas 13

## Proses audit
Pada tahap awal audit, ditemukan sejumlah pelanggaran terhadap prinsip Twelve-Factor App pada `bad_app.py`. Pelanggaran tersebut meliputi penulisan kredensial dan endpoint secara langsung dalam kode program, penggunaan path log yang bergantung pada lingkungan pengembang, serta dependensi yang belum dideklarasikan secara eksplisit.

Berdasarkan hasil pembahasan lebih lanjut, ditemukan bahwa konfigurasi yang ditulis secara langsung dalam kode program membatasi portabilitas aplikasi karena diperlukan perubahan kode ketika aplikasi dijalankan pada lingkungan yang berbeda. Selain itu, pencetakan DATABASE_URL pada terminal berpotensi mengungkap informasi kredensial. Penyimpanan kredensial dalam kode program juga menimbulkan risiko keamanan karena informasi tersebut dapat tetap tersimpan dalam riwayat Git meskipun telah dihapus pada versi perbaikan.

## Proses perbaikan
Selama proses pengujian dan perbaikan aplikasi, terdapat beberapa kendala teknis sebagai berikut:
- Pengujian `bad_app.py` pada virtual environment yang belum memiliki dependensi menghasilkan `ModuleNotFoundError` karena library `requests` belum terpasang. Permasalahan tersebut diatasi dengan mendeklarasikan seluruh dependensi beserta versinya dalam `requirements.txt`, kemudian melakukan instalasi pada virtual environment.
- Penggunaan path log yang ditulis secara langsung dalam kode program menyebabkan `FileNotFoundError` karena direktori yang ditentukan tidak tersedia pada lingkungan pengujian. Permasalahan tersebut diatasi dengan memindahkan konfigurasi path log ke environment variable.
- Diperlukan penyesuaian mekanisme pembacaan environment variable agar konfigurasi aplikasi dapat dikelola secara konsisten. Penggunaan `os.environ` dipilih agar aplikasi dapat segera mendeteksi konfigurasi yang belum ditentukan melalui `KeyError`, sehingga kesalahan konfigurasi dapat diketahui sejak awal eksekusi.
Setelah proses perbaikan dilakukan, aplikasi berhasil dijalankan dengan dependensi yang telah terpasang dan environment variable yang telah dikonfigurasi.

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 20/12/2026 | ChatGPT | Apa perbedaan Factor I, II, dan III dalam Twelve-Factor App? | Menjelaskan konsep Codebase, Dependencies, dan Config. | Konsep tersebut dijadikan acuan untuk mengelompokkan temuan dalam laporan audit. |
| 20/12/2026 | ChatGPT | Apa manfaat penggunaan environment variable? | Menjelaskan pemisahan konfigurasi dari source code. | Konsep tersebut diterapkan melalui penggunaan `os.environ` pada `fixed_app.py`. |
