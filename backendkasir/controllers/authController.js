const User = require('../models/user');
const PasswordReset = require('../models/passwordReset');
const EmailService = require('../services/emailService');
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

  /**
   * POST /api/auth/request-reset
   * Mengirim kode verifikasi OTP 6 digit ke email pengguna
   */
  static async requestPasswordReset(req, res) {
    try {
      const body = req.body || {};
      const identifier = (body.identifier || body.email || body.username || '').trim();

      if (!identifier) {
        return res.status(400).json({
          success: false,
          error: 'Email atau username wajib diisi'
        });
      }

      const user = await User.findByUsernameOrEmail(identifier);
      if (!user) {
        return res.status(404).json({
          success: false,
          error: 'Akun dengan email atau username tersebut tidak ditemukan'
        });
      }

      if (!user.email) {
        return res.status(400).json({
          success: false,
          error: 'Akun ini tidak memiliki alamat email terdaftar'
        });
      }

      // Generate 6 digit numeric OTP
      const otpCode = crypto.randomInt(100000, 999999).toString();
      // Expiration: 15 menit
      const expiresAt = new Date(Date.now() + 15 * 60 * 1000);

      // Simpan ke database
      await PasswordReset.create(user.email, otpCode, expiresAt);

      // Kirim email
      const emailResult = await EmailService.sendPasswordResetOtp(user.email, user.username, otpCode);

      // Mask email untuk tampilan UI (contoh: "ma***@gmail.com")
      const [namePart, domainPart] = user.email.split('@');
      const maskedName = namePart.length > 2
        ? namePart.substring(0, 2) + '*'.repeat(Math.max(1, namePart.length - 2))
        : namePart + '***';
      const maskedEmail = `${maskedName}@${domainPart}`;

      res.status(200).json({
        success: true,
        message: 'Kode verifikasi reset kata sandi telah dikirim ke email Anda',
        email: user.email,
        maskedEmail: maskedEmail,
        expiresInMinutes: 15,
        simulated: emailResult.simulated || false,
        ...(emailResult.simulated ? { debugOtp: otpCode } : {})
      });
    } catch (error) {
      console.error('Error in requestPasswordReset:', error);
      res.status(500).json({ success: false, error: error.message });
    }
  }

  /**
   * POST /api/auth/reset-password
   * Memvalidasi OTP dan mereset kata sandi baru
   */
  static async resetPassword(req, res) {
    try {
      const body = req.body || {};
      const { email, username, code, otp, password, newPassword } = body;
      const targetPassword = newPassword || password;
      const targetCode = (code || otp || '').toString().trim();
      const identifier = (email || username || '').trim();

      if (!identifier || !targetCode || !targetPassword) {
        return res.status(400).json({
          success: false,
          error: 'Semua kolom wajib diisi (email/username, kode verifikasi, kata sandi baru)',
          required: ['email/username', 'code', 'password']
        });
      }

      if (targetPassword.length < 6) {
        return res.status(400).json({
          success: false,
          error: 'Kata sandi baru minimal 6 karakter'
        });
      }

      const user = await User.findByUsernameOrEmail(identifier);
      if (!user) {
        return res.status(404).json({ success: false, error: 'Pengguna tidak ditemukan' });
      }

      // Validasi OTP
      const validReset = await PasswordReset.findValid(user.email, targetCode);
      if (!validReset) {
        return res.status(400).json({
          success: false,
          error: 'Kode verifikasi salah atau sudah kadaluarsa (berlaku 15 menit)'
        });
      }

      // Hash password baru dan update user
      const hashedPassword = crypto.createHash('sha256').update(targetPassword).digest('hex');
      await User.updatePassword(user.username, hashedPassword);

      // Tandai OTP telah digunakan
      await PasswordReset.markAsUsed(validReset.id);

      res.status(200).json({
        success: true,
        message: 'Kata sandi berhasil diperbarui. Silakan masuk kembali.'
      });
    } catch (error) {
      console.error('Error in resetPassword:', error);
      res.status(500).json({ success: false, error: error.message });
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
        requestReset: {
          method: 'POST',
          path: '/api/auth/request-reset',
          body: ['identifier (username or email)']
        },
        resetPassword: {
          method: 'POST',
          path: '/api/auth/reset-password',
          body: ['email or username', 'code', 'password']
        }
      }
    });
  }
}

module.exports = AuthController;
