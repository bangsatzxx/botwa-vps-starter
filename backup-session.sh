#!/usr/bin/env bash
# Backup folder session WA, simpan 7 backup terakhir.
# Session hilang = harus scan QR ulang, jadi jangan skip ini.
set -euo pipefail

BOT_DIR="$(cd "$(dirname "$0")" && pwd)"
SESSION_DIR="${SESSION_DIR:-$BOT_DIR/session}"
BACKUP_DIR="${BACKUP_DIR:-$HOME/backups/botwa-session}"
STAMP="$(date +%Y%m%d-%H%M%S)"

if [ ! -d "$SESSION_DIR" ]; then
  echo "Folder session tidak ditemukan: $SESSION_DIR" >&2
  exit 1
fi

mkdir -p "$BACKUP_DIR"
tar -czf "$BACKUP_DIR/session-$STAMP.tar.gz" -C "$(dirname "$SESSION_DIR")" "$(basename "$SESSION_DIR")"

# Hapus backup lama, sisakan 7 terbaru.
ls -1t "$BACKUP_DIR"/session-*.tar.gz | tail -n +8 | xargs -r rm -f

echo "Backup OK: $BACKUP_DIR/session-$STAMP.tar.gz"
