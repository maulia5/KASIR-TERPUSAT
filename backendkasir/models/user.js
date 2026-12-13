const pool = require('../database/db');

class User {
  static async create(username, email, password, role = 'kasir') {
    const connection = await pool.getConnection();
    try {
      const [result] = await connection.execute(
        'INSERT INTO users (username, email, password, role) VALUES (?, ?, ?, ?)',
        [username, email, password, role]
      );
      return result;
    } finally {
      connection.release();
    }
  }

  static async findAll() {
    const connection = await pool.getConnection();
    try {
      const [rows] = await connection.execute(
        'SELECT id, username, email, role FROM users ORDER BY id ASC'
      );
      return rows;
    } finally {
      connection.release();
    }
  }

  static async findByUsername(username) {
    const connection = await pool.getConnection();
    try {
      const [rows] = await connection.execute(
        'SELECT id, username, email, password, role FROM users WHERE username = ?',
        [username]
      );
      return rows[0];
    } finally {
      connection.release();
    }
  }

  static async findById(id) {
    const connection = await pool.getConnection();
    try {
      const [rows] = await connection.execute(
        'SELECT id, username, email, password, role FROM users WHERE id = ?',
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
        'DELETE FROM users WHERE id = ?',
        [id]
      );
      return result;
    } finally {
      connection.release();
    }
  }

  static async findByUsernameOrEmail(identifier) {
    const connection = await pool.getConnection();
    try {
      const [rows] = await connection.execute(
        'SELECT id, username, email, password, role FROM users WHERE username = ? OR email = ? LIMIT 1',
        [identifier, identifier]
      );
      return rows[0] || null;
    } finally {
      connection.release();
    }
  }

  static async updatePassword(username, newPasswordHash) {
    const connection = await pool.getConnection();
    try {
      const [result] = await connection.execute(
        'UPDATE users SET password = ? WHERE username = ?',
        [newPasswordHash, username]
      );
      return result;
    } finally {
      connection.release();
    }
  }

  static async updatePasswordByEmail(email, newPasswordHash) {
    const connection = await pool.getConnection();
    try {
      const [result] = await connection.execute(
        'UPDATE users SET password = ? WHERE email = ?',
        [newPasswordHash, email]
      );
      return result;
    } finally {
      connection.release();
    }
  }
}

module.exports = User;
