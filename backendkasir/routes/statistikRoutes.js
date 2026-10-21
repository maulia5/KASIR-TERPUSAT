const express = require('express');
const StatistikController = require('../controllers/statistikController');

const router = express.Router();

router.get('/docs', StatistikController.docs);
router.get('/summary', StatistikController.getDashboardSummary);
router.get('/hari-ini', StatistikController.getTotalHariIni);
router.get('/produk-terlaris', StatistikController.getProdukTerlaris);
router.get('/status-stok', StatistikController.getStatusStok);
router.get('/revenue-kategori', StatistikController.getRevenueKategori);
router.get('/transaksi-per-jam', StatistikController.getTransaksiPerJam);

module.exports = router;
