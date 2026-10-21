const pool = require('../database/db');
const Transaksi = require('../models/transaksi');

class PaymentController {
  /**
   * Membuat tagihan pembayaran digital (QRIS Dinamis atau E-Wallet)
   * POST /api/payment/charge
   */
  static async createCharge(req, res) {
    try {
      const { token, payment_method, amount, customer_name } = req.body || {};

      if (!token) {
        return res.status(400).json({ error: 'Token transaksi wajib diisi' });
      }

      const connection = pool;
      const [rows] = await connection.execute(
        'SELECT id, token, total, status, customer_name, payment_method, payment_status FROM transactions WHERE token = ?',
        [token]
      );

      if (rows.length === 0) {
        return res.status(404).json({ error: 'Transaksi tidak ditemukan' });
      }

      const tx = rows[0];
      const selectedMethod = (payment_method || 'qris').toLowerCase();
      const finalAmount = amount ? Number(amount) : Number(tx.total);
      const referenceId = `PAY-${selectedMethod.toUpperCase()}-${tx.token}-${Date.now().toString().slice(-4)}`;
      const expiryDate = new Date(Date.now() + 15 * 60 * 1000); // 15 menit

      // Format payload string QRIS (Standar EMVCo / Simulator QRIS Nasional)
      const qrPayload = `00020101021226580016ID.CO.KASIR.WWW0118936009990000000001520454995303360540${finalAmount.toFixed(0)}5802ID5919KASIR TERPUSAT UMK6007JAKARTA62${(referenceId.length + 4).toString().padStart(2, '0')}01${referenceId.length.toString().padStart(2, '0')}${referenceId}6304ABCD`;

      // Generator URL gambar QR Code
      const qrImageUrl = `https://api.qrserver.com/v1/create-qr-code/?size=350x350&data=${encodeURIComponent(qrPayload)}`;

      // Update metode pembayaran dan referensi di database
      await connection.execute(
        'UPDATE transactions SET payment_method = ?, payment_reference = ?, payment_status = ? WHERE id = ?',
        [selectedMethod, referenceId, 'pending', tx.id]
      );

      res.status(200).json({
        success: true,
        message: `Tagihan pembayaran ${selectedMethod.toUpperCase()} berhasil dibuat`,
        data: {
          token: tx.token,
          transaction_id: tx.id,
          payment_method: selectedMethod,
          payment_reference: referenceId,
          amount: finalAmount,
          customer_name: customer_name || tx.customer_name || 'Pelanggan',
          qr_string: qrPayload,
          qr_image_url: qrImageUrl,
          expiry_time: expiryDate.toISOString(),
          payment_status: 'pending'
        }
      });
    } catch (error) {
      console.error('Error create payment charge:', error);
      res.status(500).json({ error: error.message });
    }
  }

  /**
   * Mengecek status pembayaran digital (polling dari client)
   * GET /api/payment/status/:token
   */
  static async checkStatus(req, res) {
    try {
      const { token } = req.params;
      const connection = pool;

      const [rows] = await connection.execute(
        'SELECT id, token, total, status, payment_method, payment_status, payment_reference, paid_at FROM transactions WHERE token = ?',
        [token]
      );

      if (rows.length === 0) {
        return res.status(404).json({ error: 'Transaksi tidak ditemukan' });
      }

      const tx = rows[0];
      const isPaid = tx.status === 'success' || tx.payment_status === 'settlement';

      res.status(200).json({
        token: tx.token,
        status: isPaid ? 'paid' : 'sent',
        payment_status: tx.payment_status || (isPaid ? 'settlement' : 'pending'),
        payment_method: tx.payment_method || 'cash',
        payment_reference: tx.payment_reference,
        is_paid: isPaid,
        paid_at: tx.paid_at
      });
    } catch (error) {
      console.error('Error check payment status:', error);
      res.status(500).json({ error: error.message });
    }
  }

  /**
   * Simulasi Pembayaran Sukses (Client / Simulator Callback)
   * POST /api/payment/simulate-success
   */
  static async simulateSuccess(req, res) {
    try {
      const { token, payment_method, payment_reference } = req.body || {};

      if (!token) {
        return res.status(400).json({ error: 'Token transaksi wajib diisi' });
      }

      const result = await Transaksi.payTransaction(token, {
        paymentMethod: payment_method || 'qris',
        paymentReference: payment_reference || null
      });

      if (result.affectedRows === 0) {
        return res.status(404).json({ error: 'Transaksi tidak ditemukan untuk diproses' });
      }

      res.status(200).json({
        success: true,
        message: 'Pembayaran digital berhasil diverifikasi oleh gateway (Settlement)',
        token: token,
        status: 'paid',
        payment_method: result.paymentMethod,
        payment_reference: result.paymentReference
      });
    } catch (error) {
      console.error('Error simulate payment success:', error);
      res.status(500).json({ error: error.message });
    }
  }

  /**
   * Webhook standard (kompatibel Midtrans / Xendit callback)
   * POST /api/payment/webhook
   */
  static async webhook(req, res) {
    try {
      const body = req.body || {};
      const orderId = body.order_id || body.external_id || body.token;
      const txStatus = (body.transaction_status || body.status || '').toLowerCase();
      const paymentType = body.payment_type || body.payment_method || 'qris';

      if (!orderId) {
        return res.status(400).json({ error: 'Missing order_id / token in webhook body' });
      }

      // Jika statusnya settlement, capture, atau success, update ke lunas
      if (['settlement', 'capture', 'success', 'paid', 'completed'].includes(txStatus)) {
        await Transaksi.payTransaction(orderId, {
          paymentMethod: paymentType,
          paymentReference: body.transaction_id || `WH-${Date.now()}`
        });
        return res.status(200).json({ status: 'OK', message: 'Payment settled successfully' });
      }

      res.status(200).json({ status: 'IGNORED', message: `Status ${txStatus} handled without action` });
    } catch (error) {
      console.error('Error processing webhook:', error);
      res.status(500).json({ error: error.message });
    }
  }
}

module.exports = PaymentController;
