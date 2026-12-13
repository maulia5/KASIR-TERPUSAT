const Transaksi = require('../models/transaksi');
const User = require('../models/user');
const ExcelService = require('../services/excelService');
const pool = require('../database/db');

class TransaksiController {
  static async create(req, res) {
    try {
      const body = req.body || {};
      const {
        user_id,
        customer_name,
        product_name,
        quantity,
        unit_price,
        total_item,
        subtotal,
        diskon,
        discount,
        total,
        metode_pembayaran,
        payment_method,
        notes,
        items,
        status
      } = body;

      if (!user_id || total === undefined) {
        return res.status(400).json({
          error: 'Missing required fields',
          required: ['user_id', 'total']
        });
      }

      const user = await User.findById(user_id);
      if (!user) {
        return res.status(404).json({ error: 'User not found' });
      }

      const noTransaksi = `TRX-${Date.now()}`;
      const parsedQuantity = quantity !== undefined ? Number(quantity) : Number(total_item || 0);
      const parsedUnitPrice = unit_price !== undefined
        ? Number(unit_price)
        : parsedQuantity > 0
          ? Number(subtotal || total) / parsedQuantity
          : Number(total);
      const itemsJson = items ? JSON.stringify(items) : null;

      await Transaksi.create(
        noTransaksi,
        user_id,
        customer_name || user.username,
        product_name || (items ? 'Multiple items' : 'Order'),
        parsedQuantity,
        parsedUnitPrice,
        total_item || parsedQuantity,
        subtotal || parsedUnitPrice * parsedQuantity,
        discount ?? diskon ?? 0,
        total,
        payment_method || metode_pembayaran || 'cash',
        notes || null,
        itemsJson,
        (status || 'sent').toLowerCase()
      );

      res.status(201).json({
        message: 'Transaction created successfully',
        transaction_number: noTransaksi,
        status: (status || 'sent').toLowerCase()
      });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  static docs(req, res) {
    res.json({
      message: 'Transactions endpoints ready',
      routes: {
        list: { method: 'GET', path: '/api/transactions' },
        detail: { method: 'GET', path: '/api/transactions/:id' },
        create: {
          method: 'POST',
          path: '/api/transactions',
          body: ['user_id', 'customer_name', 'product_name', 'quantity', 'unit_price', 'total_item', 'subtotal', 'discount', 'total', 'payment_method', 'notes', 'items (array)', 'status']
        },
        updateStatus: {
          method: 'PUT',
          path: '/api/transactions/:id/status',
          body: ['status: draft|sent|paid|failed']
        },
        legacy: {
          list: '/api/transaksi',
          detail: '/api/transaksi/:id',
          create: '/api/transaksi',
          updateStatus: '/api/transaksi/:id/status'
        }
      }
    });
  }

  static async getAll(req, res) {
    try {
      const transactions = await Transaksi.getAll();
      res.status(200).json({ transactions });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  static async exportExcel(req, res) {
    try {
      const { startDate, endDate, status } = req.query || {};

      let sql = `
        SELECT 
          t.id, 
          t.token, 
          t.customer_name, 
          t.total, 
          t.payment_method, 
          t.payment_status, 
          t.status, 
          t.paid_at, 
          t.created_at, 
          COALESCE(td.product_name, 'Menu') as product_name, 
          COALESCE(td.quantity, 1) as quantity, 
          COALESCE(td.price, td.subtotal, t.total, 0) as price, 
          COALESCE(td.subtotal, t.total, 0) as subtotal, 
          COALESCE(td.user_id, t.user_id) as stan_id, 
          COALESCE(u.username, u_tx.username, 'Kantin') as stan_name 
        FROM transactions t 
        LEFT JOIN transactions_detail td ON t.token = td.token 
        LEFT JOIN users u ON td.user_id = u.id 
        LEFT JOIN users u_tx ON t.user_id = u_tx.id 
      `;

      const conditions = [];
      const params = [];

      if (startDate) {
        conditions.push('t.created_at >= ?');
        params.push(`${startDate} 00:00:00`);
      }
      if (endDate) {
        conditions.push('t.created_at <= ?');
        params.push(`${endDate} 23:59:59`);
      }
      if (status && status !== 'all') {
        const normStatus = status.toLowerCase();
        if (normStatus === 'paid' || normStatus === 'success') {
          conditions.push("(t.status = 'success' OR t.status = 'paid')");
        } else if (normStatus === 'pending' || normStatus === 'sent') {
          conditions.push("(t.status = 'pending' OR t.status = 'sent')");
        } else {
          conditions.push('t.status = ?');
          params.push(status);
        }
      }

      if (conditions.length > 0) {
        sql += ' WHERE ' + conditions.join(' AND ');
      }

      sql += ' ORDER BY t.created_at DESC, td.id ASC';

      const [rows] = await pool.execute(sql, params);

      const workbook = await ExcelService.generateTransaksiWorkbook(rows);

      const now = new Date();
      const datePart = `${now.getFullYear()}${String(now.getMonth() + 1).padStart(2, '0')}${String(now.getDate()).padStart(2, '0')}_${String(now.getHours()).padStart(2, '0')}${String(now.getMinutes()).padStart(2, '0')}`;
      const filename = `Laporan_Transaksi_KantinHub_${datePart}.xlsx`;

      res.setHeader(
        'Content-Type',
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
      );
      res.setHeader(
        'Content-Disposition',
        `attachment; filename="${filename}"`
      );

      await workbook.xlsx.write(res);
      res.end();
    } catch (error) {
      console.error('Error exporting transactions to Excel:', error);
      res.status(500).json({ error: error.message });
    }
  }

  static async getById(req, res) {
    try {
      const { id } = req.params;
      const transaction = await Transaksi.getById(id);

      if (!transaction) {
        return res.status(404).json({ error: 'Transaction not found' });
      }

      res.status(200).json({ transaction });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  static async updateStatus(req, res) {
    try {
      const { id } = req.params;
      const { status, payment_method } = req.body || {};

      if (!status) {
        return res.status(400).json({
          error: 'Missing required fields',
          required: ['status']
        });
      }

      const normalizedStatus = status.toString().toLowerCase();
      if (!['draft', 'sent', 'paid', 'failed'].includes(normalizedStatus)) {
        return res.status(400).json({
          error: 'Invalid status',
          allowed: ['draft', 'sent', 'paid', 'failed']
        });
      }

      const transaksi = await Transaksi.getById(id);
      if (!transaksi) {
        return res.status(404).json({ error: 'Transaction not found' });
      }

      await Transaksi.updateStatus(id, normalizedStatus, payment_method);
      res.status(200).json({
        message: 'Transaction status updated successfully',
        status: normalizedStatus,
        payment_method: payment_method || transaksi.payment_method
      });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  static async pay(req, res) {
    try {
      const { id } = req.params;
      const { payment_method, payment_reference } = req.body || {};

      const transaksi = await Transaksi.getById(id);
      if (!transaksi) {
        return res.status(404).json({ error: 'Transaction not found' });
      }

      const result = await Transaksi.payTransaction(id, {
        paymentMethod: payment_method || 'cash',
        paymentReference: payment_reference || null
      });

      res.status(200).json({
        message: 'Transaction paid successfully',
        status: 'paid',
        payment_method: result.paymentMethod,
        payment_reference: result.paymentReference
      });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  static async delete(req, res) {
    try {
      const { id } = req.params;
      const transaksi = await Transaksi.getById(id);

      if (!transaksi) {
        return res.status(404).json({ error: 'Transaction not found' });
      }

      await Transaksi.delete(id);
      res.status(200).json({ message: 'Transaction deleted successfully' });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  // ==========================================
  // API ENDPOINT UNTUK GABUNGIN PESANAN
  // ==========================================
  // Dipanggil ketika kasir menambahkan/menggabungkan menu makanan/minuman baru
  // ke dalam suatu token transaksi (no_transaksi) yang sudah aktif.
  static async append(req, res) {
    try {
      const { token } = req.params;
      const { items } = req.body || {};

      if (!token || !items || !Array.isArray(items)) {
        return res.status(400).json({
          error: 'Missing required fields',
          required: ['token', 'items (array)']
        });
      }

      const result = await Transaksi.appendItems(token, items);
      res.status(200).json({
        message: 'Items appended to transaction successfully',
        transaction_number: token,
        ...result
      });
    } catch (error) {
      res.status(550 || 500).json({ error: error.message });
    }
  }
}

module.exports = TransaksiController;
