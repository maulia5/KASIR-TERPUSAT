const Produk = require('../models/produk');

class ProdukController {
  static async create(req, res) {
    try {
      const body = req.body || {};
      const code = body.code ?? body.kode;
      const name = body.name ?? body.nama;
      const price = body.price ?? body.harga;
      const description = body.description ?? body.deskripsi;
      const category = body.category ?? body.kategori;
      const stock = body.stock ?? body.stok;
      const minStock = body.min_stock ?? body.minStock ?? body.batas_minimum_stok ?? 5;
      const imageUrl = req.file ? `/uploads/${req.file.filename}` : null;

      const userId = body.user_id ?? body.userId;

      if (!code || !name || !price) {
        return res.status(400).json({
          error: 'Missing required fields',
          required: ['code', 'name', 'price']
        });
      }

      await Produk.create(code, name, price, description || null, category || null, stock || 0, imageUrl, userId, minStock);
      res.status(201).json({ message: 'Product created successfully' });
    } catch (error) {
      if (error.code === 'ER_DUP_ENTRY') {
        return res.status(400).json({ error: 'Product code already exists' });
      }
      res.status(500).json({ error: error.message });
    }
  }

  static async getAll(req, res) {
    try {
      const products = await Produk.getAll();
      res.status(200).json({ products });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  static async getLowStock(req, res) {
    try {
      const userId = req.query.user_id || req.query.userId || null;
      const products = await Produk.getLowStock(userId);
      res.status(200).json({
        success: true,
        count: products.length,
        products
      });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  static async restock(req, res) {
    try {
      const { id } = req.params;
      const body = req.body || {};
      const additionalStock = body.additional_stock ?? body.additionalStock ?? body.jumlah_tambah ?? body.stock ?? body.stok;

      if (!additionalStock || isNaN(Number(additionalStock)) || Number(additionalStock) <= 0) {
        return res.status(400).json({
          error: 'Jumlah tambahan stok harus berupa angka lebih besar dari 0'
        });
      }

      const product = await Produk.restock(id, additionalStock);
      res.status(200).json({
        success: true,
        message: 'Stok berhasil ditambahkan',
        product
      });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  static async getById(req, res) {
    try {
      const { id } = req.params;
      const product = await Produk.getById(id);

      if (!product) {
        return res.status(404).json({ error: 'Product not found' });
      }

      res.status(200).json({ product });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  static async update(req, res) {
    try {
      const { id } = req.params;
      const product = await Produk.getById(id);

      if (!product) {
        return res.status(404).json({ error: 'Product not found' });
      }

      const body = req.body || {};
      if (Object.keys(body).length === 0) {
        return res.status(400).json({
          error: 'Missing update fields',
          required: ['code', 'name', 'price', 'description', 'category', 'stock']
        });
      }

      const fieldMap = {
        code: 'code',
        kode: 'code',
        name: 'name',
        nama: 'name',
        price: 'price',
        harga: 'price',
        description: 'description',
        deskripsi: 'description',
        category: 'category',
        kategori: 'category',
        stock: 'stock',
        stok: 'stock',
        min_stock: 'min_stock',
        minStock: 'min_stock',
        batas_minimum_stok: 'min_stock',
      };
      const updateData = {};

      for (const [requestField, columnField] of Object.entries(fieldMap)) {
        if (body[requestField] !== undefined) {
          updateData[columnField] = body[requestField];
        }
      }

      if (Object.keys(updateData).length === 0) {
        return res.status(400).json({
          error: 'No valid fields to update',
          allowed: ['code', 'name', 'price', 'description', 'category', 'stock', 'min_stock']
        });
      }

      if (req.file) {
        updateData.image_url = `/uploads/${req.file.filename}`;
      } else if (product.image_url !== undefined) {
        updateData.image_url = product.image_url;
      }

      await Produk.update(id, updateData);
      res.status(200).json({ message: 'Product updated successfully' });
    } catch (error) {
      if (error.code === 'ER_DUP_ENTRY') {
        return res.status(400).json({ error: 'Product code already exists' });
      }
      res.status(500).json({ error: error.message });
    }
  }

  static async delete(req, res) {
    try {
      const { id } = req.params;
      const product = await Produk.getById(id);

      if (!product) {
        return res.status(404).json({ error: 'Product not found' });
      }

      await Produk.delete(id);
      res.status(200).json({ message: 'Product deleted successfully' });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }
}

module.exports = ProdukController;
