"""
Tugas 12 - Aplikasi Flask sederhana untuk dideploy ke platform PaaS.
"""

import os
from datetime import datetime, timezone
from flask import Flask, jsonify

app = Flask(__name__)

NAMA_KELOMPOK = os.getenv("Wanwan", "Kelompok FoodGo (Ibrahimovich Paradise, Ical Helmizar Tambunan, Calvin Imanuel Lado)")


@app.route("/")
def index():
    # TODO 1: kembalikan response yang menampilkan NAMA_KELOMPOK dan
    # waktu server saat ini (datetime.datetime.now()).
    now_utc = datetime.now(timezone.utc).isoformat()
    return jsonify(
        {
            "service": "FoodGo PaaS Demo",
            "model": "PaaS",
            "team": NAMA_KELOMPOK,
            "server_time_utc": now_utc,
            "endpoints": ["/", "/health"],
        }
    )


@app.route("/health")
def health():
    # TODO 2: kembalikan JSON status sehat, mis. {"status": "ok", "timestamp": ...}
    return jsonify({"status": "ok"}), 200


if __name__ == "__main__":
    # Platform PaaS umumnya menyediakan PORT lewat environment variable.
    port = int(os.environ.get("PORT", 5000))
    app.run(host="0.0.0.0", port=port)
