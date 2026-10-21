const pool = require('./database/db');

async function run() {
  const connection = await pool.getConnection();
  try {
    console.log('Menghubungkan ke database...');

    // 1. Drop tabel transactions lama (karena relasi akan dibangun ulang)
    console.log('Menghapus tabel transactions lama...');
    await connection.execute('DROP TABLE IF EXISTS transactions');
    console.log('Tabel transactions lama berhasil dihapus.');

    // 2. Buat tabel transactions baru dengan kolom user_id dan tanpa product_id / items_json
    console.log('Membuat tabel transactions baru...');
    await connection.execute(`
      CREATE TABLE transactions (
        id INT PRIMARY KEY AUTO_INCREMENT,
        transaction_number VARCHAR(50) NOT NULL UNIQUE,
        user_id INT NOT NULL,
        customer_name VARCHAR(120) NULL,
        total FLOAT NOT NULL,
        status VARCHAR(20) DEFAULT 'pending',
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    `);
    console.log('Tabel transactions baru berhasil dibuat!');

    // 3. Buat tabel perantara transaction_items
    console.log('Membuat tabel perantara transaction_items...');
    await connection.execute(`
      CREATE TABLE transaction_items (
        id INT PRIMARY KEY AUTO_INCREMENT,
        transaction_id INT NOT NULL,
        product_id INT NULL,
        product_name VARCHAR(120) NOT NULL,
        quantity INT NOT NULL,
        price FLOAT NOT NULL,
        subtotal FLOAT NOT NULL,
        FOREIGN KEY (transaction_id) REFERENCES transactions(id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL
      )
    `);
    console.log('Tabel perantara transaction_items berhasil dibuat!');

    console.log('Migrasi database relasional Many-to-Many sukses diselesaikan!');

  } catch (err) {
    console.error('Error saat menjalankan migrasi pivot:', err);
  } finally {
    connection.release();
    process.exit();
  }
}

run();
