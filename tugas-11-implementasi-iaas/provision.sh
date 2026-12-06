#!/bin/bash
# Tugas 11 - Script Otomasi Perusahaan
# Skenario: Backup otomatis terjadwal (cron + rsync) dengan retensi 5 backup terakhir.

set -euo pipefail

LOG_FILE="/opt/provision/provision.log"
SOURCE_DIR="/data/penting"
BACKUP_DIR="/data/backup"
KEEP=5

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

log "Provisioning dimulai - simulasi VM baru menyala"

# 1. Siapkan folder dan data contoh
mkdir -p "$SOURCE_DIR" "$BACKUP_DIR"
if [ -z "$(ls -A "$SOURCE_DIR")" ]; then
    echo "Data penting perusahaan FoodGo - dibuat $(date)" > "$SOURCE_DIR/laporan.txt"
    echo "id,nama,harga" > "$SOURCE_DIR/menu.csv"
    echo "1,Nasi Goreng,15000" >> "$SOURCE_DIR/menu.csv"
    log "Data contoh dibuat di $SOURCE_DIR"
fi

# 2. Buat script backup
cat > /usr/local/bin/backup.sh <<'EOF'
#!/bin/bash
set -euo pipefail

LOG_FILE="/opt/provision/provision.log"
SOURCE_DIR="/data/penting"
BACKUP_DIR="/data/backup"
KEEP=5

TS=$(date +%Y%m%d-%H%M%S)
TARGET="$BACKUP_DIR/backup-$TS"

rsync -a "$SOURCE_DIR/" "$TARGET/"
echo "$(date '+%Y-%m-%d %H:%M:%S') - [BACKUP] Selesai: $TARGET" >> "$LOG_FILE"

# Retensi: hapus backup lama, sisakan $KEEP terbaru
cd "$BACKUP_DIR"
OLD=$(ls -1dt backup-* | tail -n +$((KEEP + 1)) || true)
if [ -n "$OLD" ]; then
    echo "$OLD" | xargs rm -rf
    echo "$(date '+%Y-%m-%d %H:%M:%S') - [CLEANUP] Backup lama dihapus (sisa $KEEP)" >> "$LOG_FILE"
fi
EOF
chmod +x /usr/local/bin/backup.sh
log "Script backup terpasang di /usr/local/bin/backup.sh"

# 3. Pasang jadwal cron
echo "* * * * * root /usr/local/bin/backup.sh >> /var/log/backup-cron.log 2>&1" > /etc/cron.d/backup-job
chmod 0644 /etc/cron.d/backup-job
log "Jadwal cron terpasang: backup tiap 1 menit"

# 4. Nyalakan cron daemon
cron
log "Cron daemon aktif"

# 5. Backup pertama langsung jalan
/usr/local/bin/backup.sh
log "Backup pertama selesai, otomasi aktif"

log "Provisioning selesai"

# Jaga container tetap hidup + tampilkan log live
tail -F "$LOG_FILE"
