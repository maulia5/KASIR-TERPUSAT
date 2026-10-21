const User = require('../models/user');
const crypto = require('crypto');

class AuthController {
  static async getAllUsers(req, res) {
    try {
      const users = await User.findAll();
      res.status(200).json({ users });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  static async getUserById(req, res) {
    try {
      const { id } = req.params;
      const user = await User.findById(id);

      if (!user) {
        return res.status(404).json({ error: 'User not found' });
      }

      const safeUser = {
        id: user.id,
        username: user.username,
        email: user.email,
        role: user.role,
        created_at: user.created_at,
        updated_at: user.updated_at
      };

      res.status(200).json({ user: safeUser });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  static async deleteUser(req, res) {
    try {
      const { id } = req.params;
      const user = await User.findById(id);

      if (!user) {
        return res.status(404).json({ error: 'User not found' });
      }

      await User.delete(id);
      res.status(200).json({ message: 'User deleted successfully' });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  static async register(req, res) {
    try {
      const body = req.body || {};
      const { username, email, password, role } = body;

      if (!username || !email || !password) {
        return res.status(400).json({
          error: 'Missing required fields',
          required: ['username', 'email', 'password']
        });
      }

      const normalizedRole = (role || 'kasir').toString().toLowerCase();
      const resolvedRole = normalizedRole === 'umkm' ? 'kantin' : normalizedRole;

      if (!['kasir', 'kantin', 'umkm'].includes(normalizedRole)) {
        return res.status(400).json({
          error: 'Invalid role',
          allowed: ['kasir', 'kantin', 'umkm']
        });
      }

      const existingUser = await User.findByUsername(username);
      if (existingUser) {
        return res.status(400).json({ error: 'Username already exists' });
      }

      const hashedPassword = crypto.createHash('sha256').update(password).digest('hex');
      await User.create(username, email, hashedPassword, resolvedRole);

      res.status(201).json({ message: 'User registered successfully', role: resolvedRole });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  static async login(req, res) {
    try {
      const body = req.body || {};
      const { username, password } = body;

      if (!username || !password) {
        return res.status(400).json({
          error: 'Missing required fields',
          required: ['username', 'password']
        });
      }

      const user = await User.findByUsername(username);
      if (!user) {
        return res.status(401).json({ error: 'Invalid username or password' });
      }

      const hashedPassword = crypto.createHash('sha256').update(password).digest('hex');
      if (user.password !== hashedPassword) {
        return res.status(401).json({ error: 'Invalid username or password' });
      }

      res.status(200).json({
        message: 'Login successful',
        user: { id: user.id, username: user.username, email: user.email, role: user.role }
      });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  static async resetPassword(req, res) {
    try {
      const body = req.body || {};
      const { username, password } = body;

      if (!username || !password) {
        return res.status(400).json({
          error: 'Missing required fields',
          required: ['username', 'password']
        });
      }

      if (password.length < 6) {
        return res.status(400).json({
          error: 'Password minimal 6 karakter'
        });
      }

      const user = await User.findByUsername(username);
      if (!user) {
        return res.status(404).json({ error: 'Username tidak ditemukan' });
      }

      const hashedPassword = crypto.createHash('sha256').update(password).digest('hex');
      await User.updatePassword(username, hashedPassword);

      res.status(200).json({ message: 'Kata sandi berhasil diperbarui' });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }

  static docs(req, res) {
    res.json({
      message: 'Auth endpoints ready',
      routes: {
        users: {
          method: 'GET',
          path: '/api/auth/users'
        },
        userById: {
          method: 'GET',
          path: '/api/auth/users/:id'
        },
        deleteUser: {
          method: 'DELETE',
          path: '/api/auth/users/:id'
        },
        register: {
          method: 'POST',
          path: '/api/auth/register',
          body: ['username', 'email', 'password', 'role: kasir|kantin (optional)']
        },
        login: {
          method: 'POST',
          path: '/api/auth/login',
          body: ['username', 'password']
        },
        resetPassword: {
          method: 'POST',
          path: '/api/auth/reset-password',
          body: ['username', 'password']
        }
      }
    });
  }
}

module.exports = AuthController;
