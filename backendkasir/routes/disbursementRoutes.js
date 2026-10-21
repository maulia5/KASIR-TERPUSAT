const express = require('express');
const router = express.Router();
const DisbursementController = require('../controllers/disbursementController');

// GET Matriks Rekonsiliasi Kasir Pusat
router.get('/reconciliation', DisbursementController.getReconciliation);

// GET Ringkasan Saldo Seluruh Stan
router.get('/stans', DisbursementController.getStanSettlementList);

// GET Detail Stan & Riwayat Stan Spesifik
router.get('/stan/:userId', DisbursementController.getStanDisbursementDetail);

// POST Eksekusi Pencairan Dana (Single Stan atau Batch Auto-Settlement)
router.post('/process', DisbursementController.processDisbursement);

// GET Riwayat Seluruh Pencairan Dana
router.get('/history', DisbursementController.getHistory);

// GET & POST Rekening Stan
router.get('/account/:userId', DisbursementController.getAccount);
router.post('/account', DisbursementController.saveAccount);

module.exports = router;
