const pool = require('./database/db');

async function migrate() {
  const connection = await pool.getConnection();
  try {
    console.log('Memeriksa kolom pembayaran di tabel transactions...');

    const [columns] = await connection.execute(
      "SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'transactions'"
    );

    const existingColumns = new Set(columns.map(c => c.COLUMN_NAME));
    const statements = [];

    if (!existingColumns.has('payment_method')) {
      statements.push("ALTER TABLE transactions ADD COLUMN payment_method VARCHAR(50) DEFAULT 'cash'");
      console.log('Menambahkan kolom payment_method...');
    }

    if (!existingColumns.has('payment_status')) {
      statements.push("ALTER TABLE transactions ADD COLUMN payment_status VARCHAR(50) DEFAULT 'pending'");
      console.log('Menambahkan kolom payment_status...');
    }

    if (!existingColumns.has('payment_reference')) {
      statements.push("ALTER TABLE transactions ADD COLUMN payment_reference VARCHAR(100) NULL");
      console.log('Menambahkan kolom payment_reference...');
    }

    if (!existingColumns.has('paid_at')) {
      statements.push("ALTER TABLE transactions ADD COLUMN paid_at TIMESTAMP NULL");
      console.log('Menambahkan kolom paid_at...');
    }

    for (const statement of statements) {
      await connection.execute(statement);
    }

    if (statements.length > 0) {
      console.log('Migrasi kolom pembayaran berhasil diselesaikan!');
    } else {
      console.log('Semua kolom pembayaran sudah tersedia di tabel transactions.');
    }
  } catch (error) {
    console.error('Error saat migrasi kolom pembayaran:', error.message);
  } finally {
    connection.release();
    process.exit(0);
  }
}

migrate();
