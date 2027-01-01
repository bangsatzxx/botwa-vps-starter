# Bot WA Node.js — Starter VPS

Paket siap deploy buat bot WhatsApp Node.js di VPS Ubuntu/Debian,
entah itu Oracle Always Free, IDCloudHost, Hetzner, atau lainnya.
Dibuat 1 Januari 2027.

Isinya:

- `install.sh` — pasang Node.js LTS, PM2, ffmpeg, git, dan swap 2 GB
  (kalau RAM kecil dan belum ada swap).
- `ecosystem.config.cjs` — konfigurasi PM2: auto-restart, batas memori
  1500 MB biar bot di-restart rapi sebelum kena OOM kill.
- `backup-session.sh` — backup folder session tiap hari, simpan 7 terakhir.
  Session hilang = scan QR ulang, jadi ini yang paling penting.
- `heartbeat.js` — kirim sinyal "hidup" ke Uptime Kuma (Push monitor)
  tiap 60 detik, tapi cuma selama koneksi WA benar-benar open.

## Cara pakai

1. Upload folder bot kamu ke VPS, misalnya ke `~/botwa`, entry point
   diasumsikan `index.js`. Taruh file-file starter ini di folder yang sama.
2. Jalanin installer sekali:

   ```bash
   chmod +x install.sh backup-session.sh
   ./install.sh
   ```

3. Install dependency bot kamu, lalu jalanin lewat PM2:

   ```bash
   npm install
   pm2 start ecosystem.config.cjs
   pm2 save
   pm2 startup   # ikutin perintah yang dia cetak, biar nyala habis reboot
   ```

4. Pasang backup session harian jam 03.00:

   ```bash
   (crontab -l 2>/dev/null; echo "0 3 * * * $HOME/botwa/backup-session.sh") | crontab -
   ```

   Default folder session yang dibackup adalah `./session`. Kalau folder
   session bot kamu beda nama, set `SESSION_DIR` di `ecosystem.config.cjs`
   dan di baris cron-nya, misalnya `SESSION_DIR=$HOME/botwa/auth_info`.

## Heartbeat ke Uptime Kuma (opsional)

Di Uptime Kuma, bikin monitor tipe **Push**, interval 120 detik.
Dia kasih URL kayak `https://kuma.kamu/api/push/TOKEN`.
Taruh URL itu di `KUMA_PUSH_URL` pada `ecosystem.config.cjs`.

Di kode bot kamu, panggil heartbeat cuma pas koneksi WA open,
dan matikan pas disconnect. Contoh pola buat Baileys:

```js
const { setConnected } = require('./heartbeat');

sock.ev.on('connection.update', ({ connection }) => {
  if (connection === 'open') setConnected(true);
  if (connection === 'close') setConnected(false);
});
```

Kenapa begini: kalau heartbeat jalan terus dari proses Node-nya doang,
Kuma bakal bilang "up" padahal bot sudah putus dari WhatsApp.
Dengan pola ini, yang dimonitor beneran koneksi WA-nya.

Catatan: Kuma idealnya jalan di tempat beda dari VPS bot ini.
Kalau satu VPS mati, dua-duanya mati dan nggak ada yang ngabarin.

## Catatan RAM

Bot WA (Baileys) idle sekitar 200–400 MB, tapi pas proses media bisa
loncat tembus 1 GB. Ambil VPS RAM minimal 2 GB. Swap 2 GB dari
`install.sh` itu jaring pengaman, bukan pengganti RAM.
