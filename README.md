# Webcam Monitor - Ubuntu Server

Live streaming webcam menggunakan HLS (HTTP Live Streaming) yang berjalan di Ubuntu Server. Tersedia halaman web untuk menonton stream secara real-time, lengkap dengan fitur kontrol dan auto capture.

## Fitur

- **Live Stream HLS** — menampilkan stream webcam secara real-time via browser
- **Toggle Kamera** — tombol untuk nyala/matikan tampilan webcam
- **Toggle Suara** — tombol untuk menyalakan/mematikan audio stream
- **Auto Screen Capture** — otomatis mengambil screenshot setiap jam (07:00–23:00) dan menyimpan ke folder `capture/`
- **Auto Cleanup** — file capture otomatis dihapus setelah 30 hari

## Struktur Direktori

```
cam/
├── index.html       # Halaman web live cam
├── capture.sh       # Script auto capture via FFmpeg
├── capture/         # Folder hasil screenshot otomatis
│   ├── capture_YYYY-MM-DD_HH-MM-SS.jpg
│   └── capture.log
└── stream/          # Folder HLS stream (live.m3u8 + .ts segments)
    ├── live.m3u8
    └── seg_*.ts
```

## Teknologi

- **FFmpeg** — encoding stream dan screen capture
- **HLS.js** — library JavaScript untuk memutar HLS di browser
- **Cron** — penjadwalan auto capture setiap jam

## Setup

### 1. Prasyarat

```bash
sudo apt update
sudo apt install ffmpeg
```

### 2. Jalankan stream Hmpeg (contoh dari webcam `/dev/video0`)

```bash
ffmpeg -f v4l2 -i /dev/video0 \
    -c:v libx264 -preset ultrafast -tune zerolatency \
    -f hls -hls_time 2 -hls_list_size 5 -hls_flags delete_segments \
    /www/wwwroot/kenalipaslon.online/cam/stream/live.m3u8
```

### 3. Setup auto capture (cron job)

```bash
chmod +x /www/wwwroot/kenalipaslon.online/cam/capture.sh
crontab -e
```

Tambahkan baris berikut:

```
0 7-23 * * * /www/wwwroot/kenalipaslon.online/cam/capture.sh
```

> Capture akan berjalan setiap jam tepat dari jam 07:00 hingga 23:00.

### 4. Web server

Pastikan web server (Nginx/Apache) melayani direktori `cam/` dan mengizinkan akses ke file `.m3u8` dan `.ts`.

Contoh konfigurasi Nginx:

```nginx
location /cam/ {
    root /www/wwwroot/kenalipaslon.online;
    types {
        application/vnd.apple.mpegurl m3u8;
        video/mp2t ts;
    }
    add_header Cache-Control no-cache;
    add_header Access-Control-Allow-Origin *;
}
```

## Lisensi

MIT License
