const nodemailer = require('nodemailer');
const config = require('../config');

class EmailService {
  /**
   * Mendapatkan transporter nodemailer (atau null jika belum terkonfigurasi)
   */
  static getTransporter() {
    const { smtp } = config;
    if (!smtp.user || !smtp.pass) {
      return null;
    }

    return nodemailer.createTransport({
      host: smtp.host,
      port: smtp.port,
      secure: smtp.secure,
      auth: {
        user: smtp.user,
        pass: smtp.pass
      }
    });
  }

  /**
   * Mengirim email kode verifikasi OTP untuk reset kata sandi
   * @param {string} email - Alamat email tujuan
   * @param {string} username - Nama pengguna
   * @param {string} otpCode - 6 digit kode OTP
   * @returns {Promise<{success: boolean, simulated: boolean, message: string}>}
   */
  static async sendPasswordResetOtp(email, username, otpCode) {
    const transporter = this.getTransporter();

    // Mode Simulasi / Development jika SMTP belum dikonfigurasi
    if (!transporter) {
      console.log('\n============================================================');
      console.log(' [SIMULASI EMAIL / DEV MODE] KODE RESET KATA SANDI');
      console.log(` Tujuan  : ${email} (${username || 'User'})`);
      console.log(` Kode OTP: >>> ${otpCode} <<<`);
      console.log(' Masa Berlaku: 15 Menit');
      console.log(' (Tips: Konfigurasikan SMTP_USER & SMTP_PASS di .env untuk email asli)');
      console.log('============================================================\n');

      return {
        success: true,
        simulated: true,
        message: 'Kode OTP telah dicatat (Mode Pengujian Lokal)'
      };
    }

    // Template HTML Email Responsif & Modern
    const htmlContent = `
    <!DOCTYPE html>
    <html lang="id">
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <title>Reset Kata Sandi</title>
      <style>
        body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; background-color: #F8F9FA; margin: 0; padding: 20px; color: #1E293B; }
        .card { max-width: 500px; margin: 0 auto; background: #FFFFFF; border-radius: 16px; border: 1px solid #E2E8F0; overflow: hidden; box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05); }
        .header { background: linear-gradient(135deg, #10B981, #059669); padding: 28px 24px; text-align: center; color: #FFFFFF; }
        .header h1 { margin: 0; font-size: 22px; font-weight: 700; }
        .header p { margin: 6px 0 0; font-size: 13px; opacity: 0.9; }
        .content { padding: 28px 24px; }
        .greeting { font-size: 16px; font-weight: 600; margin-bottom: 12px; }
        .desc { font-size: 14px; line-height: 1.6; color: #475569; margin-bottom: 24px; }
        .otp-container { text-align: center; margin: 24px 0; }
        .otp-badge { display: inline-block; background-color: #ECFDF5; border: 2px dashed #10B981; border-radius: 12px; padding: 14px 28px; font-size: 32px; font-weight: 800; letter-spacing: 6px; color: #047857; }
        .note { background-color: #FEF3C7; border-left: 4px solid #F59E0B; padding: 12px 14px; border-radius: 4px; font-size: 13px; color: #92400E; margin-top: 20px; line-height: 1.5; }
        .footer { border-top: 1px solid #F1F5F9; padding: 16px 24px; text-align: center; font-size: 12px; color: #94A3B8; background-color: #F8FAFC; }
      </style>
    </head>
    <body>
      <div class="card">
        <div class="header">
          <h1>Kantin Hub</h1>
          <p>Sistem Kasir Terpusat</p>
        </div>
        <div class="content">
          <div class="greeting">Halo ${username || 'Pengguna'},</div>
          <div class="desc">
            Kami menerima permintaan untuk mereset kata sandi akun Anda. Gunakan kode verifikasi di bawah ini untuk melanjutkan:
          </div>
          <div class="otp-container">
            <div class="otp-badge">${otpCode}</div>
          </div>
          <div class="note">
            <strong>Perhatian:</strong> Kode ini hanya berlaku selama <strong>15 menit</strong>. Jangan pernah membagikan kode verifikasi ini kepada siapa pun, termasuk staf kami.
          </div>
          <div class="desc" style="margin-top: 20px; margin-bottom: 0;">
            Jika Anda tidak merasa melakukan permintaan ini, Anda dapat mengabaikan email ini dan kata sandi Anda tetap aman.
          </div>
        </div>
        <div class="footer">
          &copy; ${new Date().getFullYear()} Kantin Hub. Hak Cipta Dilindungi.
        </div>
      </div>
    </body>
    </html>
    `;

    const textContent = `Halo ${username || 'Pengguna'},\n\n` +
      `Kode verifikasi reset kata sandi Anda adalah: ${otpCode}\n\n` +
      `Kode ini berlaku selama 15 menit. Jangan berikan kode ini kepada siapa pun.\n` +
      `Jika Anda tidak meminta perubahan kata sandi, abaikan pesan ini.\n\n` +
      `Kantin Hub - Sistem Kasir Terpusat`;

    try {
      await transporter.sendMail({
        from: config.smtp.from,
        to: email,
        subject: `[Kantin Hub] Kode Verifikasi Reset Kata Sandi: ${otpCode}`,
        text: textContent,
        html: htmlContent
      });

      return {
        success: true,
        simulated: false,
        message: 'Email berhasil dikirim ke alamat tujuan'
      };
    } catch (error) {
      console.error('Gagal mengirim email via SMTP:', error.message);
      throw new Error(`Gagal mengirim email verifikasi: ${error.message}`);
    }
  }
}

module.exports = EmailService;
