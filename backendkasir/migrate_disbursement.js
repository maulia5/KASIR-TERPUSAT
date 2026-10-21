const pool = require('./database/db');

async function migrateDisbursement() {
  const connection = await pool.getConnection();
  try {
    console.log('=== MEMULAI MIGRASI MODUL DISBURSEMENT & AUTO-SETTLEMENT ===');

    // 1. Tabel disbursement_accounts
    console.log('1. Memeriksa/membuat tabel disbursement_accounts...');
    await connection.execute(`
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
    console.log('-> Tabel disbursement_accounts siap.');

    // 2. Tabel disbursements
    console.log('2. Memeriksa/membuat tabel disbursements...');
    await connection.execute(`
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
    console.log('-> Tabel disbursements siap.');

    // 3. Tambah kolom disbursement_id di transactions_detail
    console.log('3. Memeriksa kolom disbursement_id di tabel transactions_detail...');
    const [cols] = await connection.execute(`
      SELECT COLUMN_NAME 
      FROM INFORMATION_SCHEMA.COLUMNS 
      WHERE TABLE_SCHEMA = DATABASE() 
        AND TABLE_NAME = 'transactions_detail' 
        AND COLUMN_NAME = 'disbursement_id';
    `);

    if (cols.length === 0) {
      console.log('-> Menambahkan kolom disbursement_id ke transactions_detail...');
      await connection.execute(`
        ALTER TABLE transactions_detail 
        ADD COLUMN disbursement_id INT NULL;
      `);
      try {
        await connection.execute(`
          ALTER TABLE transactions_detail 
          ADD CONSTRAINT fk_tx_detail_disbursement 
          FOREIGN KEY (disbursement_id) REFERENCES disbursements(id) ON DELETE SET NULL;
        `);
      } catch (fkErr) {
        console.log('Catatan FK:', fkErr.message);
      }
      console.log('-> Kolom disbursement_id berhasil ditambahkan.');
    } else {
      console.log('-> Kolom disbursement_id sudah ada.');
    }

    // 4. Inisialisasi data rekening stan default
    console.log('4. Mengisi rekening default untuk mitra kantin yang ada...');
    const [stans] = await connection.execute(`
      SELECT id, username FROM users WHERE role = 'kantin'
    `);

    for (const stan of stans) {
      const [acc] = await connection.execute(`
        SELECT id FROM disbursement_accounts WHERE user_id = ?
      `, [stan.id]);

      if (acc.length === 0) {
        const defaultBank = stan.id === 1 ? 'BCA' : 'Mandiri';
        const defaultAccNum = stan.id === 1 ? '8720192831' : '1370019283120';
        const defaultAccName = `Kantin ${stan.username} Resmi`;
        await connection.execute(`
          INSERT INTO disbursement_accounts (user_id, bank_name, account_number, account_name, commission_rate)
          VALUES (?, ?, ?, ?, 5.0)
        `, [stan.id, defaultBank, defaultAccNum, defaultAccName]);
        console.log(`-> Rekening default dibuat untuk stan ID ${stan.id} (${stan.username}): ${defaultBank} ${defaultAccNum}`);
      }
    }

    console.log('=== MIGRASI MODUL DISBURSEMENT SELESAI 100% SUKSES ===');
  } catch (error) {
    console.error('Terjadi kesalahan saat migrasi:', error);
    throw error;
  } finally {
    connection.release();
    process.exit(0);
  }
}

migrateDisbursement();
