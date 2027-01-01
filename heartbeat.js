// Heartbeat ke Uptime Kuma Push monitor.
//
// Kuncinya: sinyal "up" cuma dikirim selama koneksi WA benar-benar open.
// Panggil setConnected(true) saat koneksi open, setConnected(false) saat
// close. Kalau proses Node hidup tapi WA putus, Kuma akan tahu bot down.
//
// Set URL-nya lewat env KUMA_PUSH_URL (lihat ecosystem.config.cjs).
// Kosong = heartbeat mati, file ini nggak ngapa-ngapain.

const PUSH_URL = process.env.KUMA_PUSH_URL || '';
const INTERVAL_MS = 60_000;

let timer = null;

async function ping() {
  try {
    await fetch(`${PUSH_URL}?status=up&msg=OK`);
  } catch {
    // Kuma lagi nggak kejangkau; interval berikutnya coba lagi.
  }
}

function setConnected(connected) {
  if (!PUSH_URL) return;
  if (connected && !timer) {
    ping();
    timer = setInterval(ping, INTERVAL_MS);
    timer.unref?.();
  } else if (!connected && timer) {
    clearInterval(timer);
    timer = null;
  }
}

module.exports = { setConnected };
