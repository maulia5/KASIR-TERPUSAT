const pool = require('../database/db');

class Produk {
  static async create(code, name, price, description, category, stock, imageUrl, userId, minStock = 5) {
    const connection = await pool.getConnection();
    try {
      // Tentukan user_id (harus merujuk pada user.id yang valid)
      let finalUserId = userId;
      if (!finalUserId) {
        const [users] = await connection.execute(
          "SELECT id FROM users WHERE role = 'kantin' LIMIT 1"
        );
        finalUserId = users.length > 0 ? users[0].id : 1;
      }

      const finalMinStock = Number.isInteger(Number(minStock)) ? Number(minStock) : 5;

      // Kolom dalam skema baru: id, user_id, code, name, price, stock, min_stock, image_url, category, description
      const [result] = await connection.execute(
        'INSERT INTO product (user_id, code, name, price, stock, min_stock, image_url, category, description) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [finalUserId, code || null, name, price, stock || 0, finalMinStock, imageUrl || null, category || null, description || null]
      );
      return result;
    } finally {
      connection.release();
    }
  }

  static async getAll() {
    const connection = await pool.getConnection();
    try {
      const [rows] = await connection.execute(
        `SELECT 
          id, 
          user_id, 
          user_id as canteen_id, 
          code,
          name, 
          price, 
          stock, 
          COALESCE(min_stock, 5) as min_stock,
          CASE 
            WHEN stock <= 0 THEN 1 
            WHEN stock <= COALESCE(min_stock, 5) THEN 1 
            ELSE 0 
          END as is_low_stock,
          CASE 
            WHEN stock <= 0 THEN 'habis' 
            WHEN stock <= COALESCE(min_stock, 5) THEN 'warning' 
            ELSE 'aman' 
          END as stock_status,
          image_url,
          category,
          description,
          CURRENT_TIMESTAMP as created_at,
          CURRENT_TIMESTAMP as updated_at
         FROM product
         ORDER BY id DESC`
      );
      return rows;
    } finally {
      connection.release();
    }
  }

  static async getById(id) {
    const connection = await pool.getConnection();
    try {
      const [rows] = await connection.execute(
        `SELECT 
          id, 
          user_id, 
          user_id as canteen_id, 
          code,
          name, 
          price, 
          stock, 
          COALESCE(min_stock, 5) as min_stock,
          CASE 
            WHEN stock <= 0 THEN 1 
            WHEN stock <= COALESCE(min_stock, 5) THEN 1 
            ELSE 0 
          END as is_low_stock,
          CASE 
            WHEN stock <= 0 THEN 'habis' 
            WHEN stock <= COALESCE(min_stock, 5) THEN 'warning' 
            ELSE 'aman' 
          END as stock_status,
          image_url,
          category,
          description,
          CURRENT_TIMESTAMP as created_at,
          CURRENT_TIMESTAMP as updated_at
         FROM product 
         WHERE id = ?`,
        [id]
      );
      return rows[0];
    } finally {
      connection.release();
    }
  }

  static async update(id, data) {
    const connection = await pool.getConnection();
    try {
      // Filter hanya kolom-kolom yang valid untuk skema baru.
      const allowedFields = ['user_id', 'code', 'name', 'price', 'stock', 'min_stock', 'image_url', 'category', 'description'];
      const updateData = {};

      for (const field of allowedFields) {
        if (data[field] !== undefined) {
          updateData[field] = data[field];
        }
      }

      // Pemetaan alias cadangan
      if (data.canteen_id !== undefined && updateData.user_id === undefined) {
        updateData.user_id = data.canteen_id;
      }
      if (data.minStock !== undefined && updateData.min_stock === undefined) {
        updateData.min_stock = data.minStock;
      }
      if (data.batas_minimum_stok !== undefined && updateData.min_stock === undefined) {
        updateData.min_stock = data.batas_minimum_stok;
      }

      const fields = Object.keys(updateData);
      if (fields.length === 0) return { affectedRows: 0 };

      const values = Object.values(updateData);
      values.push(id);

      const setClause = fields.map(f => `${f} = ?`).join(', ');
      const [result] = await connection.execute(
        `UPDATE product SET ${setClause} WHERE id = ?`,
        values
      );
      return result;
    } finally {
      connection.release();
    }
  }

  static async getLowStock(userId = null) {
    const connection = await pool.getConnection();
    try {
      let query = `
        SELECT 
          id, 
          user_id, 
          code, 
          name, 
          price, 
          stock, 
          COALESCE(min_stock, 5) as min_stock,
          (COALESCE(min_stock, 5) - stock) as deficit,
          image_url, 
          category,
          CASE WHEN stock <= 0 THEN 'habis' ELSE 'menipis' END as status_urgensi
        FROM product 
        WHERE stock <= COALESCE(min_stock, 5)
      `;
      const params = [];
      if (userId) {
        query += ' AND user_id = ?';
        params.push(userId);
      }
      query += ' ORDER BY stock ASC, deficit DESC';

      const [rows] = await connection.execute(query, params);
      return rows;
    } finally {
      connection.release();
    }
  }

  static async restock(id, additionalStock) {
    const connection = await pool.getConnection();
    try {
      const added = parseInt(additionalStock, 10);
      if (isNaN(added) || added <= 0) {
        throw new Error('Jumlah tambahan stok harus berupa angka positif');
      }

      await connection.execute(
        'UPDATE product SET stock = stock + ? WHERE id = ?',
        [added, id]
      );

      const [rows] = await connection.execute(
        'SELECT id, name, stock, COALESCE(min_stock, 5) as min_stock FROM product WHERE id = ?',
        [id]
      );
      return rows[0];
    } finally {
      connection.release();
    }
  }

  static async delete(id) {
    const connection = await pool.getConnection();
    try {
      const [result] = await connection.execute(
        'DELETE FROM product WHERE id = ?',
        [id]
      );
      return result;
    } finally {
      connection.release();
    }
  }
}

module.exports = Produk;
