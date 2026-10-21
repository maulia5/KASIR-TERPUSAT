const fs = require('fs');
const path = require('path');
const pool = require('./database/db');

async function runSetup() {
  console.log('Memulai proses setup database...');

  try {
    // 1. Membaca file setup.sql
    const sqlPath = path.join(__dirname, 'setup.sql');
    const sqlContent = fs.readFileSync(sqlPath, 'utf8');

    // Strip comments (multi-line and single-line)
    const sqlContentClean = sqlContent
      .replace(/\/\*[\s\S]*?\*\//g, '')
      .replace(/--.*$/gm, '');

    // 2. Memisahkan kueri berdasarkan karakter semicolon (;)
    const queries = sqlContentClean
      .split(/;(?=(?:[^']*'[^']*')*[^']*$)/) // dipisahkan dengan titik koma di luar tanda kutip
      .map(query => query.trim())
      .filter(query => query.length > 0);

    const connection = await pool.getConnection();

    try {
      console.log(`Menemukan ${queries.length} kueri SQL. Menjalankan kueri satu per satu...`);

      for (let i = 0; i < queries.length; i++) {
        const query = queries[i];

        // Lewati komentar SQL murni
        if (query.startsWith('--') || query.startsWith('/*')) {
          continue;
        }

        try {
          console.log(`Menjalankan [Kueri ${i + 1}/${queries.length}]: ${query.substring(0, 50).replace(/\n/g, ' ')}...`);
          await connection.query(query);
        } catch (queryErr) {
          console.error(`Gagal menjalankan kueri ke-${i + 1}:`);
          console.error(query);
          console.error('Pesan Error:', queryErr.message);
          throw queryErr;
        }
      }

      console.log('Setup database BERHASIL! Seluruh tabel telah dibuat ulang sesuai skema terbaru.');
    } finally {
      connection.release();
    }
  } catch (err) {
    console.error('Setup database GAGAL:', err.message);
  } finally {
    // Tutup koneksi pool agar script selesai berjalan
    await pool.end();
    process.exit(0);
  }
}

runSetup();
