const pool = require('../database/db');
const Transaksi = require('../models/transaksi');
const XenditService = require('../services/xenditService');

class PaymentController {
  /**
   * Informasi mode payment gateway yang aktif (xendit_sandbox / xendit_live / simulator)
   * GET /api/payment/config
   */
  static async getConfig(req, res) {
    res.status(200).json({
      success: true,
      provider: XenditService.isEnabled() ? 'xendit' : 'simulator',
      mode: XenditService.getModeLabel(),
      is_sandbox: XenditService.isEnabled() ? XenditService.isSandbox() : true
    });
  }

  /**
   * Membuat tagihan pembayaran digital (QRIS Dinamis via Xendit atau Simulator)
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
        'SELECT id, token, total, status, customer_name, payment_method, payment_status, payment_reference FROM transactions WHERE token = ?',
        [token]
      );

      if (rows.length === 0) {
        return res.status(404).json({ error: 'Transaksi tidak ditemukan' });
      }

      const tx = rows[0];
      if (tx.status === 'success' || tx.payment_status === 'settlement') {
        return res.status(400).json({ error: 'Transaksi ini sudah lunas' });
      }

      const selectedMethod = (payment_method || 'qris').toLowerCase();
      const finalAmount = amount ? Number(amount) : Number(tx.total);
      const referenceId = `PAY-${selectedMethod.toUpperCase()}-${tx.token}-${Date.now().toString().slice(-4)}`;
      const expiryDate = new Date(Date.now() + 15 * 60 * 1000); // 15 menit

      let qrPayload = '';
      let storedReference = referenceId;
      let gatewayMode = 'simulator';

      if (XenditService.isEnabled() && selectedMethod === 'qris') {
        const xenditQr = await XenditService.createDynamicQris({
          referenceId,
          amount: finalAmount,
          expiresAt: expiryDate.toISOString()
        });

        qrPayload = xenditQr.qr_string;
        storedReference = xenditQr.id || referenceId;
        gatewayMode = XenditService.getModeLabel();
      } else {
        // Fallback: payload string QRIS simulator lokal
        qrPayload = `00020101021226580016ID.CO.KASIR.WWW0118936009990000000001520454995303360540${finalAmount.toFixed(0)}5802ID5919KASIR TERPUSAT UMK6007JAKARTA62${(referenceId.length + 4).toString().padStart(2, '0')}01${referenceId.length.toString().padStart(2, '0')}${referenceId}6304ABCD`;
      }

      // Generator URL gambar QR Code dari payload string QRIS
      const qrImageUrl = `https://api.qrserver.com/v1/create-qr-code/?size=350x350&data=${encodeURIComponent(qrPayload)}`;

      // Simpan metode pembayaran dan referensi (qr_id Xendit atau PAY-... simulator)
      await connection.execute(
        'UPDATE transactions SET payment_method = ?, payment_reference = ?, payment_status = ? WHERE id = ?',
        [selectedMethod, storedReference, 'pending', tx.id]
      );

      res.status(200).json({
        success: true,
        message: `Tagihan pembayaran ${selectedMethod.toUpperCase()} berhasil dibuat (${gatewayMode})`,
        data: {
          token: tx.token,
          transaction_id: tx.id,
          payment_method: selectedMethod,
          payment_reference: storedReference,
          gateway_reference_id: referenceId,
          gateway_mode: gatewayMode,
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
      res.status(error.statusCode || 500).json({ error: error.message });
    }
  }

  /**
   * Mengecek status pembayaran digital (polling dari client + sinkronisasi Xendit API)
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

      let tx = rows[0];
      let isPaid = tx.status === 'success' || tx.payment_status === 'settlement';

      // Jika belum lunas di DB lokal & transaksi memakai QRIS Xendit, cek langsung ke Xendit API
      if (!isPaid && XenditService.isEnabled() && tx.payment_reference && tx.payment_reference.startsWith('qr_')) {
        try {
          const paymentsRes = await XenditService.getQrisPayments(tx.payment_reference);
          const payments = Array.isArray(paymentsRes.data) ? paymentsRes.data : [];
          const succeeded = payments.find((p) => {
            const st = (p.status || '').toUpperCase();
            return st === 'SUCCEEDED' || st === 'COMPLETED';
          });

          if (succeeded) {
            await Transaksi.payTransaction(tx.token, {
              paymentMethod: 'qris',
              paymentReference: succeeded.id || tx.payment_reference
            });
            const [updatedRows] = await connection.execute(
              'SELECT id, token, total, status, payment_method, payment_status, payment_reference, paid_at FROM transactions WHERE token = ?',
              [token]
            );
            if (updatedRows.length > 0) {
              tx = updatedRows[0];
            }
            isPaid = true;
          }
        } catch (pollErr) {
          console.warn('Xendit QRIS status check skipped:', pollErr.message);
        }
      }

      res.status(200).json({
        token: tx.token,
        status: isPaid ? 'paid' : 'sent',
        payment_status: tx.payment_status || (isPaid ? 'settlement' : 'pending'),
        payment_method: tx.payment_method || 'cash',
        payment_reference: tx.payment_reference,
        gateway_mode: XenditService.getModeLabel(),
        is_paid: isPaid,
        paid_at: tx.paid_at
      });
    } catch (error) {
      console.error('Error check payment status:', error);
      res.status(500).json({ error: error.message });
    }
  }

  /**
   * Simulasi Pembayaran Sukses (Xendit Sandbox Simulate API atau Simulator Lokal)
   * POST /api/payment/simulate-success
   */
  static async simulateSuccess(req, res) {
    try {
      const { token, payment_method, payment_reference } = req.body || {};

      if (!token) {
        return res.status(400).json({ error: 'Token transaksi wajib diisi' });
      }

      const [rows] = await pool.execute(
        'SELECT id, token, total, payment_reference FROM transactions WHERE token = ? LIMIT 1',
        [token]
      );

      if (rows.length === 0) {
        return res.status(404).json({ error: 'Transaksi tidak ditemukan untuk diproses' });
      }

      const tx = rows[0];
      let finalReference = payment_reference || tx.payment_reference || null;

      // Jika di mode Xendit Sandbox dan memiliki qr_id resmi, tembak API simulate Xendit
      if (
        XenditService.isEnabled() &&
        XenditService.isSandbox() &&
        finalReference &&
        finalReference.startsWith('qr_')
      ) {
        const simRes = await XenditService.simulateQrisPayment({
          qrId: finalReference,
          amount: Number(tx.total)
        });
        if (simRes && simRes.id) {
          finalReference = simRes.id;
        }
      }

      const result = await Transaksi.payTransaction(token, {
        paymentMethod: payment_method || 'qris',
        paymentReference: finalReference
      });

      if (result.affectedRows === 0) {
        return res.status(404).json({ error: 'Transaksi tidak ditemukan untuk diproses' });
      }

      res.status(200).json({
        success: true,
        message: XenditService.isEnabled()
          ? 'Pembayaran QRIS berhasil disimulasikan dan diverifikasi via Xendit Sandbox'
          : 'Pembayaran digital berhasil diverifikasi oleh gateway simulator lokal',
        gateway_mode: XenditService.getModeLabel(),
        token: token,
        status: 'paid',
        payment_method: result.paymentMethod,
        payment_reference: result.paymentReference
      });
    } catch (error) {
      console.error('Error simulate payment success:', error);
      res.status(error.statusCode || 500).json({ error: error.message });
    }
  }

  /**
   * Webhook callback dari Payment Gateway (Xendit QRIS, Xendit Payouts v2, maupun Midtrans)
   * POST /api/payment/webhook
   */
  static async webhook(req, res) {
    try {
      if (!XenditService.verifyWebhookToken(req)) {
        return res.status(401).json({ error: 'Invalid webhook callback token' });
      }

      const body = req.body || {};
      const event = (body.event || '').toLowerCase();
      const data = body.data && typeof body.data === 'object' ? body.data : body;

      // 1. Webhook Xendit Payouts v2 (Disbursement ke rekening kantin)
      if (event.startsWith('payout.')) {
        const payoutRef = data.reference_id;
        const payoutStatus = (data.status || '').toUpperCase();
        if (payoutRef) {
          let localStatus = 'processing';
          if (payoutStatus === 'SUCCEEDED') localStatus = 'completed';
          if (payoutStatus === 'FAILED' || payoutStatus === 'CANCELLED' || payoutStatus === 'REVERSED') {
            localStatus = 'failed';
          }
          await pool.execute(
            'UPDATE disbursements SET status = ? WHERE disbursement_code = ?',
            [localStatus, payoutRef]
          );
          return res.status(200).json({ status: 'OK', message: `Payout ${payoutRef} updated to ${localStatus}` });
        }
      }

      // 2. Webhook Xendit QRIS (qr.payment)
      if (event === 'qr.payment' || data.qr_code_id || data.qr_id) {
        const qrStatus = (data.status || '').toUpperCase();
        const qrId = data.qr_code_id || data.qr_id;
        const refId = data.reference_id || '';

        if (['SUCCEEDED', 'COMPLETED'].includes(qrStatus)) {
          let targetToken = null;
          if (qrId) {
            const [qrRows] = await pool.execute(
              'SELECT token FROM transactions WHERE payment_reference = ? LIMIT 1',
              [qrId]
            );
            if (qrRows.length > 0) targetToken = qrRows[0].token;
          }

          // Fallback ekstrak token dari reference_id (PAY-QRIS-<TOKEN>-<4DIGIT>)
          if (!targetToken && refId.startsWith('PAY-')) {
            const parts = refId.split('-');
            if (parts.length >= 4) {
              targetToken = parts.slice(2, -1).join('-');
            }
          }

          if (targetToken) {
            await Transaksi.payTransaction(targetToken, {
              paymentMethod: 'qris',
              paymentReference: data.id || qrId || refId
            });
            return res.status(200).json({ status: 'OK', message: 'Xendit QRIS payment settled successfully' });
          }
        }

        return res.status(200).json({ status: 'IGNORED', message: `QRIS event status ${qrStatus} handled` });
      }

      // 3. Fallback kompatibilitas Midtrans / Generic webhook
      const orderId = body.order_id || body.external_id || body.token;
      const txStatus = (body.transaction_status || body.status || '').toLowerCase();
      const paymentType = body.payment_type || body.payment_method || 'qris';

      if (!orderId) {
        return res.status(400).json({ error: 'Missing order_id / token in webhook body' });
      }

      if (['settlement', 'capture', 'success', 'paid', 'completed', 'succeeded'].includes(txStatus)) {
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
