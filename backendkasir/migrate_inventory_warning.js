const pool = require('./database/db');
const config = require('./config');

async function migrate() {
  console.log('=== MEMULAI MIGRASI MANAJEMEN STOK & SISTEM PERINGATAN DINI ===');
  const connection = await pool.getConnection();

  try {
    // 1. Cek apakah kolom min_stock sudah ada di tabel product
    console.log('1. Memeriksa kolom min_stock di tabel product...');
    const [cols] = await connection.query(
      `SELECT COLUMN_NAME 
       FROM INFORMATION_SCHEMA.COLUMNS 
       WHERE TABLE_SCHEMA = ? AND TABLE_NAME = 'product' AND COLUMN_NAME = 'min_stock'`,
      [config.db.database]
    );

    if (cols.length === 0) {
      console.log('-> Menambahkan kolom min_stock (INT DEFAULT 5) ke tabel product...');
      await connection.query(
        'ALTER TABLE product ADD COLUMN min_stock INT DEFAULT 5 AFTER stock'
      );
      console.log('-> Kolom min_stock berhasil ditambahkan.');
    } else {
      console.log('-> Kolom min_stock sudah tersedia.');
    }

    // 2. Pasang Trigger Pemotongan Stok Otomatis saat detail transaksi ditambahkan
    console.log('2. Memeriksa dan memasang trigger pemotongan stok otomatis...');
    await connection.query('DROP TRIGGER IF EXISTS trg_deduct_stock_on_transaction_detail');
    await connection.query(`
      CREATE TRIGGER trg_deduct_stock_on_transaction_detail
      AFTER INSERT ON transactions_detail
      FOR EACH ROW
      BEGIN
        IF NEW.product_id IS NOT NULL THEN
          UPDATE product 
          SET stock = GREATEST(0, stock - NEW.quantity) 
          WHERE id = NEW.product_id;
        END IF;
      END
    `);
    console.log('-> Trigger trg_deduct_stock_on_transaction_detail berhasil dipasang.');

    // 3. Pasang Trigger Restorasi Stok Otomatis saat detail transaksi dibatalkan / dihapus
    console.log('3. Memeriksa dan memasang trigger restorasi stok saat transaksi dibatalkan...');
    await connection.query('DROP TRIGGER IF EXISTS trg_restore_stock_on_transaction_detail_delete');
    await connection.query(`
      CREATE TRIGGER trg_restore_stock_on_transaction_detail_delete
      AFTER DELETE ON transactions_detail
      FOR EACH ROW
      BEGIN
        IF OLD.product_id IS NOT NULL THEN
          UPDATE product 
          SET stock = stock + OLD.quantity 
          WHERE id = OLD.product_id;
        END IF;
      END
    `);
    console.log('-> Trigger trg_restore_stock_on_transaction_detail_delete berhasil dipasang.');

    // 4. Update data produk yang min_stock-nya masih NULL atau 0 menjadi 5 sebagai nilai wajar default
    await connection.query(
      'UPDATE product SET min_stock = 5 WHERE min_stock IS NULL OR min_stock = 0'
    );
    console.log('-> Inisialisasi default min_stock = 5 untuk seluruh produk yang ada selesai.');

    console.log('=== MIGRASI SELESAI DENGAN SUKSES! ===');
  } catch (err) {
    console.error('MIGRASI GAGAL:', err);
    throw err;
  } finally {
    connection.release();
    await pool.end();
  }
}

migrate().catch((err) => {
  console.error(err);
  process.exit(1);
});
