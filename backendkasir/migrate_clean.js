const pool = require('./database/db');

async function run() {
  const connection = await pool.getConnection();
  try {
    console.log('Menghubungkan ke database...');

    const [columns] = await connection.execute(
      "SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'transactions'"
    );

    const cols = new Set(columns.map(c => c.COLUMN_NAME));
    const drops = [];

    if (cols.has('quantity')) {
      drops.push('DROP COLUMN quantity');
      console.log('Menyiapkan penghapusan kolom quantity...');
    }
    if (cols.has('subtotal')) {
      drops.push('DROP COLUMN subtotal');
      console.log('Menyiapkan penghapusan kolom subtotal...');
    }

    if (drops.length > 0) {
      const sql = `ALTER TABLE transactions ${drops.join(', ')}`;
      console.log(`Menjalankan: ${sql}`);
      await connection.execute(sql);
      console.log('Kolom redundan quantity dan subtotal sukses dihapus dari tabel transactions!');
    } else {
      console.log('Kolom quantity dan subtotal sudah tidak ada di tabel transactions.');
    }

    // Periksa dan tambahkan kolom subtotal di tabel transaction_items
    console.log('Memeriksa tabel transaction_items...');
    const [itemColumns] = await connection.execute(
      "SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'transaction_items'"
    );
    const itemCols = new Set(itemColumns.map(c => c.COLUMN_NAME));

    if (!itemCols.has('subtotal')) {
      console.log('Menambahkan kolom subtotal ke tabel transaction_items...');
      await connection.execute('ALTER TABLE transaction_items ADD COLUMN subtotal FLOAT NOT NULL DEFAULT 0');
      // Update data yang sudah ada (jika ada) agar subtotal = quantity * price
      await connection.execute('UPDATE transaction_items SET subtotal = quantity * price');
      console.log('Kolom subtotal sukses ditambahkan ke tabel transaction_items!');
    } else {
      console.log('Kolom subtotal sudah ada di tabel transaction_items.');
    }

  } catch (err) {
    console.error('Error saat melakukan pembersihan database:', err);
  } finally {
    connection.release();
    process.exit();
  }
}

run();
