USE kasir_umkm;

SET FOREIGN_KEY_CHECKS = 0;

-- Hapus tabel yang ada untuk memulai dari awal.
DROP TABLE IF EXISTS transactions_detail;
DROP TABLE IF EXISTS transaction_items;
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS product;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
  id INT PRIMARY KEY AUTO_INCREMENT,
  username VARCHAR(80) NOT NULL UNIQUE,
  email VARCHAR(120) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  role VARCHAR(20) DEFAULT 'kasir'
);

CREATE TABLE product (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  code VARCHAR(50) NULL,
  name VARCHAR(120) NOT NULL,
  price FLOAT NOT NULL,
  stock INT DEFAULT 0,
  min_stock INT DEFAULT 5,
  image_url VARCHAR(255) NULL,
  category VARCHAR(50) NULL,
  description TEXT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE transactions (
  id INT PRIMARY KEY AUTO_INCREMENT,
  token VARCHAR(50) NOT NULL UNIQUE,
  user_id INT NOT NULL,
  customer_name VARCHAR(120) NULL,
  total FLOAT NOT NULL,
  payment_method VARCHAR(50) DEFAULT 'cash',
  payment_status VARCHAR(50) DEFAULT 'pending',
  payment_reference VARCHAR(100) NULL,
  status VARCHAR(20) DEFAULT 'pending',
  paid_at TIMESTAMP NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE disbursements (
  id INT PRIMARY KEY AUTO_INCREMENT,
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
);

CREATE TABLE transactions_detail (
  id INT PRIMARY KEY AUTO_INCREMENT,
  token VARCHAR(50) NOT NULL,
  product_id INT NULL,
  product_name VARCHAR(120) NOT NULL,
  quantity INT NOT NULL,
  price FLOAT NOT NULL,
  subtotal FLOAT NOT NULL,
  user_id INT NOT NULL,
  disbursement_id INT NULL,
  FOREIGN KEY (token) REFERENCES transactions(token) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES product(id) ON DELETE SET NULL,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (disbursement_id) REFERENCES disbursements(id) ON DELETE SET NULL
);

CREATE TABLE disbursement_accounts (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL UNIQUE,
  bank_name VARCHAR(50) NOT NULL,
  account_number VARCHAR(50) NOT NULL,
  account_name VARCHAR(120) NOT NULL,
  commission_rate FLOAT DEFAULT 5.0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS password_resets (
  id INT PRIMARY KEY AUTO_INCREMENT,
  email VARCHAR(120) NOT NULL,
  otp_code VARCHAR(10) NOT NULL,
  expires_at DATETIME NOT NULL,
  is_used TINYINT(1) DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX (email),
  INDEX (otp_code)
);

-- Triggers untuk Otomatisasi Pemotongan & Restorasi Stok
DROP TRIGGER IF EXISTS trg_deduct_stock_on_transaction_detail;
CREATE TRIGGER trg_deduct_stock_on_transaction_detail
AFTER INSERT ON transactions_detail
FOR EACH ROW
BEGIN
  IF NEW.product_id IS NOT NULL THEN
    UPDATE product 
    SET stock = GREATEST(0, stock - NEW.quantity) 
    WHERE id = NEW.product_id;
  END IF;
END;

DROP TRIGGER IF EXISTS trg_restore_stock_on_transaction_detail_delete;
CREATE TRIGGER trg_restore_stock_on_transaction_detail_delete
AFTER DELETE ON transactions_detail
FOR EACH ROW
BEGIN
  IF OLD.product_id IS NOT NULL THEN
    UPDATE product 
    SET stock = stock + OLD.quantity 
    WHERE id = OLD.product_id;
  END IF;
END;

SET FOREIGN_KEY_CHECKS = 1;
