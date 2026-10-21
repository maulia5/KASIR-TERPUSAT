const pool = require('../database/db');

class Transaksi {
  static async create(
    transactionNumber,
    userId,
    customerName,
    productName,
    quantity,
    unitPrice,
    totalItem,
    subtotal,
    discount,
    total,
    paymentMethod,
    notes,
    itemsJson,
    status = 'sent'
  ) {
    const connection = await pool.getConnection();
    try {
      await connection.beginTransaction();

      // Status ('sent'/'paid'/'failed'/'draft') ke status DB ('pending'/'success')
      let dbStatus = 'pending';
      let paymentStatus = 'pending';
      const cleanStatus = (status || '').toLowerCase();
      if (cleanStatus === 'paid' || cleanStatus === 'success') {
        dbStatus = 'success';
        paymentStatus = 'settlement';
      }
      const pMethod = (paymentMethod || 'cash').toLowerCase();
      const pRef = pMethod === 'cash' ? null : `REF-${Date.now()}`;
      const paidAt = dbStatus === 'success' ? new Date() : null;

      // 1. Masukkan ke dalam tabel transaksi
      const [txResult] = await connection.execute(
        'INSERT INTO transactions (token, user_id, customer_name, total, payment_method, payment_status, payment_reference, status, paid_at, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())',
        [transactionNumber, userId, customerName || 'Pelanggan', total, pMethod, paymentStatus, pRef, dbStatus, paidAt]
      );

      // 2. Mengurai item dan memasukkannya ke dalam tabel transactions_detail
      let items = [];
      if (itemsJson) {
        try {
          items = typeof itemsJson === 'string' ? JSON.parse(itemsJson) : itemsJson;
        } catch (e) {
        }
      }

      if (Array.isArray(items) && items.length > 0) {
        for (const item of items) {
          const pId = item.id || item.productId || item.product_id || null;
          const pName = item.product_name || item.name || 'Menu';
          const pQty = item.quantity || item.qty || 1;
          const pPrice = item.unit_price || item.price || 0;
          const pSubtotal = pQty * pPrice;

          // Ambil user_id (kode kantin) dari katalog produk
          let itemUserId = userId;
          if (pId) {
            const [prods] = await connection.execute(
              'SELECT user_id FROM product WHERE id = ? LIMIT 1',
              [pId]
            );
            if (prods.length > 0) {
              itemUserId = prods[0].user_id;
            }
          }

          await connection.execute(
            'INSERT INTO transactions_detail (token, product_id, product_name, quantity, price, subtotal, user_id) VALUES (?, ?, ?, ?, ?, ?, ?)',
            [transactionNumber, pId, pName, pQty, pPrice, pSubtotal, itemUserId]
          );
        }
      } else {
        // Cadangan: Jika tidak ada elemen array yang diberikan, perlakukan sebagai transaksi satu item.
        let productId = null;
        let itemUserId = userId;
        if (productName) {
          const [prods] = await connection.execute(
            'SELECT id, user_id FROM product WHERE name = ? LIMIT 1',
            [productName]
          );
          if (prods.length > 0) {
            productId = prods[0].id;
            itemUserId = prods[0].user_id;
          }
        }
        const pQty = quantity || 1;
        const pPrice = unitPrice || total;
        const pSubtotal = pQty * pPrice;

        await connection.execute(
          'INSERT INTO transactions_detail (token, product_id, product_name, quantity, price, subtotal, user_id) VALUES (?, ?, ?, ?, ?, ?, ?)',
          [transactionNumber, productId, productName || 'Menu', pQty, pPrice, pSubtotal, itemUserId]
        );
      }

      await connection.commit();
      return txResult;
    } catch (err) {
      await connection.rollback();
      console.error('Error creating transaction:', err);
      throw err;
    } finally {
      connection.release();
    }
  }

  static async getAll() {
    const connection = pool;
    try {
      // Melakukan kueri transaksi dan mengumpulkan *transactions_detail* secara dinamis.
      const [rows] = await connection.execute(
        `SELECT 
          t.id as id,
          t.token as transaction_number,
          t.token as token,
          t.user_id as user_id,
          t.customer_name as customer_name,
          '' as product_name,
          0 as quantity,
          0.0 as unit_price,
          0 as total_item,
          0.0 as subtotal,
          0.0 as discount,
          t.total as total,
          COALESCE(t.payment_method, 'cash') as payment_method,
          COALESCE(t.payment_status, 'pending') as payment_status,
          t.payment_reference as payment_reference,
          t.paid_at as paid_at,
          '' as notes,
          '' as items_json,
          CASE WHEN t.status = 'success' THEN 'paid' ELSE 'sent' END as status,
          t.created_at as created_at,
          t.created_at as updated_at
         FROM transactions t
         ORDER BY t.created_at DESC`
      );

      for (const row of rows) {
        const [items] = await connection.execute(
          `SELECT td.product_id, td.product_name, td.quantity, td.price, td.subtotal, td.user_id as user_id 
           FROM transactions_detail td 
           WHERE td.token = ?`,
          [row.token]
        );
        row.items_json = JSON.stringify(items);
        row.items = items;

        // Hitung quantity, total_item, dan subtotal secara dinamis.
        let totalQty = 0;
        let totalSubtotal = 0;
        for (const it of items) {
          totalQty += it.quantity;
          totalSubtotal += (it.quantity * it.price);
        }
        row.quantity = totalQty;
        row.total_item = totalQty;
        row.subtotal = totalSubtotal;

        if (items.length > 0) {
          row.product_name = items[0].product_name;
          row.unit_price = items[0].price;
        } else {
          row.product_name = 'Menu';
          row.unit_price = 0.0;
        }
      }
      return rows;
    } catch (err) {
      console.error('Error getting all transactions:', err);
      throw err;
    }
  }

  static async getById(id) {
    const connection = pool;
    try {
      const [rows] = await connection.execute(
        `SELECT 
          t.id as id,
          t.token as transaction_number,
          t.token as token,
          t.user_id as user_id,
          t.customer_name as customer_name,
          '' as product_name,
          0 as quantity,
          0.0 as unit_price,
          0 as total_item,
          0.0 as subtotal,
          0.0 as discount,
          t.total as total,
          COALESCE(t.payment_method, 'cash') as payment_method,
          COALESCE(t.payment_status, 'pending') as payment_status,
          t.payment_reference as payment_reference,
          t.paid_at as paid_at,
          '' as notes,
          '' as items_json,
          CASE WHEN t.status = 'success' THEN 'paid' ELSE 'sent' END as status,
          t.created_at as created_at,
          t.created_at as updated_at
         FROM transactions t
         WHERE t.id = ?`,
        [id]
      );
      if (rows.length === 0) return null;
      const row = rows[0];

      const [items] = await connection.execute(
        `SELECT td.product_id, td.product_name, td.quantity, td.price, td.subtotal, td.user_id as user_id 
         FROM transactions_detail td 
         WHERE td.token = ?`,
        [row.token]
      );
      row.items_json = JSON.stringify(items);
      row.items = items;

      let totalQty = 0;
      let totalSubtotal = 0;
      for (const it of items) {
        totalQty += it.quantity;
        totalSubtotal += (it.quantity * it.price);
      }
      row.quantity = totalQty;
      row.total_item = totalQty;
      row.subtotal = totalSubtotal;

      if (items.length > 0) {
        row.product_name = items[0].product_name;
        row.unit_price = items[0].price;
      } else {
        row.product_name = 'Menu';
        row.unit_price = 0.0;
      }
      return row;
    } catch (err) {
      console.error('Error getting transaction by id:', err);
      throw err;
    }
  }

  static async updateStatus(id, status, paymentMethod = null) {
    const connection = pool;
    try {
      let dbStatus = 'pending';
      let paymentStatus = 'pending';
      const cleanStatus = (status || '').toLowerCase();
      if (cleanStatus === 'paid' || cleanStatus === 'success') {
        dbStatus = 'success';
        paymentStatus = 'settlement';
      }

      let query = 'UPDATE transactions SET status = ?, payment_status = ?';
      const params = [dbStatus, paymentStatus];

      if (dbStatus === 'success') {
        query += ', paid_at = NOW()';
      }

      if (paymentMethod) {
        query += ', payment_method = ?';
        params.push(paymentMethod.toLowerCase());
      }

      query += ' WHERE id = ?';
      params.push(id);

      const [result] = await connection.execute(query, params);
      return result;
    } catch (err) {
      console.error('Error updating transaction status:', err);
      throw err;
    }
  }

  static async payTransaction(idOrToken, { paymentMethod = 'cash', paymentReference = null } = {}) {
    const connection = pool;
    try {
      const isToken = typeof idOrToken === 'string' && (idOrToken.startsWith('TRX') || isNaN(Number(idOrToken)));
      const whereClause = isToken ? 'token = ?' : 'id = ?';
      const pMethod = (paymentMethod || 'cash').toLowerCase();
      const pRef = paymentReference || (pMethod !== 'cash' ? `PAY-${Date.now()}` : null);

      const [result] = await connection.execute(
        `UPDATE transactions 
         SET status = 'success', 
             payment_status = 'settlement', 
             payment_method = ?, 
             payment_reference = COALESCE(?, payment_reference), 
             paid_at = NOW() 
         WHERE ${whereClause}`,
        [pMethod, pRef, idOrToken]
      );
      return { affectedRows: result.affectedRows, paymentMethod: pMethod, paymentReference: pRef };
    } catch (err) {
      console.error('Error paying transaction:', err);
      throw err;
    }
  }

  static async delete(id) {
    const connection = pool;
    try {
      const [result] = await connection.execute(
        'DELETE FROM transactions WHERE id = ?',
        [id]
      );
      return result;
    } catch (err) {
      console.error('Error deleting transaction:', err);
      throw err;
    }
  }


  // Menyisipkan item-item baru ke tabel transactions_detail dengan token yang sama, lalu melakukan pembaruan total nominal belanja di tabel transactions induk.
  static async appendItems(transactionNumber, items) {
    const connection = await pool.getConnection();
    try {
      await connection.beginTransaction();

      // Cari transaksi berdasarkan token
      const [rows] = await connection.execute(
        'SELECT id, total FROM transactions WHERE token = ?',
        [transactionNumber]
      );

      if (rows.length === 0) {
        throw new Error('Transaction not found');
      }

      const transactionId = rows[0].id;
      let currentTotal = rows[0].total;
      let addedTotal = 0;

      if (Array.isArray(items) && items.length > 0) {
        for (const item of items) {
          const pId = item.id || item.productId || item.product_id || null;
          const pName = item.product_name || item.name || 'Menu';
          const pQty = item.quantity || item.qty || 1;
          const pPrice = item.unit_price || item.price || 0;
          const pSubtotal = pQty * pPrice;

          // Ambil user_id dari produk
          let itemUserId = 1;
          if (pId) {
            const [prods] = await connection.execute(
              'SELECT user_id FROM product WHERE id = ? LIMIT 1',
              [pId]
            );
            if (prods.length > 0) {
              itemUserId = prods[0].user_id;
            }
          }

          await connection.execute(
            'INSERT INTO transactions_detail (token, product_id, product_name, quantity, price, subtotal, user_id) VALUES (?, ?, ?, ?, ?, ?, ?)',
            [transactionNumber, pId, pName, pQty, pPrice, pSubtotal, itemUserId]
          );
          addedTotal += pSubtotal;
        }
      }

      const newTotal = currentTotal + addedTotal;
      await connection.execute(
        'UPDATE transactions SET total = ? WHERE id = ?',
        [newTotal, transactionId]
      );

      await connection.commit();
      return { transactionId, addedTotal, newTotal };
    } catch (err) {
      await connection.rollback();
      console.error('Error appending items to transaction:', err);
      throw err;
    } finally {
      connection.release();
    }
  }
}

module.exports = Transaksi;
