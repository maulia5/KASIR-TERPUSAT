import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'dart:ui';

import '../models/kasir_models.dart';
import '../viewmodels/dashboard_kantin_provider.dart';
import '../viewmodels/produk_provider.dart';
import '../theme/app_colors.dart';

class ProdukScreen extends StatelessWidget {
  final int userId;
  const ProdukScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ProdukProvider>(
      create: (_) => ProdukProvider()..loadProducts(userId),
      child: ProdukScreenBody(userId: userId),
    );
  }
}

class ProdukScreenBody extends StatefulWidget {
  final int userId;
  const ProdukScreenBody({super.key, required this.userId});

  @override
  State<ProdukScreenBody> createState() => _ProdukScreenBodyState();
}

class _ProdukScreenBodyState extends State<ProdukScreenBody> {
  final ImagePicker _picker = ImagePicker();
  String _searchQuery = '';
  String _stockFilter = 'all'; // 'all', 'warning', 'habis'

  Widget _buildStockFilterChip(String key, String label, IconData icon, Color activeColor, bool isDark) {
    final isSelected = _stockFilter == key;
    return InkWell(
      onTap: () => setState(() => _stockFilter = key),
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withOpacity(0.14)
              : (isDark ? const Color(0xFF1E1E22) : Colors.white),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? activeColor : (isDark ? Colors.white12 : Colors.black12),
            width: isSelected ? 1.6 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: isSelected ? activeColor : (isDark ? Colors.white60 : Colors.black54)),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? activeColor : (isDark ? Colors.white70 : Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon, bool isDark) {
    final c = AppColors.adaptive(isDark);
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: c.textTertiary, fontSize: 13),
      prefixIcon:
          Icon(icon, color: isDark ? c.textSecondary : c.primary, size: 20),
      filled: true,
      fillColor: c.surfaceLow,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c.outline, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c.primary, width: 1.8),
      ),
    );
  }

  Widget _productImage({
    String? imageUrl,
    Uint8List? bytes,
    required bool isDark,
  }) {
    if (bytes != null) return Image.memory(bytes, fit: BoxFit.cover);
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: isDark ? Colors.grey.shade700 : Colors.grey.shade400,
            size: 36,
          ),
        ),
      );
    }
    return Center(
      child: Icon(
        Icons.restaurant_menu_rounded,
        color: isDark ? Colors.grey.shade700 : Colors.grey.shade400,
        size: 38,
      ),
    );
  }

  Future<void> _showPopup({
    required String title,
    required String message,
    bool isError = false,
  }) async {
    final isDark = context.read<DashboardKantinProvider>().isDarkMode;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: isDark ? const Color(0xFF1A1A1E) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 300),
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isError
                          ? Colors.red.withValues(alpha: 0.1)
                          : const Color(0xFF005F5A).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isError ? Icons.close_rounded : Icons.check_rounded,
                      size: 24,
                      color: isError ? Colors.red : const Color(0xFF005F5A),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      color: isDark ? Colors.grey.shade400 : Colors.black54,
                      height: 1.4,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isError
                            ? const Color(0xFFBA1A1A)
                            : const Color(0xFF005F5A),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'OK',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showProductDialog({Product? product}) async {
    final provider = context.read<ProdukProvider>();
    final nameController = TextEditingController(text: product?.name ?? '');
    final priceController = TextEditingController(
      text: product?.price.toString() ?? '',
    );
    final stockController = TextEditingController(
      text: product?.stock.toString() ?? '',
    );
    final minStockController = TextEditingController(
      text: (product?.minStock ?? 5).toString(),
    );
    final categoryController = TextEditingController(
      text: product?.category ?? '',
    );
    final descriptionController = TextEditingController(
      text: product?.description ?? '',
    );

    XFile? selectedImage;
    Uint8List? selectedBytes;
    bool saving = false;
    final isDark = context.read<DashboardKantinProvider>().isDarkMode;

    await showDialog<void>(
      context: context,
      barrierDismissible: !saving,
      builder: (dialogContext) {
        final rootNavigator = Navigator.of(dialogContext);

        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Future<void> pickImage() async {
              final picked = await _picker.pickImage(
                source: ImageSource.gallery,
                imageQuality: 80,
              );
              if (picked == null) return;
              final bytes = await picked.readAsBytes();
              setDialogState(() {
                selectedImage = picked;
                selectedBytes = bytes;
              });
            }

            Future<void> saveProduct() async {
              final name = nameController.text.trim();
              final price = int.tryParse(priceController.text.trim()) ?? 0;
              final stock = int.tryParse(stockController.text.trim()) ?? 0;
              final minStock = int.tryParse(minStockController.text.trim()) ?? 5;
              final category = categoryController.text.trim();
              final description = descriptionController.text.trim();

              if (name.isEmpty || price <= 0 || stock < 0 || minStock < 0) {
                _showPopup(
                  title: 'Peringatan',
                  message: 'Isi data produk dengan benar.',
                  isError: true,
                );
                return;
              }

              setDialogState(() => saving = true);

              try {
                if (product == null) {
                  await provider.createProduct(
                    name: name,
                    price: price,
                    stock: stock,
                    minStock: minStock,
                    category: category.isEmpty ? null : category,
                    description: description.isEmpty ? null : description,
                    imageFile: selectedImage,
                    userId: widget.userId,
                  );
                } else {
                  await provider.updateProduct(
                    Product(
                      id: product.id,
                      name: name,
                      price: price,
                      stock: stock,
                      minStock: minStock,
                      imageUrl: product.imageUrl,
                      userId: product.userId,
                      category: category.isEmpty ? null : category,
                      description: description.isEmpty ? null : description,
                    ),
                    imageFile: selectedImage,
                  );
                }

                await provider.loadProducts(widget.userId);

                if (!mounted) return;
                rootNavigator.pop();
                _showPopup(
                  title: 'Berhasil',
                  message: product == null
                      ? 'Produk berhasil ditambahkan ke menu kantin Anda.'
                      : 'Produk berhasil diperbarui dengan sukses.',
                );
              } catch (error) {
                setDialogState(() => saving = false);
                if (!mounted) return;
                _showPopup(
                  title: 'Gagal',
                  message: 'Terjadi kesalahan: $error',
                  isError: true,
                );
              }
            }

            return Dialog(
              backgroundColor: isDark ? const Color(0xFF1A1A1E) : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                constraints: const BoxConstraints(maxWidth: 340),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF005F5A), Color(0xFF7DD6CE)],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.restaurant_menu_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        product == null
                            ? 'Tambah Menu Baru'
                            : 'Edit Menu Kantin',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Isi data produk dengan lengkap dan benar.',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 12,
                          color: isDark ? Colors.grey.shade400 : Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        height: 120,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF121214)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF2C2C30)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: _productImage(
                                imageUrl: product?.imageUrl,
                                bytes: selectedBytes,
                                isDark: isDark,
                              ),
                            ),
                            Positioned(
                              bottom: 6,
                              right: 6,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: BackdropFilter(
                                  filter:
                                      ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                                  child: Container(
                                    color: Colors.black.withOpacity(0.4),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: saving ? null : pickImage,
                                        child: const Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 5),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.photo_library_outlined,
                                                color: Colors.white,
                                                size: 12,
                                              ),
                                              SizedBox(width: 4),
                                              Text(
                                                'Unggah Gambar',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Text Fields with Compact Style
                      TextField(
                        controller: nameController,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                          fontSize: 14,
                        ),
                        decoration: _inputDecoration(
                          'Nama Menu (misal: Nasi Goreng Gila)',
                          Icons.shopping_bag_outlined,
                          isDark,
                        ).copyWith(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: AppColors.adaptive(isDark).outline,
                                width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: AppColors.adaptive(isDark).primary,
                                width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                          fontSize: 14,
                        ),
                        decoration: _inputDecoration(
                          'Harga Menu (Rp)',
                          Icons.payments_outlined,
                          isDark,
                        ).copyWith(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: AppColors.adaptive(isDark).outline,
                                width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: AppColors.adaptive(isDark).primary,
                                width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: stockController,
                        keyboardType: TextInputType.number,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                          fontSize: 14,
                        ),
                        decoration: _inputDecoration(
                          'Stok Tersedia',
                          Icons.inventory_outlined,
                          isDark,
                        ).copyWith(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: AppColors.adaptive(isDark).outline,
                                width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: AppColors.adaptive(isDark).primary,
                                width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: minStockController,
                        keyboardType: TextInputType.number,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                          fontSize: 14,
                        ),
                        decoration: _inputDecoration(
                          'Batas Minimum Stok (Peringatan Dini)',
                          Icons.warning_amber_rounded,
                          isDark,
                        ).copyWith(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: AppColors.adaptive(isDark).outline,
                                width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: AppColors.adaptive(isDark).primary,
                                width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Dropdown for Category
                      DropdownButtonFormField<String>(
                        value: ['Makanan', 'Minuman', 'Camilan']
                                .contains(categoryController.text)
                            ? categoryController.text
                            : null,
                        items: ['Makanan', 'Minuman', 'Camilan']
                            .map((cat) => DropdownMenuItem(
                                  value: cat,
                                  child: Text(cat,
                                      style: const TextStyle(fontSize: 14)),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            categoryController.text = val;
                          }
                        },
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                          fontSize: 14,
                        ),
                        dropdownColor:
                            isDark ? const Color(0xFF1E1E22) : Colors.white,
                        decoration: _inputDecoration(
                          'Pilih Kategori Menu',
                          Icons.category_outlined,
                          isDark,
                        ).copyWith(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: AppColors.adaptive(isDark).outline,
                                width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: AppColors.adaptive(isDark).primary,
                                width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: descriptionController,
                        maxLines: 2,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                          fontSize: 14,
                        ),
                        decoration: _inputDecoration(
                          'Deskripsi Menu (detail porsi, kepedasan, dll.)',
                          Icons.description_outlined,
                          isDark,
                        ).copyWith(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: AppColors.adaptive(isDark).outline,
                                width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: AppColors.adaptive(isDark).primary,
                                width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: saving
                                  ? null
                                  : () => Navigator.pop(dialogContext),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                side: BorderSide(
                                  color: isDark
                                      ? const Color(0xFF3F4948)
                                      : const Color(0xFFCBD5E1),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Batal',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  color:
                                      isDark ? Colors.white70 : Colors.black87,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: saving ? null : saveProduct,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF005F5A),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: saving
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Simpan',
                                      style: TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    minStockController.dispose();
    categoryController.dispose();
    descriptionController.dispose();
  }

  Future<void> _deleteProduct(Product product) async {
    final provider = context.read<ProdukProvider>();
    final isDark = context.read<DashboardKantinProvider>().isDarkMode;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: isDark ? const Color(0xFF1A1A1E) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 300),
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      size: 24,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Hapus Menu?',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Menu "${product.name}" akan dihapus secara permanen dari daftar kantin Anda.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      color: isDark ? Colors.grey.shade400 : Colors.black54,
                      height: 1.4,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(dialogContext, false),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: BorderSide(
                              color: isDark
                                  ? const Color(0xFF3F4948)
                                  : const Color(0xFFCBD5E1),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Batal',
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              color: isDark ? Colors.white70 : Colors.black87,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(dialogContext, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Hapus',
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (confirm != true) return;

    try {
      await provider.deleteProduct(product.id, widget.userId);
      _showPopup(title: 'Berhasil', message: 'Produk berhasil dihapus.');
    } catch (error) {
      _showPopup(
        title: 'Gagal',
        message: 'Gagal menghapus produk.\n$error',
        isError: true,
      );
    }
  }

  void _showQuickRestockDialog(Product product) {
    final provider = context.read<ProdukProvider>();
    final isDark = context.read<DashboardKantinProvider>().isDarkMode;
    final controller = TextEditingController(text: '10');
    int selectedAmount = 10;
    bool isSubmitting = false;

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setModalState) {
            void setQuickAmount(int val) {
              setModalState(() {
                selectedAmount = val;
                controller.text = val.toString();
              });
            }

            Future<void> submit() async {
              final val = int.tryParse(controller.text.trim()) ?? 0;
              if (val <= 0) return;
              setModalState(() => isSubmitting = true);
              try {
                await provider.quickRestock(product.id, val, widget.userId);
                if (!mounted) return;
                Navigator.pop(dialogCtx);
                _showPopup(
                  title: 'Berhasil Restock',
                  message: 'Stok "${product.name}" berhasil ditambah +$val porsi.',
                );
              } catch (e) {
                setModalState(() => isSubmitting = false);
                _showPopup(
                  title: 'Gagal',
                  message: 'Gagal menambah stok: $e',
                  isError: true,
                );
              }
            }

            return Dialog(
              backgroundColor: isDark ? const Color(0xFF1E1E22) : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 340),
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF005F5A).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.bolt_rounded, color: Color(0xFF005F5A), size: 22),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Restock Cepat',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              Text(
                                product.name,
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 12,
                                  color: isDark ? Colors.white70 : Colors.black54,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Stok Saat Ini: ${product.stock} porsi',
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white70 : Colors.black87,
                            ),
                          ),
                          Text(
                            'Batas Min: ${product.minStock} porsi',
                            style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE65100),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Pilih Jumlah Penambahan (+Stok):',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [5, 10, 20, 50, 100].map((numVal) {
                        final isSel = selectedAmount == numVal;
                        return InkWell(
                          onTap: () => setQuickAmount(numVal),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSel ? const Color(0xFF005F5A) : const Color(0xFF005F5A).withOpacity(0.08),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSel ? const Color(0xFF005F5A) : const Color(0xFF005F5A).withOpacity(0.2),
                              ),
                            ),
                            child: Text(
                              '+$numVal',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: isSel ? Colors.white : const Color(0xFF005F5A),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: controller,
                      keyboardType: TextInputType.number,
                      onChanged: (val) {
                        setModalState(() {
                          selectedAmount = int.tryParse(val) ?? 0;
                        });
                      },
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Atau Masukkan Jumlah Manual',
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          color: isDark ? Colors.white60 : Colors.black54,
                        ),
                        suffixText: 'porsi',
                        filled: true,
                        fillColor: const Color(0xFF005F5A).withOpacity(0.04),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(dialogCtx),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text('Batal'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: isSubmitting ? null : submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF005F5A),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: isSubmitting
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Text(
                                    'Simpan Stok',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<DashboardKantinProvider>();
    final isDark = themeProvider.isDarkMode;
    final vm = context.watch<ProdukProvider>();

    final bgColor = isDark ? const Color(0xFF0C0C0E) : const Color(0xFFF6F8FB);
    final cardColor = isDark ? const Color(0xFF141416) : Colors.white;
    final textPrimary = isDark ? Colors.white : const Color(0xFF1E293B);
    final textSecondary =
        isDark ? Colors.grey.shade400 : const Color(0xFF64748B);
    final textMuted = isDark ? Colors.grey.shade600 : const Color(0xFF94A3B8);
    final borderColor =
        isDark ? const Color(0xFF232326) : const Color(0xFFE2E8F0);
    final primaryFocus = const Color(0xFF005F5A);

    final filteredProducts = vm.products.where((p) {
      final query = _searchQuery.toLowerCase();
      final matchQuery = p.name.toLowerCase().contains(query);
      if (!matchQuery) return false;
      if (_stockFilter == 'warning') return p.isLowStock;
      if (_stockFilter == 'habis') return p.isOutOfStock;
      return true;
    }).toList();

    return Theme(
      data: isDark ? ThemeData.dark() : ThemeData.light(),
      child: Scaffold(
        backgroundColor: bgColor,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 650;
              int crossAxisCount = 1;
              if (constraints.maxWidth > 950) {
                crossAxisCount = 3;
              } else if (constraints.maxWidth > 650) {
                crossAxisCount = 2;
              }

              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeroHeader(
                          isDark,
                          textPrimary,
                          textSecondary,
                          primaryFocus,
                          cardColor,
                          borderColor,
                          isMobile,
                          vm,
                        ),
                        const SizedBox(height: 28),
                        _buildActionBar(
                          isDark,
                          textPrimary,
                          cardColor,
                          borderColor,
                          primaryFocus,
                          vm,
                          isMobile,
                        ),
                        const SizedBox(height: 18),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children: [
                              _buildStockFilterChip(
                                'all',
                                'Semua Menu (${vm.products.length})',
                                Icons.grid_view_rounded,
                                primaryFocus,
                                isDark,
                              ),
                              const SizedBox(width: 8),
                              _buildStockFilterChip(
                                'warning',
                                'Stok Menipis (${vm.lowStockProducts.length})',
                                Icons.warning_amber_rounded,
                                const Color(0xFFE65100),
                                isDark,
                              ),
                              const SizedBox(width: 8),
                              _buildStockFilterChip(
                                'habis',
                                'Habis (${vm.products.where((p) => p.isOutOfStock).length})',
                                Icons.cancel_outlined,
                                const Color(0xFFBA1A1A),
                                isDark,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (vm.loading)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 80),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: primaryFocus,
                              ),
                            ),
                          )
                        else if (vm.error != null)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Text(
                                vm.error!,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          )
                        else
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 20,
                              mainAxisSpacing: 20,
                              mainAxisExtent: crossAxisCount == 1 ? 160 : 440,
                            ),
                            itemCount: filteredProducts.length + 1,
                            itemBuilder: (context, index) {
                              if (index < filteredProducts.length) {
                                final product = filteredProducts[index];
                                return _buildProductCard(
                                  product: product,
                                  cardColor: cardColor,
                                  borderColor: borderColor,
                                  textPrimary: textPrimary,
                                  primaryFocus: primaryFocus,
                                  textSecondary: textSecondary,
                                  isVerticalLayout: crossAxisCount > 1,
                                  formatCurrency: vm.formatCurrency,
                                  isDark: isDark,
                                );
                              } else {
                                return _buildEmptyStateButton(
                                  borderColor: borderColor,
                                  primaryFocus: primaryFocus,
                                  textPrimary: textPrimary,
                                  textMuted: textMuted,
                                  isVerticalLayout: crossAxisCount > 1,
                                  isDark: isDark,
                                  cardColor: cardColor,
                                );
                              }
                            },
                          ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeroHeader(
    bool isDark,
    Color textPrimary,
    Color textSecondary,
    Color primaryFocus,
    Color cardColor,
    Color borderColor,
    bool isMobile,
    ProdukProvider vm,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF0B2522), const Color(0xFF003835)]
              : [const Color(0xFFE0F2F1), const Color(0xFFB2DFDB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? const Color(0xFF005F5A).withOpacity(0.3)
              : const Color(0xFF80CBC4).withOpacity(0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF005F5A).withOpacity(isDark ? 0.15 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Tombol Kembali Ke Dashboard (Sama seperti di Pesanan)
          IconButton(
            style: IconButton.styleFrom(
              backgroundColor: isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.white.withOpacity(0.6),
              padding: const EdgeInsets.all(12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isDark
                      ? Colors.white.withOpacity(0.1)
                      : const Color(0xFF80CBC4).withOpacity(0.3),
                ),
              ),
            ),
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: isDark ? Colors.white : const Color(0xFF005F5A),
              size: 18,
            ),
            tooltip: 'Kembali ke Beranda',
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: (isDark
                            ? const Color(0xFF7DD6CE)
                            : const Color(0xFF005F5A))
                        .withOpacity(0.12),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    'FOOD BYTE • CATALOG MANAGER',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? const Color(0xFF7DD6CE)
                          : const Color(0xFF005F5A),
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Kelola Produk',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: isMobile ? 26 : 34,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : const Color(0xFF0A2B27),
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tambah, edit, dan atur ketersediaan stok menu kantin Anda secara langsung.',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: isMobile ? 13 : 14.5,
                    color: isDark
                        ? Colors.white.withOpacity(0.7)
                        : const Color(0xFF2C5E5A),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (!isMobile) ...[
            const SizedBox(width: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(isDark ? 0.05 : 0.45),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              child: Icon(
                Icons.restaurant_menu_rounded,
                size: 46,
                color:
                    isDark ? const Color(0xFF7DD6CE) : const Color(0xFF005F5A),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionBar(
    bool isDark,
    Color textPrimary,
    Color cardColor,
    Color borderColor,
    Color primaryFocus,
    ProdukProvider vm,
    bool isMobile,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.01),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                  style: TextStyle(color: textPrimary, fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: 'Cari menu kantin...',
                    hintStyle: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      size: 18,
                      color: isDark ? Colors.grey : const Color(0xFF005F5A),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            _buildRefreshButton(primaryFocus, vm),
            if (!isMobile) ...[
              const SizedBox(width: 12),
              _buildAddButton(primaryFocus),
            ],
          ],
        ),
        if (isMobile) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: _buildAddButton(primaryFocus),
          ),
        ],
      ],
    );
  }

  Widget _buildRefreshButton(Color primaryColor, ProdukProvider vm) {
    return Container(
      decoration: BoxDecoration(
        color: primaryColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: IconButton(
        icon: Icon(Icons.refresh, color: primaryColor),
        onPressed: () => vm.loadProducts(widget.userId),
        tooltip: 'Segarkan Data',
      ),
    );
  }

  Widget _buildAddButton(Color primaryColor) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      onPressed: () => _showProductDialog(),
      icon: const Icon(Icons.add_rounded, size: 20),
      label: const Text(
        'Tambah Menu Baru',
        style: TextStyle(
            fontWeight: FontWeight.bold, fontFamily: 'PlusJakartaSans'),
      ),
    );
  }

  Widget _buildProductCard({
    required Product product,
    required Color cardColor,
    required Color borderColor,
    required Color textPrimary,
    required Color primaryFocus,
    required Color textSecondary,
    required bool isVerticalLayout,
    required String Function(int) formatCurrency,
    required bool isDark,
  }) {
    final imageWidget = Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: _productImage(imageUrl: product.imageUrl, isDark: isDark),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  color: isDark
                      ? Colors.black.withOpacity(0.3)
                      : Colors.white.withOpacity(0.5),
                  child: Row(
                    children: [
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _showProductDialog(product: product),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: primaryFocus,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _deleteProduct(product),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              size: 16,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final isOut = product.isOutOfStock;
    final isLowStock = product.isLowStock;
    final Color statusColor = isOut
        ? const Color(0xFFBA1A1A)
        : (isLowStock ? const Color(0xFFE65100) : const Color(0xFF005F5A));
    final String statusText = isOut
        ? 'Stok Habis (0)'
        : (isLowStock
            ? 'Menipis: ${product.stock} (Min: ${product.minStock})'
            : 'Stok: ${product.stock}');

    final detailsWidget = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                product.name,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (product.category != null && product.category!.isNotEmpty) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: primaryFocus.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  product.category!,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: primaryFocus,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Text(
          formatCurrency(product.price),
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 16.0,
            fontWeight: FontWeight.w800,
            color: primaryFocus,
          ),
        ),
        if (product.description != null && product.description!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            product.description!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 11.5,
              color: textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.08),
                border: Border.all(
                  color: statusColor.withOpacity(0.25),
                ),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: isOut
                          ? const Color(0xFFBA1A1A)
                          : (isLowStock ? const Color(0xFFE65100) : const Color(0xFF10B981)),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (isOut
                                  ? const Color(0xFFBA1A1A)
                                  : (isLowStock
                                      ? const Color(0xFFE65100)
                                      : const Color(0xFF10B981)))
                              .withOpacity(0.4),
                          blurRadius: 4,
                          spreadRadius: 1.5,
                        )
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    statusText,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 11,
                      color: statusColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: () => _showQuickRestockDialog(product),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                decoration: BoxDecoration(
                  color: (isOut || isLowStock ? const Color(0xFFE65100) : primaryFocus)
                      .withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bolt_rounded,
                      size: 13,
                      color: isOut || isLowStock ? const Color(0xFFE65100) : primaryFocus,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Restock',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isOut || isLowStock ? const Color(0xFFE65100) : primaryFocus,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );

    return HoverableContainer(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.015),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: isVerticalLayout
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: imageWidget),
                  const SizedBox(height: 18),
                  detailsWidget,
                ],
              )
            : Row(
                children: [
                  SizedBox(width: 110, height: 110, child: imageWidget),
                  const SizedBox(width: 18),
                  Expanded(child: detailsWidget),
                ],
              ),
      ),
    );
  }

  Widget _buildEmptyStateButton({
    required Color borderColor,
    required Color primaryFocus,
    required Color textPrimary,
    required Color textMuted,
    required bool isVerticalLayout,
    required bool isDark,
    required Color cardColor,
  }) {
    return HoverableContainer(
      child: CustomPaint(
        painter: DashedBorderPainter(
          color:
              isDark ? const Color(0xFF3F4948) : primaryFocus.withOpacity(0.4),
          borderRadius: 24.0,
        ),
        child: InkWell(
          onTap: () => _showProductDialog(),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
            ),
            child: Flex(
              direction: isVerticalLayout ? Axis.vertical : Axis.horizontal,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  backgroundColor: isDark
                      ? const Color(0xFF1C1C1E)
                      : primaryFocus.withOpacity(0.06),
                  radius: 26,
                  child: Icon(Icons.add_rounded, size: 28, color: primaryFocus),
                ),
                const SizedBox(height: 16, width: 16),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: isVerticalLayout
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tambah Menu',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Klik untuk menambah item',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 12.5,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Painter kustom untuk menggambar Dashed Border bulat premium
class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashGap;
  final double borderRadius;

  DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.5,
    this.dashWidth = 6.0,
    this.dashGap = 4.0,
    this.borderRadius = 24.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(borderRadius),
    );

    final Path path = Path()..addRRect(rrect);
    final Path dashedPath = Path();

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        dashedPath.addPath(
          metric.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += dashWidth + dashGap;
      }
    }
    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(covariant DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashWidth != dashWidth ||
        oldDelegate.dashGap != dashGap ||
        oldDelegate.borderRadius != borderRadius;
  }
}

/// Widget Kustom Efek Hover Mikro
class HoverableContainer extends StatefulWidget {
  final Widget child;
  const HoverableContainer({super.key, required this.child});
  @override
  State<HoverableContainer> createState() => _HoverableContainerState();
}

class _HoverableContainerState extends State<HoverableContainer> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        transform: _isHovered
            ? (Matrix4.identity()..translate(0, -4, 0))
            : Matrix4.identity(),
        child: widget.child,
      ),
    );
  }
}
