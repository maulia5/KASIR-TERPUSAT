// =================================================================
// BAGIAN ANALITIK & STATISTIK API SERVER
// =================================================================
// Controller ini menangani seluruh logika kalkulasi data analitik penjualan,
// performa produk terlaris, status stok barang, serta ringkasan summary dashboard.
const pool = require('../database/db');

class StatistikController {
  // Total penjualan hari ini
  static async getTotalHariIni(req, res) {
    try {
      const connection = await pool.getConnection();
      const [result] = await connection.execute(
        `SELECT SUM(total) as total_penjualan, COUNT(*) as jumlah_transaksi 
         FROM transactions 
         WHERE DATE(created_at) = CURDATE() AND status = 'success'`
      );
      connection.release();
      
      res.json({
        total_penjualan: result[0]?.total_penjualan || 0,
        jumlah_transaksi: result[0]?.jumlah_transaksi || 0
      });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  // Produk terlaris
  static async getProdukTerlaris(req, res) {
    try {
      const connection = await pool.getConnection();
      const [result] = await connection.execute(
        `SELECT 
          td.product_name as product_name, 
          SUM(td.quantity) as total_terjual,
          SUM(td.quantity * td.price) as total_revenue
         FROM transactions_detail td
         JOIN transactions t ON td.token = t.token
         WHERE DATE(t.created_at) = CURDATE() AND t.status = 'success'
         GROUP BY td.product_name 
         ORDER BY total_terjual DESC 
         LIMIT 5`
      );
      connection.release();
      
      res.json(result || []);
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  // Status stok produk
  static async getStatusStok(req, res) {
    try {
      const connection = await pool.getConnection();
      const userId = req.query.user_id || req.query.userId || null;
      let query = `
        SELECT id, user_id, name, price, stock, COALESCE(min_stock, 5) as min_stock, COALESCE(category, 'Makanan') as category,
        CASE 
          WHEN stock <= 0 THEN 'habis'
          WHEN stock <= COALESCE(min_stock, 5) THEN 'warning'
          ELSE 'normal'
        END as status_stok
        FROM product
      `;
      const params = [];
      if (userId) {
        query += ' WHERE user_id = ?';
        params.push(userId);
      }
      query += ' ORDER BY stock ASC';
      const [result] = await connection.execute(query, params);
      connection.release();
      
      res.json(result || []);
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  // Revenue per kategori
  static async getRevenueKategori(req, res) {
    try {
      const connection = await pool.getConnection();
      const [result] = await connection.execute(
        `SELECT 
          'Makanan' as category,
          COUNT(DISTINCT t.id) as jumlah_transaksi,
          IFNULL(SUM(td.quantity), 0) as total_item,
          IFNULL(SUM(td.quantity * td.price), 0) as total_revenue
         FROM transactions t
         LEFT JOIN transactions_detail td ON t.token = td.token
         WHERE DATE(t.created_at) = CURDATE() AND t.status = 'success'
         GROUP BY category`
      );
      connection.release();
      
      res.json(result || []);
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  // Transaksi per jam (untuk grafik)
  static async getTransaksiPerJam(req, res) {
    try {
      const connection = await pool.getConnection();
      const [result] = await connection.execute(
        `SELECT 
          HOUR(created_at) as jam,
          COUNT(*) as jumlah,
          SUM(total) as total_revenue
         FROM transactions 
         WHERE DATE(created_at) = CURDATE() AND status = 'success'
         GROUP BY HOUR(created_at)
         ORDER BY jam ASC`
      );
      connection.release();
      
      res.json(result || []);
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  // Ringkasan dashboard
  static async getDashboardSummary(req, res) {
    try {
      const connection = await pool.getConnection();
      
      // Total hari ini
      const [hari_ini] = await connection.execute(
        `SELECT SUM(total) as total, COUNT(*) as count
         FROM transactions 
         WHERE DATE(created_at) = CURDATE() AND status = 'success'`
      );

      // Total bulan ini
      const [bulan_ini] = await connection.execute(
        `SELECT SUM(total) as total, COUNT(*) as count
         FROM transactions 
         WHERE MONTH(created_at) = MONTH(CURDATE()) 
         AND YEAR(created_at) = YEAR(CURDATE())
         AND status = 'success'`
      );

      // Total stok
      const [stok] = await connection.execute(
        `SELECT COUNT(*) as total_produk, SUM(stock) as total_stok
         FROM product`
      );

      // Produk habis (0)
      const [produk_habis] = await connection.execute(
        `SELECT COUNT(*) as jumlah FROM product WHERE stock <= 0`
      );

      // Produk stok menipis (<= min_stock)
      const [produk_menipis] = await connection.execute(
        `SELECT COUNT(*) as jumlah FROM product WHERE stock <= COALESCE(min_stock, 5)`
      );

      connection.release();

      res.json({
        penjualan_hari_ini: {
          total: hari_ini[0]?.total || 0,
          transaksi: hari_ini[0]?.count || 0
        },
        penjualan_bulan_ini: {
          total: bulan_ini[0]?.total || 0,
          transaksi: bulan_ini[0]?.count || 0
        },
        stok: {
          total_produk: stok[0]?.total_produk || 0,
          total_stok: stok[0]?.total_stok || 0,
          produk_habis: produk_habis[0]?.jumlah || 0,
          stok_menipis: produk_menipis[0]?.jumlah || 0,
          low_stock_count: produk_menipis[0]?.jumlah || 0
        },
        stok_menipis: produk_menipis[0]?.jumlah || 0,
        low_stock_count: produk_menipis[0]?.jumlah || 0
      });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  static docs(req, res) {
    res.json({
      message: 'Statistik endpoints ready',
      routes: {
        summary: { method: 'GET', path: '/api/statistik/summary' },
        hariIni: { method: 'GET', path: '/api/statistik/hari-ini' },
        produkTerlaris: { method: 'GET', path: '/api/statistik/produk-terlaris' },
        statusStok: { method: 'GET', path: '/api/statistik/status-stok' },
        revenueKategori: { method: 'GET', path: '/api/statistik/revenue-kategori' },
        transaksiPerJam: { method: 'GET', path: '/api/statistik/transaksi-per-jam' }
      }
    });
  }
}

module.exports = StatistikController;
