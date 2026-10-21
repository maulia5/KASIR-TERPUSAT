const pool = require('./database/db');

async function run() {
  const connection = await pool.getConnection();
  try {
    console.log('Menghubungkan ke database...');
    // Cek apakah kolom items_json sudah ada
    const [columns] = await connection.execute('SHOW COLUMNS FROM transactions LIKE "items_json"');
    if (columns.length > 0) {
      console.log('Kolom items_json sudah ada di tabel transactions.');
    } else {
      console.log('Menambahkan kolom items_json ke tabel transactions...');
      await connection.execute('ALTER TABLE transactions ADD COLUMN items_json TEXT NULL');
      console.log('Kolom items_json berhasil ditambahkan!');
    }
  } catch (err) {
    console.error('Error saat menjalankan migrasi:', err);
  } finally {
    connection.release();
    process.exit();
  }
}

run();
