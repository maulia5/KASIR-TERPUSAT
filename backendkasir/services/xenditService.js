const config = require('../config');

const BANK_CHANNEL_MAP = {
  'bank bca': 'ID_BCA',
  'bca': 'ID_BCA',
  'bank mandiri': 'ID_MANDIRI',
  'mandiri': 'ID_MANDIRI',
  'bank bri': 'ID_BRI',
  'bri': 'ID_BRI',
  'bank bni': 'ID_BNI',
  'bni': 'ID_BNI',
  'bank bsi (bank syariah indonesia)': 'ID_BSI',
  'bank bsi': 'ID_BSI',
  'bsi': 'ID_BSI',
  'bank btn': 'ID_BTN',
  'btn': 'ID_BTN',
  'bank cimb niaga': 'ID_CIMB',
  'cimb niaga': 'ID_CIMB',
  'cimb': 'ID_CIMB',
  'bank permata': 'ID_PERMATA',
  'permata': 'ID_PERMATA',
  'bank danamon': 'ID_DANAMON',
  'danamon': 'ID_DANAMON',
  'bank panin': 'ID_PANIN',
  'panin': 'ID_PANIN',
  'bank mega': 'ID_MEGA',
  'mega': 'ID_MEGA',
  'bank jatim': 'ID_JATIM',
  'jatim': 'ID_JATIM',
  'bank bjb': 'ID_BJB',
  'bjb': 'ID_BJB',
  'bank jateng': 'ID_JATENG',
  'jateng': 'ID_JATENG',
  'dana wallet': 'ID_DANA',
  'dana': 'ID_DANA',
  'gopay': 'ID_GOPAY',
  'ovo cash': 'ID_OVO',
  'ovo': 'ID_OVO',
  'shopeepay': 'ID_SHOPEEPAY',
  'linkaja': 'ID_LINKAJA'
};

/**
 * Service integrasi Payment Gateway Xendit (QRIS Dinamis & Payouts/Disbursement v2).
 * Otomatis aktif ketika XENDIT_SECRET_KEY diisi di .env, dan kembali ke mode simulator jika kosong.
 */
class XenditService {
  static getSecretKey() {
    return config.paymentGateway.xenditSecretKey;
  }

  static isEnabled() {
    const provider = config.paymentGateway.provider;
    if (provider === 'simulator') return false;
    return Boolean(this.getSecretKey());
  }

  static isSandbox() {
    const key = this.getSecretKey();
    return key.startsWith('xnd_development_');
  }

  static getModeLabel() {
    if (!this.isEnabled()) return 'simulator';
    return this.isSandbox() ? 'xendit_sandbox' : 'xendit_live';
  }

  static getAuthHeader() {
    const token = Buffer.from(`${this.getSecretKey()}:`).toString('base64');
    return `Basic ${token}`;
  }

  static mapChannelCode(bankName) {
    const raw = (bankName || '').trim();
    if (!raw) return 'ID_BCA';

    const normalized = raw.toLowerCase();
    if (BANK_CHANNEL_MAP[normalized]) {
      return BANK_CHANNEL_MAP[normalized];
    }

    for (const [key, code] of Object.entries(BANK_CHANNEL_MAP)) {
      if (normalized.includes(key)) return code;
    }

    const upper = raw.toUpperCase().replace(/[^A-Z0-9_]/g, '');
    if (upper.startsWith('ID_')) return upper;
    return `ID_${upper.replace(/^BANK/, '') || 'BCA'}`;
  }

  static async request(path, { method = 'GET', headers = {}, body = null } = {}) {
    const url = `${config.paymentGateway.xenditBaseUrl}${path}`;
    const response = await fetch(url, {
      method,
      headers: {
        'Authorization': this.getAuthHeader(),
        'Content-Type': 'application/json',
        ...headers
      },
      body: body ? JSON.stringify(body) : undefined
    });

    const text = await response.text();
    let json = {};
    try {
      json = text ? JSON.parse(text) : {};
    } catch (_) {
      json = { raw: text };
    }

    if (!response.ok) {
      const msg = json.message || json.error_code || text || `HTTP ${response.status}`;
      const error = new Error(`Xendit API Error: ${msg}`);
      error.statusCode = response.status;
      error.gatewayPayload = json;
      throw error;
    }

    return json;
  }

  /**
   * Membuat QRIS Dinamis melalui Xendit QR Codes API (api-version: 2022-07-31)
   */
  static async createDynamicQris({ referenceId, amount, expiresAt }) {
    const payload = {
      reference_id: referenceId,
      type: 'DYNAMIC',
      currency: 'IDR',
      amount: Math.round(Number(amount))
    };
    if (expiresAt) {
      payload.expires_at = expiresAt;
    }

    return this.request('/qr_codes', {
      method: 'POST',
      headers: { 'api-version': '2022-07-31' },
      body: payload
    });
  }

  /**
   * Mengambil daftar pembayaran dari sebuah QRIS Xendit untuk polling status
   */
  static async getQrisPayments(qrId) {
    return this.request(`/qr_codes/${encodeURIComponent(qrId)}/payments`, {
      method: 'GET',
      headers: { 'api-version': '2022-07-31' }
    });
  }

  /**
   * Simulasi pembayaran QRIS sukses langsung di Xendit Sandbox
   */
  static async simulateQrisPayment({ qrId, amount }) {
    return this.request(`/qr_codes/${encodeURIComponent(qrId)}/payments/simulate`, {
      method: 'POST',
      headers: { 'api-version': '2022-07-31' },
      body: { amount: Math.round(Number(amount)) }
    });
  }

  /**
   * Mengirim pencairan dana (Payouts v2) ke rekening bank atau e-wallet mitra kantin
   */
  static async createPayout({
    referenceId,
    bankName,
    accountNumber,
    accountHolderName,
    amount,
    description
  }) {
    const channelCode = this.mapChannelCode(bankName);
    const cleanAccountNumber = String(accountNumber || '').replace(/\s+/g, '');

    return this.request('/v2/payouts', {
      method: 'POST',
      headers: {
        'Idempotency-key': referenceId
      },
      body: {
        reference_id: referenceId,
        channel_code: channelCode,
        channel_properties: {
          account_number: cleanAccountNumber,
          account_holder_name: String(accountHolderName || '').trim()
        },
        amount: Math.round(Number(amount)),
        currency: 'IDR',
        description: description || `Pencairan omzet kantin (${referenceId})`
      }
    });
  }

  /**
   * Mengambil saldo penampung aktif di akun Xendit (GET /balance?account_type=CASH)
   */
  static async getBalance() {
    return this.request('/balance?account_type=CASH', {
      method: 'GET'
    });
  }

  static verifyWebhookToken(req) {
    const expected = config.paymentGateway.xenditWebhookToken;
    if (!expected) return true;
    const received = req.headers['x-callback-token'];
    return received === expected;
  }
}

module.exports = XenditService;
