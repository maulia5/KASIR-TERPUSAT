const pool = require('./database/db');

async function run() {
  const connection = await pool.getConnection();
  try {
    console.log('Menghubungkan ke database...');

    // 1. Dapatkan nama foreign key constraint dari transactions yang merujuk ke tabel products
    const queryConstraint = `
      SELECT CONSTRAINT_NAME 
      FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE 
      WHERE TABLE_SCHEMA = DATABASE() 
        AND TABLE_NAME = 'transactions' 
        AND COLUMN_NAME = 'product_id'
        AND REFERENCED_TABLE_NAME = 'products'
    `;
    const [constraints] = await connection.execute(queryConstraint);

    if (constraints.length > 0) {
      for (const row of constraints) {
        const constraintName = row.CONSTRAINT_NAME;
        console.log(`Ditemukan foreign key constraint: ${constraintName}`);
        
        // Hapus foreign key constraint lama
        console.log(`Menghapus foreign key constraint lama (${constraintName})...`);
        try {
          await connection.execute(`ALTER TABLE transactions DROP FOREIGN KEY ${constraintName}`);
          console.log(`Foreign key constraint ${constraintName} berhasil dihapus.`);
        } catch (e) {
          console.error(`Gagal menghapus foreign key ${constraintName}:`, e.message);
        }
      }
    } else {
      console.log('Tidak ditemukan foreign key constraint aktif untuk product_id.');
    }

    // 2. Ubah kolom product_id menjadi nullable (INT NULL)
    console.log('Mengubah kolom product_id menjadi NULLABLE...');
    await connection.execute('ALTER TABLE transactions MODIFY COLUMN product_id INT NULL');
    console.log('Kolom product_id berhasil diubah menjadi NULLABLE.');

    // 3. Tambahkan kembali foreign key dengan behavior ON DELETE SET NULL
    console.log('Menambahkan kembali foreign key dengan behavior ON DELETE SET NULL...');
    await connection.execute('ALTER TABLE transactions ADD CONSTRAINT fk_transactions_product_id FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL');
    console.log('Foreign key baru dengan ON DELETE SET NULL berhasil ditambahkan!');

  } catch (err) {
    console.error('Error saat menjalankan perbaikan database:', err);
  } finally {
    connection.release();
    process.exit();
  }
}

run();
