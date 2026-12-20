"""
Tugas 13 - Contoh Aplikasi "Sesudah" Audit Twelve-Factor App
"""

import requests  
import os

DATABASE_URL = os.environ["DATABASE_URL"]
PAYMENT_API_KEY = os.environ["PAYMENT_API_KEY"]
PAYMENT_GATEWAY_URL = os.environ["PAYMENT_GATEWAY_URL"]
LOG_PATH = os.environ["LOG_PATH"]

def kirim_notifikasi_pembayaran(user_id, jumlah):
    """Kirim notifikasi ke payment gateway eksternal (contoh saja, tidak benar-benar dipanggil)."""
    response = requests.post(
        PAYMENT_GATEWAY_URL,
        headers={"Authorization": f"Bearer {PAYMENT_API_KEY}"},
        json={"user_id": user_id, "jumlah": jumlah},
    )
    return response.status_code


def catat_log(pesan):
    with open(LOG_PATH, "a") as f:
        f.write(pesan + "\n")


if __name__ == "__main__":
    print("Menghubungkan ke database")
    catat_log("Aplikasi dimulai")
