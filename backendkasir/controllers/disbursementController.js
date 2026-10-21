const Disbursement = require('../models/disbursement');

class DisbursementController {
  /**
   * GET /api/disbursement/reconciliation
   * Matriks Rekonsiliasi Real-time Kasir Pusat vs Akumulasi Omzet Mitra Stan
   */
  static async getReconciliation(req, res) {
    try {
      const data = await Disbursement.getReconciliationMatrix();
      res.json({
        success: true,
        message: 'Data matriks rekonsiliasi kasir pusat berhasil diambil',
        data
      });
    } catch (error) {
      console.error('Error in getReconciliation:', error);
      res.status(500).json({ success: false, error: error.message });
    }
  }

  /**
   * GET /api/disbursement/stans
   * Daftar seluruh stan dengan saldo unsettled dan status siap cair
   */
  static async getStanSettlementList(req, res) {
    try {
      const matrix = await Disbursement.getReconciliationMatrix();
      res.json({
        success: true,
        data: matrix.stans
      });
    } catch (error) {
      console.error('Error in getStanSettlementList:', error);
      res.status(500).json({ success: false, error: error.message });
    }
  }

  /**
   * GET /api/disbursement/stan/:userId
   * Detail keuangan, rekening, dan riwayat pencairan stan tertentu
   */
  static async getStanDisbursementDetail(req, res) {
    try {
      const userId = parseInt(req.params.userId, 10);
      if (isNaN(userId)) {
        return res.status(400).json({ success: false, error: 'User ID tidak valid' });
      }

      const data = await Disbursement.getStanDisbursementDetail(userId);
      if (!data) {
        return res.status(404).json({ success: false, error: 'Mitra stan tidak ditemukan' });
      }

      res.json({
        success: true,
        data
      });
    } catch (error) {
      console.error('Error in getStanDisbursementDetail:', error);
      res.status(500).json({ success: false, error: error.message });
    }
  }

  /**
   * POST /api/disbursement/process
   * Memproses pencairan dana (Disbursement / Auto-Settlement)
   * Body:
   * - stan_id: number atau 'all' (untuk batch)
   * - payment_reference: string (opsional no ref transfer)
   * - transfer_method: string ('transfer_bank', 'qris_transfer', 'ewallet', 'cash')
   * - notes: string (opsional catatan)
   * - disbursed_by: number (opsional ID kasir)
   */
  static async processDisbursement(req, res) {
    try {
      const {
        stan_id,
        is_batch,
        payment_reference,
        transfer_method,
        notes,
        disbursed_by
      } = req.body;

      if (is_batch === true || stan_id === 'all') {
        const result = await Disbursement.executeBatchDisbursement({
          transferMethod: transfer_method || 'transfer_bank',
          paymentReference: payment_reference,
          notes,
          disbursedBy: disbursed_by
        });

        return res.json({
          success: true,
          message: `Berhasil melakukan batch auto-settlement untuk ${result.batch_count} mitra stan.`,
          data: result
        });
      }

      const targetStanId = parseInt(stan_id, 10);
      if (isNaN(targetStanId)) {
        return res.status(400).json({
          success: false,
          error: 'ID mitra stan (stan_id) harus disertakan.'
        });
      }

      const result = await Disbursement.executeDisbursement({
        stanId: targetStanId,
        paymentReference: payment_reference,
        transferMethod: transfer_method || 'transfer_bank',
        notes,
        disbursedBy: disbursed_by
      });

      res.json({
        success: true,
        message: `Pencairan dana untuk stan "${result.stan_name}" berhasil diproses.`,
        data: result
      });
    } catch (error) {
      console.error('Error in processDisbursement:', error);
      res.status(400).json({ success: false, error: error.message });
    }
  }

  /**
   * GET /api/disbursement/history
   * Riwayat pencairan dana
   */
  static async getHistory(req, res) {
    try {
      const filters = {};
      if (req.query.stan_id) filters.stan_id = parseInt(req.query.stan_id, 10);
      if (req.query.status) filters.status = req.query.status;

      const data = await Disbursement.getHistory(filters);
      res.json({
        success: true,
        data
      });
    } catch (error) {
      console.error('Error in getHistory:', error);
      res.status(500).json({ success: false, error: error.message });
    }
  }

  /**
   * GET /api/disbursement/account/:userId
   * Mengambil data rekening pencairan stan
   */
  static async getAccount(req, res) {
    try {
      const userId = parseInt(req.params.userId, 10);
      if (isNaN(userId)) {
        return res.status(400).json({ success: false, error: 'User ID tidak valid' });
      }

      const account = await Disbursement.getAccount(userId);
      res.json({
        success: true,
        data: account
      });
    } catch (error) {
      console.error('Error in getAccount:', error);
      res.status(500).json({ success: false, error: error.message });
    }
  }

  /**
   * POST /api/disbursement/account
   * Menyimpan / memperbarui rekening dan tarif komisi stan
   * Body:
   * - user_id: number
   * - bank_name: string
   * - account_number: string
   * - account_name: string
   * - commission_rate: number (opsional, default 5.0)
   */
  static async saveAccount(req, res) {
    try {
      const { user_id, bank_name, account_number, account_name, commission_rate } = req.body;
      const targetUserId = parseInt(user_id, 10);

      if (isNaN(targetUserId) || !bank_name || !account_number || !account_name) {
        return res.status(400).json({
          success: false,
          error: 'Parameter user_id, bank_name, account_number, dan account_name wajib diisi.'
        });
      }

      const rate = commission_rate !== undefined ? parseFloat(commission_rate) : 5.0;

      const result = await Disbursement.upsertAccount({
        userId: targetUserId,
        bankName: bank_name,
        accountNumber: account_number,
        accountName: account_name,
        commissionRate: rate
      });

      res.json({
        success: true,
        message: 'Data rekening pencairan stan berhasil disimpan.',
        data: result
      });
    } catch (error) {
      console.error('Error in saveAccount:', error);
      res.status(500).json({ success: false, error: error.message });
    }
  }
}

module.exports = DisbursementController;
