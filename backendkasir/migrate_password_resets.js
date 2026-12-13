const pool = require('./database/db');
const config = require('./config');

async function migrate() {
  console.log('=== MEMULAI MIGRASI TABEL PASSWORD_RESETS ===');
  const connection = await pool.getConnection();

  try {
    console.log('1. Memeriksa keberadaan tabel password_resets...');
    const [tables] = await connection.query(
      `SELECT TABLE_NAME 
       FROM INFORMATION_SCHEMA.TABLES 
       WHERE TABLE_SCHEMA = ? AND TABLE_NAME = 'password_resets'`,
      [config.db.database]
    );

    if (tables.length === 0) {
      console.log('-> Membuat tabel password_resets...');
      await connection.query(`
        CREATE TABLE password_resets (
          id INT PRIMARY KEY AUTO_INCREMENT,
          email VARCHAR(120) NOT NULL,
          otp_code VARCHAR(10) NOT NULL,
          expires_at DATETIME NOT NULL,
          is_used TINYINT(1) DEFAULT 0,
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
          INDEX (email),
          INDEX (otp_code)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
      `);
      console.log('-> Tabel password_resets berhasil dibuat!');
    } else {
      console.log('-> Tabel password_resets sudah tersedia.');
    }

    console.log('=== MIGRASI SELESAI DENGAN SUKSES ===');
  } catch (error) {
    console.error('Error saat melakukan migrasi:', error);
    process.exit(1);
  } finally {
    connection.release();
    process.exit(0);
  }
}

migrate();
