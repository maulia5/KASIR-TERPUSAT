const express = require('express');
const AuthController = require('../controllers/authController');

const router = express.Router();

router.get('/', AuthController.docs);
router.get('/docs', AuthController.docs);
router.get('/users', AuthController.getAllUsers);
router.get('/users/:id', AuthController.getUserById);
router.delete('/users/:id', AuthController.deleteUser);
router.get('/register', AuthController.docs);
router.get('/login', AuthController.docs);
router.post('/register', AuthController.register);
router.post('/login', AuthController.login);
router.post('/request-reset', AuthController.requestPasswordReset);
router.post('/forgot-password', AuthController.requestPasswordReset);
router.post('/reset-password', AuthController.resetPassword);

module.exports = router;
