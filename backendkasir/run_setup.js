const fs = require('fs');
const path = require('path');
const pool = require('./database/db');

async function runSetup() {
  const connection = await pool.getConnection();
  try {
    console.log('Membaca file setup.sql...');
    const sqlPath = path.join(__dirname, 'setup.sql');
    if (!fs.existsSync(sqlPath)) {
      throw new Error(`File setup.sql tidak ditemukan di ${sqlPath}`);
    }

    const sqlContent = fs.readFileSync(sqlPath, 'utf8');

    // Pecah SQL berdasarkan titik koma, namun saring pernyataan yang kosong.
    const statements = sqlContent
      .split(';')
      .map(stmt => stmt.trim())
      .filter(stmt => stmt.length > 0 && !stmt.startsWith('USE'));

    console.log('Menjalankan perintah SQL ke database...');
    for (const statement of statements) {
      console.log(`Menjalankan: ${statement.substring(0, 100)}${statement.length > 100 ? '...' : ''}`);
      await connection.execute(statement);
    }

    console.log('Database berhasil di-update dengan skema terbaru (users, product, transactions, transactions_detail)!');
  } catch (err) {
    console.error('Error saat menjalankan setup.sql:', err.message);
  } finally {
    connection.release();
    process.exit();
  }
}

runSetup();
