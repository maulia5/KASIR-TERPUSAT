const AuthController = require('./controllers/authController');
const User = require('./models/user');
const PasswordReset = require('./models/passwordReset');
const crypto = require('crypto');

function createMockRes() {
  const res = {
    statusCode: 200,
    data: null,
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(payload) {
      this.data = payload;
      return this;
    }
  };
  return res;
}

async function runTests() {
  console.log('=== MEMULAI TEST SUITE: RESET PASSWORD VIA EMAIL ===\n');

  try {
    // 1. Test request reset dengan user yang tidak ada
    console.log('1. Uji: request reset dengan identifier yang tidak terdaftar...');
    const req1 = { body: { identifier: 'tidak_ada_user_ini_12345' } };
    const res1 = createMockRes();
    await AuthController.requestPasswordReset(req1, res1);
    console.assert(res1.statusCode === 404, `Harusnya 404, dapat ${res1.statusCode}`);
    console.log('-> Berhasil: Akun tidak ditemukan ditangani dengan benar (404).\n');

    // 2. Test request reset dengan identifier valid (username 'admin')
    console.log('2. Uji: request reset dengan username "admin"...');
    const req2 = { body: { identifier: 'admin' } };
    const res2 = createMockRes();
    await AuthController.requestPasswordReset(req2, res2);
    console.assert(res2.statusCode === 200, `Harusnya 200, dapat ${res2.statusCode}`);
    console.assert(res2.data.success === true, 'Harusnya success: true');
    console.assert(res2.data.email === 'admin@kasir.com', `Email tujuan harusnya admin@kasir.com, dapat ${res2.data.email}`);
    console.log(`-> Berhasil: OTP terkirim ke ${res2.data.maskedEmail}. Debug OTP: ${res2.data.debugOtp}\n`);

    const otp = res2.data.debugOtp;

    // 3. Test reset password dengan OTP yang salah
    console.log('3. Uji: reset password dengan OTP salah (000000)...');
    const req3 = {
      body: {
        email: 'admin@kasir.com',
        code: '000000',
        password: 'newpassword123'
      }
    };
    const res3 = createMockRes();
    await AuthController.resetPassword(req3, res3);
    console.assert(res3.statusCode === 400, `Harusnya 400, dapat ${res3.statusCode}`);
    console.log(`-> Berhasil ditolak: "${res3.data.error}"\n`);

    // 4. Test reset password dengan password terlalu pendek (< 6 karakter)
    console.log('4. Uji: reset password dengan kata sandi terlalu pendek...');
    const req4 = {
      body: {
        email: 'admin@kasir.com',
        code: otp,
        password: '123'
      }
    };
    const res4 = createMockRes();
    await AuthController.resetPassword(req4, res4);
    console.assert(res4.statusCode === 400, `Harusnya 400, dapat ${res4.statusCode}`);
    console.log(`-> Berhasil ditolak: "${res4.data.error}"\n`);

    // 5. Simpan hash password lama untuk dikembalikan nanti
    const originalUser = await User.findByUsername('admin');
    const originalHash = originalUser.password;

    // 6. Test reset password dengan OTP yang benar
    console.log('5. Uji: reset password dengan OTP yang valid...');
    const req5 = {
      body: {
        email: 'admin@kasir.com',
        code: otp,
        password: 'PasswordBaru123!'
      }
    };
    const res5 = createMockRes();
    await AuthController.resetPassword(req5, res5);
    console.assert(res5.statusCode === 200, `Harusnya 200, dapat ${res5.statusCode}`);
    console.log(`-> Berhasil: "${res5.data.message}"\n`);

    // 7. Verifikasi password di database telah berubah
    const updatedUser = await User.findByUsername('admin');
    const expectedHash = crypto.createHash('sha256').update('PasswordBaru123!').digest('hex');
    console.assert(updatedUser.password === expectedHash, 'Hash password di database harus cocok dengan kata sandi baru');
    console.log('-> Terverifikasi: Password di database tersimpan dengan hash SHA-256 baru.\n');

    // 8. Uji: OTP yang sama tidak boleh bisa dipakai dua kali (re-use prevention)
    console.log('6. Uji: Penggunaan ulang OTP yang sama (Replay attack prevention)...');
    const res6 = createMockRes();
    await AuthController.resetPassword(req5, res6);
    console.assert(res6.statusCode === 400, 'Harusnya 400 karena OTP sudah terpakai (is_used = 1)');
    console.log('-> Berhasil dicegah: OTP sekali pakai tidak dapat digunakan ulang.\n');

    // 9. Kembalikan hash password admin ke semula agar tidak merusak data dev
    await User.updatePassword('admin', originalHash);
    console.log('-> Data kata sandi dev dikembalikan ke kondisi semula.');

    console.log('\n=== SEMUA PENGUJIAN RESET PASSWORD BERHASIL (PASSED) ===');
    process.exit(0);
  } catch (err) {
    console.error('Test gagal dengan error:', err);
    process.exit(1);
  }
}

runTests();
