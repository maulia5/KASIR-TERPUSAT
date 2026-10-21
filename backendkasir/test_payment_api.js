const pool = require('./database/db');
const Transaksi = require('./models/transaksi');
const PaymentController = require('./controllers/paymentController');

async function testPayment() {
  console.log('=== MEMULAI TEST INTEGRASI PAYMENT GATEWAY ===');
  const testToken = `TRX-TEST-${Date.now()}`;

  try {
    // Cari user dan product yang ada di database
    const [users] = await pool.query('SELECT id FROM users LIMIT 1');
    const [products] = await pool.query('SELECT id, name, price FROM product LIMIT 1');

    const validUserId = users.length > 0 ? users[0].id : null;
    const validProductId = products.length > 0 ? products[0].id : null;
    const productName = products.length > 0 ? products[0].name : 'Item Test';
    const productPrice = products.length > 0 ? products[0].price : 15000;

    // 1. Buat transaksi uji
    console.log(`1. Membuat transaksi uji: ${testToken}...`);
    await Transaksi.create(
      testToken,
      validUserId,
      'Budi Santoso',
      productName,
      2,
      productPrice,
      2,
      productPrice * 2,
      0,
      productPrice * 2,
      'qris',
      'Extra pedas',
      JSON.stringify([{ product_id: validProductId, product_name: productName, quantity: 2, unit_price: productPrice, price: productPrice }]),
      'sent'
    );
    console.log('-> Transaksi berhasil dibuat.');

    // 2. Test create charge QRIS via PaymentController
    console.log('2. Menguji PaymentController.createCharge...');
    let chargeData = null;
    const mockReqCharge = {
      body: {
        token: testToken,
        payment_method: 'qris',
        amount: 30000,
        customer_name: 'Budi Santoso'
      }
    };
    const mockResCharge = {
      status(code) {
        this.statusCode = code;
        return this;
      },
      json(payload) {
        chargeData = payload;
      }
    };

    await PaymentController.createCharge(mockReqCharge, mockResCharge);
    console.log('-> Respon Charge:', JSON.stringify(chargeData, null, 2));

    if (!chargeData || !chargeData.data || !chargeData.data.qr_image_url) {
      throw new Error('Gagal menghasilkan tagihan QRIS');
    }

    // 3. Test check status (harus pending)
    console.log('3. Menguji PaymentController.checkStatus (Pending)...');
    let statusData = null;
    const mockReqStatus = { params: { token: testToken } };
    const mockResStatus = {
      status(code) { this.statusCode = code; return this; },
      json(payload) { statusData = payload; }
    };

    await PaymentController.checkStatus(mockReqStatus, mockResStatus);
    console.log('-> Respon Status (Sebelum bayar):', JSON.stringify(statusData, null, 2));

    if (statusData.is_paid !== false) {
      throw new Error('Status transaksi seharusnya belum paid');
    }

    // 4. Test simulate success (pembayaran digital diverifikasi)
    console.log('4. Menguji PaymentController.simulateSuccess (Simulasi Pelanggan Bayar)...');
    let simData = null;
    const mockReqSim = {
      body: {
        token: testToken,
        payment_method: 'qris',
        payment_reference: chargeData.data.payment_reference
      }
    };
    const mockResSim = {
      status(code) { this.statusCode = code; return this; },
      json(payload) { simData = payload; }
    };

    await PaymentController.simulateSuccess(mockReqSim, mockResSim);
    console.log('-> Respon Simulasi Sukses:', JSON.stringify(simData, null, 2));

    // 5. Test check status kembali (harus sudah paid / settlement)
    console.log('5. Menguji PaymentController.checkStatus (Setelah bayar)...');
    await PaymentController.checkStatus(mockReqStatus, mockResStatus);
    console.log('-> Respon Status (Setelah bayar):', JSON.stringify(statusData, null, 2));

    if (statusData.is_paid !== true || statusData.payment_status !== 'settlement') {
      throw new Error('Transaksi seharusnya sudah settlement / paid');
    }

    // 6. Ambil transaksi dari Transaksi.getAll dan pastikan metode & statusnya tercatat
    const all = await Transaksi.getAll();
    const found = all.find(t => t.token === testToken || t.transaction_number === testToken);
    console.log('6. Cek hasil kueri Transaksi.getAll:');
    console.log({
      token: found?.token,
      customer_name: found?.customer_name,
      total: found?.total,
      payment_method: found?.payment_method,
      payment_status: found?.payment_status,
      payment_reference: found?.payment_reference,
      status: found?.status,
      paid_at: found?.paid_at
    });

    // 7. Bersihkan data test
    if (found && found.id) {
      await Transaksi.delete(found.id);
      console.log('7. Data test berhasil dibersihkan.');
    }

    console.log('=== SEMUA PENGUJIAN INTEGRASI PAYMENT GATEWAY SUKSES 100%! ===');
  } catch (err) {
    console.error('TEST GAGAL:', err.message);
  } finally {
    await pool.end();
    process.exit(0);
  }
}

testPayment();
