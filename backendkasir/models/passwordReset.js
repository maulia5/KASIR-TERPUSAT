const pool = require('../database/db');

class PasswordReset {
  /**
   * Menyimpan kode OTP baru ke database
   * @param {string} email 
   * @param {string} otpCode 
   * @param {Date} expiresAt 
   * @returns {Promise<any>}
   */
  static async create(email, otpCode, expiresAt) {
    const connection = await pool.getConnection();
    try {
      // Nonaktifkan OTP sebelumnya untuk email ini agar hanya OTP terbaru yang berlaku
      await connection.execute(
        'UPDATE password_resets SET is_used = 1 WHERE email = ? AND is_used = 0',
        [email]
      );

      const [result] = await connection.execute(
        'INSERT INTO password_resets (email, otp_code, expires_at, is_used) VALUES (?, ?, ?, 0)',
        [email, otpCode, expiresAt]
      );
      return result;
    } finally {
      connection.release();
    }
  }

  /**
   * Mencari kode OTP yang valid (cocok, belum kadaluarsa, belum digunakan)
   * @param {string} email 
   * @param {string} otpCode 
   * @returns {Promise<any>}
   */
  static async findValid(email, otpCode) {
    const connection = await pool.getConnection();
    try {
      const [rows] = await connection.execute(
        `SELECT id, email, otp_code, expires_at, is_used 
         FROM password_resets 
         WHERE email = ? AND otp_code = ? AND is_used = 0 AND expires_at > NOW() 
         ORDER BY id DESC LIMIT 1`,
        [email, otpCode]
      );
      return rows[0] || null;
    } finally {
      connection.release();
    }
  }

  /**
   * Menandai kode OTP telah digunakan
   * @param {number} id 
   * @returns {Promise<any>}
   */
  static async markAsUsed(id) {
    const connection = await pool.getConnection();
    try {
      const [result] = await connection.execute(
        'UPDATE password_resets SET is_used = 1 WHERE id = ?',
        [id]
      );
      return result;
    } finally {
      connection.release();
    }
  }
}

module.exports = PasswordReset;
