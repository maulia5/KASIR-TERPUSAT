const express = require('express');
const cors = require('cors');
const config = require('./config');
const pool = require('./database/db');
const fs = require('fs');
const path = require('path');

const authRoutes = require('./routes/authRoutes');
const produkRoutes = require('./routes/produkRoutes');
const transaksiRoutes = require('./routes/transaksiRoutes');
const statistikRoutes = require('./routes/statistikRoutes');
const paymentRoutes = require('./routes/paymentRoutes');
const disbursementRoutes = require('./routes/disbursementRoutes');

const app = express();
const uploadsDir = path.join(__dirname, 'uploads');

if (!fs.existsSync(uploadsDir)) {
  fs.mkdirSync(uploadsDir, { recursive: true });
}

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use('/uploads', express.static(uploadsDir));

// Menangani body JSON yang tidak valid dari klien (kembalikan status 400, bukan 500)
app.use((err, req, res, next) => {
  if (err instanceof SyntaxError && err.status === 400 && 'body' in err) {
    console.error('Malformed JSON body:', err.message);
    return res.status(400).json({ error: 'Malformed JSON body' });
  }
  next(err);
});

app.get('/', (req, res) => {
  res.json({
    message: 'Backend kasir is running',
    endpoints: {
      api: '/api',
      health: '/api/health',
      auth: ['/api/auth/register', '/api/auth/login'],
      products: ['/api/products', '/api/products/:id'],
      transactions: ['/api/transactions', '/api/transactions/:id', '/api/transactions/:id/status'],
      legacy: {
        produk: ['/api/produk', '/api/produk/:id'],
        transaksi: ['/api/transaksi', '/api/transaksi/:id', '/api/transaksi/:id/status']
      }
    }
  });
});

app.get('/api', (req, res) => {
  res.json({
    message: 'API endpoints',
    endpoints: {
      health: '/api/health',
      auth: {
        docs: '/api/auth/docs',
        users: '/api/auth/users',
        userById: '/api/auth/users/:id',
        deleteUser: '/api/auth/users/:id',
        register: '/api/auth/register',
        login: '/api/auth/login'
      },
      products: {
        docs: '/api/products/docs',
        list: '/api/products',
        detail: '/api/products/:id'
      },
      transactions: {
        docs: '/api/transactions/docs',
        list: '/api/transactions',
        detail: '/api/transactions/:id',
        updateStatus: '/api/transactions/:id/status',
        delete: '/api/transactions/:id'
      },
      legacy: {
        products: '/api/produk',
        transactions: '/api/transaksi'
      },
      statistik: {
        docs: '/api/statistik/docs',
        summary: '/api/statistik/summary',
        hariIni: '/api/statistik/hari-ini',
        produkTerlaris: '/api/statistik/produk-terlaris',
        statusStok: '/api/statistik/status-stok',
        revenueKategori: '/api/statistik/revenue-kategori',
        transaksiPerJam: '/api/statistik/transaksi-per-jam'
      }
    }
  });
});

app.use('/api/auth', authRoutes);
app.use('/api/products', produkRoutes);
app.use('/api/produk', produkRoutes);
app.use('/api/transactions', transaksiRoutes);
app.use('/api/transaksi', transaksiRoutes);
app.use('/api/payment', paymentRoutes);
app.use('/api/statistik', statistikRoutes);
app.use('/api/disbursement', disbursementRoutes);

app.get('/api/health', (req, res) => {
  res.json({ status: 'OK', message: 'Server is running' });
});

app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ error: 'Internal server error' });
});

async function ensureTransactionColumns() {
  await migrateTransactionColumnsToEnglish();

  const [columns] = await pool.query(
    'SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = ? AND TABLE_NAME = ?',
    [config.db.database, 'transactions']
  );

  const existingColumns = new Set(columns.map((column) => column.COLUMN_NAME));
  const statements = [];

  if (!existingColumns.has('customer_name')) {
    statements.push('ALTER TABLE transactions ADD COLUMN customer_name VARCHAR(120) NULL AFTER user_id');
  }

  if (!existingColumns.has('product_name')) {
    statements.push('ALTER TABLE transactions ADD COLUMN product_name VARCHAR(120) NULL AFTER customer_name');
  }

  if (!existingColumns.has('quantity')) {
    statements.push('ALTER TABLE transactions ADD COLUMN quantity INT DEFAULT 0 AFTER product_name');
  }

  if (!existingColumns.has('unit_price')) {
    statements.push('ALTER TABLE transactions ADD COLUMN unit_price FLOAT DEFAULT 0 AFTER quantity');
  }

  if (!existingColumns.has('notes')) {
    statements.push('ALTER TABLE transactions ADD COLUMN notes TEXT NULL AFTER payment_method');
  }

  if (!existingColumns.has('items_json')) {
    statements.push("ALTER TABLE transactions ADD COLUMN items_json TEXT NULL AFTER notes");
  }

  if (!existingColumns.has('payment_method')) {
    statements.push("ALTER TABLE transactions ADD COLUMN payment_method VARCHAR(50) DEFAULT 'cash'");
  }

  if (!existingColumns.has('payment_status')) {
    statements.push("ALTER TABLE transactions ADD COLUMN payment_status VARCHAR(50) DEFAULT 'pending'");
  }

  if (!existingColumns.has('payment_reference')) {
    statements.push("ALTER TABLE transactions ADD COLUMN payment_reference VARCHAR(100) NULL");
  }

  if (!existingColumns.has('paid_at')) {
    statements.push("ALTER TABLE transactions ADD COLUMN paid_at TIMESTAMP NULL");
  }

  for (const statement of statements) {
    await pool.query(statement);
  }
}

async function ensureProductColumns() {
  await migrateProductColumnsToEnglish();

  for (const tableName of ['product', 'products']) {
    try {
      const [columns] = await pool.query(
        'SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = ? AND TABLE_NAME = ?',
        [config.db.database, tableName]
      );

      const existingColumns = new Set(columns.map((column) => column.COLUMN_NAME));
      if (existingColumns.size > 0 && !existingColumns.has('min_stock')) {
        await pool.query(`ALTER TABLE ${tableName} ADD COLUMN min_stock INT DEFAULT 5 AFTER stock`);
      }
      if (existingColumns.size > 0 && !existingColumns.has('image_url') && existingColumns.has('category')) {
        await pool.query(`ALTER TABLE ${tableName} ADD COLUMN image_url VARCHAR(255) NULL AFTER category`);
      }
    } catch (_) {}
  }

  // Pastikan trigger pemotongan stok aktif di transactions_detail
  try {
    await pool.query('DROP TRIGGER IF EXISTS trg_deduct_stock_on_transaction_detail');
    await pool.query(`
      CREATE TRIGGER trg_deduct_stock_on_transaction_detail
      AFTER INSERT ON transactions_detail
      FOR EACH ROW
      BEGIN
        IF NEW.product_id IS NOT NULL THEN
          UPDATE product 
          SET stock = GREATEST(0, stock - NEW.quantity) 
          WHERE id = NEW.product_id;
        END IF;
      END
    `);
  } catch (_) {}
}

async function ensureDisbursementTables() {
  try {
    await pool.query(`
      CREATE TABLE IF NOT EXISTS disbursement_accounts (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT NOT NULL UNIQUE,
        bank_name VARCHAR(50) NOT NULL,
        account_number VARCHAR(50) NOT NULL,
        account_name VARCHAR(120) NOT NULL,
        commission_rate FLOAT DEFAULT 5.0,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    `);

    await pool.query(`
      CREATE TABLE IF NOT EXISTS disbursements (
        id INT AUTO_INCREMENT PRIMARY KEY,
        disbursement_code VARCHAR(50) NOT NULL UNIQUE,
        stan_id INT NOT NULL,
        gross_amount FLOAT NOT NULL,
        commission_rate FLOAT NOT NULL,
        commission_amount FLOAT NOT NULL,
        net_amount FLOAT NOT NULL,
        bank_name VARCHAR(50) NOT NULL,
        account_number VARCHAR(50) NOT NULL,
        account_name VARCHAR(120) NOT NULL,
        status VARCHAR(20) DEFAULT 'completed',
        payment_reference VARCHAR(100) NULL,
        transfer_method VARCHAR(50) DEFAULT 'transfer_bank',
        notes TEXT NULL,
        disbursed_by INT NULL,
        disbursed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (stan_id) REFERENCES users(id) ON DELETE CASCADE
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    `);

    const [cols] = await pool.query(`
      SELECT COLUMN_NAME 
      FROM INFORMATION_SCHEMA.COLUMNS 
      WHERE TABLE_SCHEMA = DATABASE() 
        AND TABLE_NAME = 'transactions_detail' 
        AND COLUMN_NAME = 'disbursement_id';
    `);

    if (cols.length === 0) {
      await pool.query(`ALTER TABLE transactions_detail ADD COLUMN disbursement_id INT NULL;`);
    }
  } catch (_) {}
}

async function bootstrap() {
  try {
    await ensureTransactionColumns();
    await ensureProductColumns();
    await ensureDisbursementTables();
  } catch (err) {
    console.warn('Auto-migration warning:', err.message);
  }

  app.listen(config.port, () => {
    console.log(`Server running on http://localhost:${config.port}`);
    console.log('API Documentation:');
    console.log('  POST   /api/auth/register');
    console.log('  POST   /api/auth/login');
    console.log('  DELETE /api/auth/users/:id');
    console.log('  GET    /api/products');
    console.log('  POST   /api/products');
    console.log('  GET    /api/products/:id');
    console.log('  PUT    /api/products/:id');
    console.log('  DELETE /api/products/:id');
    console.log('  GET    /api/transactions');
    console.log('  POST   /api/transactions');
    console.log('  GET    /api/transactions/:id');
    console.log('  PUT    /api/transactions/:id/status');
    console.log('  PUT    /api/transactions/:id/pay');
    console.log('  DELETE /api/transactions/:id');
    console.log('  POST   /api/payment/charge');
    console.log('  GET    /api/payment/status/:token');
    console.log('  POST   /api/payment/simulate-success');
    console.log('  POST   /api/payment/webhook');
  });
}

async function renameLegacyTables() {
  const [tables] = await pool.query(
    'SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = ? AND TABLE_NAME IN (?, ?, ?, ?)',
    [config.db.database, 'produk', 'products', 'transaksi', 'transactions']
  );

  const existing = new Set(tables.map((table) => table.TABLE_NAME));

  if (existing.has('produk') && !existing.has('products')) {
    await pool.query('RENAME TABLE produk TO products');
  }

  if (existing.has('transaksi') && !existing.has('transactions')) {
    await pool.query('RENAME TABLE transaksi TO transactions');
  }
}

async function migrateProductColumnsToEnglish() {
  const [columns] = await pool.query(
    'SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = ? AND TABLE_NAME = ?',
    [config.db.database, 'products']
  );

  const existing = new Set(columns.map((column) => column.COLUMN_NAME));
  const statements = [];

  if (existing.has('kode') && !existing.has('code')) {
    statements.push('ALTER TABLE products CHANGE COLUMN kode code VARCHAR(50) NOT NULL');
  }
  if (existing.has('nama') && !existing.has('name')) {
    statements.push('ALTER TABLE products CHANGE COLUMN nama name VARCHAR(120) NOT NULL');
  }
  if (existing.has('deskripsi') && !existing.has('description')) {
    statements.push('ALTER TABLE products CHANGE COLUMN deskripsi description TEXT NULL');
  }
  if (existing.has('harga') && !existing.has('price')) {
    statements.push('ALTER TABLE products CHANGE COLUMN harga price FLOAT NOT NULL');
  }
  if (existing.has('stok') && !existing.has('stock')) {
    statements.push('ALTER TABLE products CHANGE COLUMN stok stock INT DEFAULT 0');
  }
  if (existing.has('kategori') && !existing.has('category')) {
    statements.push('ALTER TABLE products CHANGE COLUMN kategori category VARCHAR(50) NULL');
  }
  if (existing.has('gambar') && !existing.has('image_url')) {
    statements.push('ALTER TABLE products CHANGE COLUMN gambar image_url VARCHAR(255) NULL');
  }

  for (const statement of statements) {
    await pool.query(statement);
  }
}

async function migrateTransactionColumnsToEnglish() {
  const [columns] = await pool.query(
    'SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = ? AND TABLE_NAME = ?',
    [config.db.database, 'transactions']
  );

  const existing = new Set(columns.map((column) => column.COLUMN_NAME));
  const statements = [];

  if (existing.has('no_transaksi') && !existing.has('transaction_number')) {
    statements.push('ALTER TABLE transactions CHANGE COLUMN no_transaksi transaction_number VARCHAR(50) NOT NULL');
  }
  if (existing.has('diskon') && !existing.has('discount')) {
    statements.push('ALTER TABLE transactions CHANGE COLUMN diskon discount FLOAT DEFAULT 0');
  }
  if (existing.has('metode_pembayaran') && !existing.has('payment_method')) {
    statements.push('ALTER TABLE transactions CHANGE COLUMN metode_pembayaran payment_method VARCHAR(50) DEFAULT \'cash\'');
  }

  for (const statement of statements) {
    await pool.query(statement);
  }
}

bootstrap().catch((error) => {
  console.error('Failed to start server:', error);
  process.exit(1);
});
