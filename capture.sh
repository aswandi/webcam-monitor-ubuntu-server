#!/bin/bash
# Auto capture dari HLS stream setiap jam

STREAM="/www/wwwroot/kenalipaslon.online/cam/stream/live.m3u8"
CAPTURE_DIR="/www/wwwroot/kenalipaslon.online/cam/capture"
TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)
OUTPUT="$CAPTURE_DIR/capture_$TIMESTAMP.jpg"
LOG="$CAPTURE_DIR/capture.log"

# Cek apakah stream aktif
if [ ! -f "$STREAM" ]; then
    echo "[$TIMESTAMP] Stream tidak ditemukan, skip." >> "$LOG"
    exit 1
fi

# Ambil 1 frame dari stream HLS
ffmpeg -y \
    -i "$STREAM" \
    -frames:v 1 \
    -q:v 2 \
    "$OUTPUT" \
    >> "$LOG" 2>&1

if [ $? -eq 0 ]; then
    echo "[$TIMESTAMP] Capture berhasil: $OUTPUT" >> "$LOG"
else
    echo "[$TIMESTAMP] Capture gagal." >> "$LOG"
fi

# Hapus file capture lebih dari 30 hari
find "$CAPTURE_DIR" -name "capture_*.jpg" -mtime +30 -delete >> "$LOG" 2>&1
