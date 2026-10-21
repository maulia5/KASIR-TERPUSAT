-- Perbarui tabel pengguna agar dapat menerima peran 'kantin'
-- Hapus dan buat ulang tabel `users` untuk memastikan tidak ada batasan ENUM.

USE kasir_umkm;

-- Pertama, hapus foreign key yang ada.
ALTER TABLE transactions DROP FOREIGN KEY transaksi_ibfk_1;

-- Hapus dan buat ulang tabel pengguna
DROP TABLE IF EXISTS users;

CREATE TABLE users (
  id INT PRIMARY KEY AUTO_INCREMENT,
  username VARCHAR(80) NOT NULL UNIQUE,
  email VARCHAR(120) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  role VARCHAR(20) DEFAULT 'kasir',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Buat ulang foreign key untuk transaksi
ALTER TABLE transactions ADD CONSTRAINT transaksi_ibfk_1 
FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

-- Verifikasi struktur tabel
DESCRIBE users;
