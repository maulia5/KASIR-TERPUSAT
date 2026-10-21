const pool = require('./database/db');
const Produk = require('./models/produk');

async function testInventoryWarning() {
  console.log('=== MEMULAI TEST INTEGRASI INVENTORY MANAGEMENT & EARLY WARNING ===');
  const connection = await pool.getConnection();

  let testUserId = null;
  let testProductId = null;
  let testTxToken = `TEST-TX-${Date.now()}`;

  try {
    // 1. Ambil salah satu user kantin yang valid
    const [users] = await connection.query("SELECT id FROM users WHERE role = 'kantin' LIMIT 1");
    testUserId = users.length > 0 ? users[0].id : 1;

    // 2. Buat produk uji dengan stock = 6 dan min_stock = 5
    console.log('1. Membuat produk uji dengan stock = 6 dan min_stock = 5...');
    const testCode = `TEST-ITEM-${Date.now()}`;
    const createResult = await Produk.create(
      testCode,
      'Es Jeruk Peras Jumbo (Uji Stok)',
      7000,
      'Minuman segar uji sistem stok',
      'Minuman',
      6, // stock
      null,
      testUserId,
      5 // min_stock
    );
    testProductId = createResult.insertId;
    console.log(`-> Produk uji berhasil dibuat dengan ID: ${testProductId}, stok = 6, min_stock = 5.`);

    // 3. Verifikasi produk awal belum low-stock
    const initialProduct = await Produk.getById(testProductId);
    console.log(`-> Status awal produk: stock=${initialProduct.stock}, min_stock=${initialProduct.min_stock}, is_low_stock=${initialProduct.is_low_stock}`);
    if (initialProduct.is_low_stock !== 0) {
      throw new Error('Gagal: Produk awal seharusnya berstatus aman (is_low_stock = 0)');
    }

    // 4. Uji Pemotongan Stok Otomatis di Basis Data (via Trigger)
    console.log('2. Menguji pemotongan stok otomatis di basis data via transactions_detail (beli 2 porsi)...');
    // Buat transaksi induk
    await connection.execute(
      'INSERT INTO transactions (token, user_id, customer_name, total, payment_method, status, created_at) VALUES (?, ?, ?, ?, ?, ?, NOW())',
      [testTxToken, testUserId, 'Pelanggan Uji', 14000, 'cash', 'pending']
    );

    // Masukkan ke transactions_detail -> Trigger MySQL harus otomatis memotong stok
    await connection.execute(
      'INSERT INTO transactions_detail (token, product_id, product_name, quantity, price, subtotal, user_id) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [testTxToken, testProductId, 'Es Jeruk Peras Jumbo (Uji Stok)', 2, 7000, 14000, testUserId]
    );

    // Ambil data produk setelah trigger bekerja
    const deductedProduct = await Produk.getById(testProductId);
    console.log(`-> Stok setelah trigger pemotongan: stock=${deductedProduct.stock} (diharapkan 4), is_low_stock=${deductedProduct.is_low_stock}`);
    if (deductedProduct.stock !== 4) {
      throw new Error(`Gagal: Stok seharusnya 4 setelah dipotong 2, tetapi didapat ${deductedProduct.stock}`);
    }
    if (deductedProduct.is_low_stock !== 1) {
      throw new Error('Gagal: Produk seharusnya berstatus low_stock (1) karena 4 <= 5');
    }

    // 5. Uji Endpoint / Method getLowStock (Peringatan Dini)
    console.log('3. Menguji deteksi peringatan dini (getLowStock)...');
    const lowStockList = await Produk.getLowStock(testUserId);
    const foundInAlert = lowStockList.find(p => p.id === testProductId);
    if (!foundInAlert) {
      throw new Error('Gagal: Produk uji tidak ditemukan dalam daftar peringatan dini stok menipis');
    }
    console.log(`-> Produk terdeteksi dalam daftar peringatan dini! Defisit: ${foundInAlert.deficit}, Urgensi: ${foundInAlert.status_urgensi}`);

    // 6. Uji Aksi Cepat Restock
    console.log('4. Menguji aksi cepat restock (+10 porsi)...');
    const restockedProduct = await Produk.restock(testProductId, 10);
    console.log(`-> Stok setelah restock: ${restockedProduct.stock} (diharapkan 14).`);
    if (restockedProduct.stock !== 14) {
      throw new Error(`Gagal: Stok setelah restock seharusnya 14, didapat ${restockedProduct.stock}`);
    }

    // Verifikasi kembali: apakah status low_stock kembali normal
    const finalProduct = await Produk.getById(testProductId);
    console.log(`-> Status produk akhir: stock=${finalProduct.stock}, is_low_stock=${finalProduct.is_low_stock}`);
    if (finalProduct.is_low_stock !== 0) {
      throw new Error('Gagal: Produk seharusnya sudah tidak berstatus low_stock');
    }

    console.log('=== SEMUA PENGUJIAN INVENTORY & EARLY WARNING SUKSES 100%! ===');
  } catch (err) {
    console.error('TEST GAGAL:', err);
    throw err;
  } finally {
    // 7. Cleanup data uji
    console.log('5. Membersihkan data uji...');
    if (testTxToken) {
      await connection.query('DELETE FROM transactions WHERE token = ?', [testTxToken]);
    }
    if (testProductId) {
      await connection.query('DELETE FROM product WHERE id = ?', [testProductId]);
    }
    connection.release();
    await pool.end();
  }
}

testInventoryWarning().catch((err) => {
  console.error(err);
  process.exit(1);
});
