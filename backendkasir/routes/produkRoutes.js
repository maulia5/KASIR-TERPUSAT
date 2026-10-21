const express = require('express');
const ProdukController = require('../controllers/produkController');
const multer = require('multer');
const fs = require('fs');
const path = require('path');

const router = express.Router();

const uploadDir = path.join(__dirname, '..', 'uploads');

if (!fs.existsSync(uploadDir)) {
	fs.mkdirSync(uploadDir, { recursive: true });
}

const storage = multer.diskStorage({
	destination: (_, __, cb) => cb(null, uploadDir),
	filename: (_, file, cb) => {
		const uniqueSuffix = `${Date.now()}-${Math.round(Math.random() * 1e9)}`;
		const extension = path.extname(file.originalname) || '';
			cb(null, `product-${uniqueSuffix}${extension}`);
	}
});

const upload = multer({ storage });

router.get('/docs', (req, res) => {
	res.json({
		message: 'Products endpoints ready',
		routes: {
			list: { method: 'GET', path: '/api/products' },
			detail: { method: 'GET', path: '/api/products/:id' },
			create: {
				method: 'POST',
				path: '/api/products',
				body: ['kode', 'nama', 'harga', 'deskripsi', 'kategori', 'stok', 'gambar']
			},
			update: {
				method: 'PUT',
				path: '/api/products/:id',
				body: ['kode', 'nama', 'harga', 'deskripsi', 'kategori', 'stok', 'gambar']
			},
			delete: { method: 'DELETE', path: '/api/products/:id' },
			legacy: {
				list: '/api/produk',
				detail: '/api/produk/:id'
			}
		}
	});
});

router.post('/', upload.single('gambar'), ProdukController.create);
router.get('/', ProdukController.getAll);
router.get('/low-stock', ProdukController.getLowStock);
router.post('/:id/restock', ProdukController.restock);
router.get('/:id', ProdukController.getById);
router.put('/:id', upload.single('gambar'), ProdukController.update);
router.delete('/:id', ProdukController.delete);

module.exports = router;
