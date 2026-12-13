require('dotenv').config();

module.exports = {
  port: process.env.PORT || 3000,
  db: {
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'kasir_umkm'
  },
  jwt: {
    secret: process.env.JWT_SECRET || 'your-secret-key-change-this',
    expiresIn: '24h'
  },
  smtp: {
    host: process.env.SMTP_HOST || 'smtp.gmail.com',
    port: parseInt(process.env.SMTP_PORT || '587', 10),
    secure: process.env.SMTP_SECURE === 'true',
    user: process.env.SMTP_USER || '',
    pass: process.env.SMTP_PASS || '',
    from: process.env.EMAIL_FROM || '"Kantin Hub" <no-reply@kantinhub.local>'
  },
  paymentGateway: {
    provider: (process.env.PAYMENT_GATEWAY_PROVIDER || 'auto').toLowerCase(),
    xenditSecretKey: (process.env.XENDIT_SECRET_KEY || '').trim(),
    xenditWebhookToken: (process.env.XENDIT_WEBHOOK_TOKEN || '').trim(),
    xenditBaseUrl: (process.env.XENDIT_BASE_URL || 'https://api.xendit.co').replace(/\/+$/, '')
  }
};
