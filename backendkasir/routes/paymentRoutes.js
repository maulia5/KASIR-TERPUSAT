const express = require('express');
const PaymentController = require('../controllers/paymentController');

const router = express.Router();

router.get('/config', PaymentController.getConfig);
router.post('/charge', PaymentController.createCharge);
router.get('/status/:token', PaymentController.checkStatus);
router.post('/simulate-success', PaymentController.simulateSuccess);
router.post('/webhook', PaymentController.webhook);

module.exports = router;
