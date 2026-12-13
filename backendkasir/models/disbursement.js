const pool = require('../database/db');
const XenditService = require('../services/xenditService');

class Disbursement {
  /**
   * Menghitung Matriks Rekonsiliasi Real-Time Kasir Pusat vs Stan
   * Menjamin Zero-Discrepancy (Total Kasir = Total Omzet Stan = Net Stan + Komisi Pengelola)
   */
  static async getReconciliationMatrix() {
    const connection = await pool.getConnection();
    try {
      // 1. Total Uang Masuk yang Diterima Kasir Pusat (Transaksi Lunas)
      const [cashierRows] = await connection.execute(`
        SELECT 
          COALESCE(SUM(total), 0) AS total_cashier_in,
          COUNT(*) AS total_paid_transactions
        FROM transactions 
        WHERE (status = 'success' OR payment_status = 'settlement')
      `);
      const totalCashierIn = parseFloat(cashierRows[0]?.total_cashier_in || 0);
      const totalPaidTransactions = parseInt(cashierRows[0]?.total_paid_transactions || 0, 10);

      // 2. Akumulasi Omzet & Komisi per Stan
      const [stanRows] = await connection.execute(`
        SELECT 
          u.id AS stan_id,
          u.username AS stan_name,
          u.email AS stan_email,
          COALESCE(da.bank_name, 'BCA') AS bank_name,
          COALESCE(da.account_number, '-') AS account_number,
          COALESCE(da.account_name, u.username) AS account_name,
          COALESCE(da.commission_rate, 5.0) AS commission_rate,
          -- Total Gross Omzet
          COALESCE(SUM(td.subtotal), 0) AS gross_omzet,
          -- Belum dicairkan (Unsettled)
          COALESCE(SUM(CASE WHEN td.disbursement_id IS NULL THEN td.subtotal ELSE 0 END), 0) AS unsettled_gross,
          -- Sudah dicairkan (Disbursed)
          COALESCE(SUM(CASE WHEN td.disbursement_id IS NOT NULL THEN td.subtotal ELSE 0 END), 0) AS disbursed_gross
        FROM users u
        LEFT JOIN disbursement_accounts da ON u.id = da.user_id
        LEFT JOIN (
          transactions_detail td
          JOIN transactions t ON td.token = t.token AND (t.status = 'success' OR t.payment_status = 'settlement')
        ) ON u.id = td.user_id
        WHERE u.role = 'kantin'
        GROUP BY u.id, u.username, u.email, da.bank_name, da.account_number, da.account_name, da.commission_rate
        ORDER BY u.id ASC
      `);

      let totalStanGross = 0;
      let totalCommission = 0;
      let totalNetDue = 0;
      let totalPendingSettlement = 0;
      let totalDisbursed = 0;

      const stanSummaries = stanRows.map((row) => {
        const rate = parseFloat(row.commission_rate || 5.0);
        const gross = parseFloat(row.gross_omzet || 0);
        const comm = Math.round(gross * (rate / 100));
        const net = gross - comm;

        const unsettledGross = parseFloat(row.unsettled_gross || 0);
        const unsettledComm = Math.round(unsettledGross * (rate / 100));
        const unsettledNet = unsettledGross - unsettledComm;

        const disbursedGross = parseFloat(row.disbursed_gross || 0);
        const disbursedComm = Math.round(disbursedGross * (rate / 100));
        const disbursedNet = disbursedGross - disbursedComm;

        totalStanGross += gross;
        totalCommission += comm;
        totalNetDue += net;
        totalPendingSettlement += unsettledNet;
        totalDisbursed += disbursedNet;

        return {
          stan_id: row.stan_id,
          stan_name: row.stan_name,
          stan_email: row.stan_email,
          bank_name: row.bank_name,
          account_number: row.account_number,
          account_name: row.account_name,
          commission_rate: rate,
          gross_omzet: gross,
          commission_amount: comm,
          net_amount: net,
          unsettled_gross: unsettledGross,
          unsettled_commission: unsettledComm,
          unsettled_net: unsettledNet,
          disbursed_gross: disbursedGross,
          disbursed_net: disbursedNet,
          can_disburse: unsettledNet > 0
        };
      });

      // 3. Rekonsiliasi, deteksi selisih, dan cek saldo penampung pusat (Xendit Balance)
      const discrepancy = totalCashierIn - totalStanGross;
      const isBalanced = Math.abs(discrepancy) < 0.01;
      const holdingBalance = Math.max(0, totalCashierIn - totalDisbursed);

      let xenditBalance = null;
      if (XenditService.isEnabled()) {
        try {
          const balRes = await XenditService.getBalance();
          if (balRes && balRes.balance !== undefined && balRes.balance !== null) {
            xenditBalance = Math.round(Number(balRes.balance));
          }
        } catch (balErr) {
          console.warn('Gagal mengambil saldo Xendit Balance:', balErr.message);
        }
      }

      return {
        total_cashier_in: totalCashierIn,
        total_paid_transactions: totalPaidTransactions,
        total_stan_gross: totalStanGross,
        total_commission: totalCommission,
        total_net_due: totalNetDue,
        total_pending_settlement: totalPendingSettlement,
        total_disbursed: totalDisbursed,
        discrepancy: discrepancy,
        is_balanced: isBalanced,
        gateway_info: {
          provider: XenditService.isEnabled() ? 'xendit' : 'simulator',
          mode: XenditService.getModeLabel(),
          holding_account_name: XenditService.isEnabled()
            ? (XenditService.isSandbox()
                ? 'Xendit Balance (Test Mode / Sandbox)'
                : 'Xendit Merchant Balance (Live)')
            : 'Penampung Kasir Pusat (Simulator Lokal)',
          holding_balance: holdingBalance,
          xendit_balance: xenditBalance
        },
        stans: stanSummaries
      };
    } finally {
      connection.release();
    }
  }

  /**
   * Mengambil Detail Keuangan & Rekening Stan Tertentu
   */
  static async getStanDisbursementDetail(stanId) {
    const connection = await pool.getConnection();
    try {
      const [userRows] = await connection.execute(`
        SELECT u.id, u.username, u.email,
          COALESCE(da.bank_name, 'BCA') AS bank_name,
          COALESCE(da.account_number, '-') AS account_number,
          COALESCE(da.account_name, u.username) AS account_name,
          COALESCE(da.commission_rate, 5.0) AS commission_rate
        FROM users u
        LEFT JOIN disbursement_accounts da ON u.id = da.user_id
        WHERE u.id = ? AND u.role = 'kantin'
        LIMIT 1
      `, [stanId]);

      if (userRows.length === 0) {
        return null;
      }
      const stan = userRows[0];
      const rate = parseFloat(stan.commission_rate || 5.0);

      // Hitung Unsettled & Disbursed
      const [sumRows] = await connection.execute(`
        SELECT 
          COALESCE(SUM(td.subtotal), 0) AS total_gross,
          COALESCE(SUM(CASE WHEN td.disbursement_id IS NULL THEN td.subtotal ELSE 0 END), 0) AS unsettled_gross,
          COALESCE(SUM(CASE WHEN td.disbursement_id IS NOT NULL THEN td.subtotal ELSE 0 END), 0) AS disbursed_gross
        FROM transactions_detail td
        JOIN transactions t ON td.token = t.token
        WHERE td.user_id = ? AND (t.status = 'success' OR t.payment_status = 'settlement')
      `, [stanId]);

      const totalGross = parseFloat(sumRows[0]?.total_gross || 0);
      const unsettledGross = parseFloat(sumRows[0]?.unsettled_gross || 0);
      const disbursedGross = parseFloat(sumRows[0]?.disbursed_gross || 0);

      const unsettledComm = Math.round(unsettledGross * (rate / 100));
      const unsettledNet = unsettledGross - unsettledComm;

      const disbursedComm = Math.round(disbursedGross * (rate / 100));
      const disbursedNet = disbursedGross - disbursedComm;

      // Riwayat Pencairan Stan ini
      const [historyRows] = await connection.execute(`
        SELECT * FROM disbursements 
        WHERE stan_id = ? 
        ORDER BY disbursed_at DESC
      `, [stanId]);

      return {
        stan_id: stan.id,
        stan_name: stan.username,
        stan_email: stan.email,
        account: {
          bank_name: stan.bank_name,
          account_number: stan.account_number,
          account_name: stan.account_name,
          commission_rate: rate
        },
        financials: {
          total_gross: totalGross,
          unsettled_gross: unsettledGross,
          unsettled_commission: unsettledComm,
          unsettled_net: unsettledNet,
          disbursed_gross: disbursedGross,
          disbursed_commission: disbursedComm,
          disbursed_net: disbursedNet,
          can_disburse: unsettledNet > 0
        },
        history: historyRows
      };
    } finally {
      connection.release();
    }
  }

  /**
   * Eksekusi Pencairan Dana (Disbursement) untuk 1 Stan
   */
  static async executeDisbursement({
    stanId,
    paymentReference = null,
    transferMethod = 'transfer_bank',
    notes = null,
    disbursedBy = null
  }) {
    const connection = await pool.getConnection();
    try {
      await connection.beginTransaction();

      // 1. Ambil data rekening & komisi stan
      const [accRows] = await connection.execute(`
        SELECT u.username,
          COALESCE(da.bank_name, 'BCA') AS bank_name,
          COALESCE(da.account_number, '-') AS account_number,
          COALESCE(da.account_name, u.username) AS account_name,
          COALESCE(da.commission_rate, 5.0) AS commission_rate
        FROM users u
        LEFT JOIN disbursement_accounts da ON u.id = da.user_id
        WHERE u.id = ? AND u.role = 'kantin'
        LIMIT 1
      `, [stanId]);

      if (accRows.length === 0) {
        throw new Error('Data mitra stan tidak ditemukan.');
      }
      const acc = accRows[0];
      const rate = parseFloat(acc.commission_rate || 5.0);

      // 2. Ambil seluruh item transactions_detail milik stan ini yang belum dicairkan
      const [detailRows] = await connection.execute(`
        SELECT td.id, td.subtotal 
        FROM transactions_detail td
        JOIN transactions t ON td.token = t.token
        WHERE td.user_id = ? 
          AND td.disbursement_id IS NULL 
          AND (t.status = 'success' OR t.payment_status = 'settlement')
        FOR UPDATE
      `, [stanId]);

      if (detailRows.length === 0) {
        throw new Error('Tidak ada saldo unsettled yang dapat dicairkan untuk stan ini.');
      }

      let grossAmount = 0;
      for (const d of detailRows) {
        grossAmount += parseFloat(d.subtotal || 0);
      }

      if (grossAmount <= 0) {
        throw new Error('Nominal omzet yang belum dicairkan harus lebih dari 0.');
      }

      const commissionAmount = Math.round(grossAmount * (rate / 100));
      const netAmount = grossAmount - commissionAmount;

      // 3. Buat kode disbursement unik & eksekusi transfer via Xendit Payouts (jika aktif)
      const randomSuffix = Math.floor(1000 + Math.random() * 9000);
      const disbursementCode = `DSB-${Date.now().toString().slice(-8)}-${stanId}-${randomSuffix}`;
      let pRef = paymentReference || `TRF-${acc.bank_name}-${Date.now().toString().slice(-6)}`;
      let dsbStatus = 'completed';
      let gatewayMode = 'simulator';
      let gatewayPayoutId = null;

      if (XenditService.isEnabled() && (transferMethod || '').toLowerCase() !== 'cash') {
        const cleanAccNum = String(acc.account_number || '').trim();
        if (!cleanAccNum || cleanAccNum === '-') {
          throw new Error(`Mitra stan "${acc.username}" belum mengisi nomor rekening tujuan pencairan.`);
        }

        const payoutRes = await XenditService.createPayout({
          referenceId: disbursementCode,
          bankName: acc.bank_name,
          accountNumber: cleanAccNum,
          accountHolderName: acc.account_name,
          amount: netAmount,
          description: notes || `Pencairan bagi hasil ${acc.username} (${disbursementCode})`
        });

        gatewayMode = XenditService.getModeLabel();
        gatewayPayoutId = payoutRes.id || null;
        if (gatewayPayoutId) {
          pRef = gatewayPayoutId;
        }
        const remoteStatus = (payoutRes.status || '').toUpperCase();
        if (remoteStatus === 'FAILED' || remoteStatus === 'CANCELLED') {
          throw new Error(`Transfer Xendit gagal dengan status: ${remoteStatus}`);
        }
        dsbStatus = (remoteStatus === 'SUCCEEDED' || XenditService.isSandbox()) ? 'completed' : 'processing';
      }

      // 4. Masukkan ke tabel disbursements
      const [dsbResult] = await connection.execute(`
        INSERT INTO disbursements (
          disbursement_code, stan_id, gross_amount, commission_rate, commission_amount,
          net_amount, bank_name, account_number, account_name, status,
          payment_reference, transfer_method, notes, disbursed_by, disbursed_at, created_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW(), NOW())
      `, [
        disbursementCode,
        stanId,
        grossAmount,
        rate,
        commissionAmount,
        netAmount,
        acc.bank_name,
        acc.account_number,
        acc.account_name,
        dsbStatus,
        pRef,
        transferMethod,
        notes,
        disbursedBy
      ]);

      const disbursementId = dsbResult.insertId;

      // 5. Tautkan item transactions_detail dengan disbursement_id
      await connection.execute(`
        UPDATE transactions_detail td
        JOIN transactions t ON td.token = t.token
        SET td.disbursement_id = ?
        WHERE td.user_id = ? 
          AND td.disbursement_id IS NULL
          AND (t.status = 'success' OR t.payment_status = 'settlement')
      `, [disbursementId, stanId]);

      await connection.commit();

      return {
        id: disbursementId,
        disbursement_code: disbursementCode,
        stan_id: stanId,
        stan_name: acc.username,
        gross_amount: grossAmount,
        commission_rate: rate,
        commission_amount: commissionAmount,
        net_amount: netAmount,
        bank_name: acc.bank_name,
        account_number: acc.account_number,
        account_name: acc.account_name,
        payment_reference: pRef,
        transfer_method: transferMethod,
        status: dsbStatus,
        gateway_mode: gatewayMode,
        gateway_payout_id: gatewayPayoutId,
        items_count: detailRows.length
      };
    } catch (err) {
      await connection.rollback();
      throw err;
    } finally {
      connection.release();
    }
  }

  /**
   * Eksekusi Batch Auto-Settlement untuk Seluruh Mitra Stan yang Memiliki Saldo Siap Cair
   */
  static async executeBatchDisbursement({
    transferMethod = 'transfer_bank',
    paymentReference = null,
    notes = null,
    disbursedBy = null
  }) {
    const matrix = await this.getReconciliationMatrix();
    const eligibleStans = matrix.stans.filter((s) => s.can_disburse);

    if (eligibleStans.length === 0) {
      throw new Error('Tidak ada mitra stan yang memiliki saldo unsettled untuk dicairkan.');
    }

    const results = [];
    for (const stan of eligibleStans) {
      const res = await this.executeDisbursement({
        stanId: stan.stan_id,
        paymentReference: paymentReference ? `${paymentReference}-${stan.stan_id}` : null,
        transferMethod,
        notes: notes ? `${notes} (Batch)` : 'Batch Auto-Settlement Otomatis',
        disbursedBy
      });
      results.push(res);
    }

    return {
      batch_count: results.length,
      total_disbursed_net: results.reduce((sum, r) => sum + r.net_amount, 0),
      disbursements: results
    };
  }

  /**
   * Riwayat Seluruh Pencairan Dana
   */
  static async getHistory(filters = {}) {
    const connection = await pool.getConnection();
    try {
      let query = `
        SELECT 
          d.*,
          u.username AS stan_name,
          u.email AS stan_email
        FROM disbursements d
        JOIN users u ON d.stan_id = u.id
      `;
      const params = [];
      const conditions = [];

      if (filters.stan_id) {
        conditions.push('d.stan_id = ?');
        params.push(filters.stan_id);
      }
      if (filters.status) {
        conditions.push('d.status = ?');
        params.push(filters.status);
      }

      if (conditions.length > 0) {
        query += ' WHERE ' + conditions.join(' AND ');
      }
      query += ' ORDER BY d.disbursed_at DESC';

      const [rows] = await connection.execute(query, params);
      return rows;
    } finally {
      connection.release();
    }
  }

  /**
   * Simpan / Perbarui Rekening dan Tarif Komisi Stan
   */
  static async upsertAccount({
    userId,
    bankName,
    accountNumber,
    accountName,
    commissionRate = 5.0
  }) {
    const connection = await pool.getConnection();
    try {
      await connection.execute(`
        INSERT INTO disbursement_accounts (user_id, bank_name, account_number, account_name, commission_rate)
        VALUES (?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE
          bank_name = VALUES(bank_name),
          account_number = VALUES(account_number),
          account_name = VALUES(account_name),
          commission_rate = VALUES(commission_rate),
          updated_at = NOW()
      `, [userId, bankName, accountNumber, accountName, commissionRate]);

      return {
        user_id: userId,
        bank_name: bankName,
        account_number: accountNumber,
        account_name: accountName,
        commission_rate: commissionRate
      };
    } finally {
      connection.release();
    }
  }

  /**
   * Ambil Rekening Stan
   */
  static async getAccount(userId) {
    const connection = await pool.getConnection();
    try {
      const [rows] = await connection.execute(`
        SELECT * FROM disbursement_accounts WHERE user_id = ? LIMIT 1
      `, [userId]);
      return rows[0] || null;
    } finally {
      connection.release();
    }
  }
}

module.exports = Disbursement;
