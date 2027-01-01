// Konfigurasi PM2 buat bot WA. Sesuaikan nama file entry dan env di bawah.
module.exports = {
  apps: [
    {
      name: 'botwa',
      script: 'index.js',
      autorestart: true,
      // Restart rapi sebelum kena OOM kill; naikkan kalau RAM VPS gede.
      max_memory_restart: '1500M',
      exp_backoff_restart_delay: 1000,
      env: {
        NODE_ENV: 'production',
        // Folder session WA, relatif terhadap folder bot.
        SESSION_DIR: './session',
        // URL Push monitor Uptime Kuma, kosongkan kalau nggak pakai.
        KUMA_PUSH_URL: '',
      },
    },
  ],
};
