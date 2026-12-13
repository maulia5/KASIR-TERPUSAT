const express = require('express');
const TransaksiController = require('../controllers/transaksiController');

const router = express.Router();

router.get('/docs', TransaksiController.docs);

router.post('/', TransaksiController.create);
router.get('/', TransaksiController.getAll);
router.get('/export-excel', TransaksiController.exportExcel);
router.get('/:id', TransaksiController.getById);
router.put('/:id/status', TransaksiController.updateStatus);
router.put('/:id/pay', TransaksiController.pay);
router.put('/:token/append', TransaksiController.append);
router.delete('/:id', TransaksiController.delete);

module.exports = router;
