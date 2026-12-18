import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../models/inventory_item.dart';
import '../../models/department_model.dart';
import '../../services/app_state_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/item_image_widget.dart';

class AddEditItemScreen extends StatefulWidget {
  final InventoryItem? itemToEdit;

  const AddEditItemScreen({super.key, this.itemToEdit});

  @override
  State<AddEditItemScreen> createState() => _AddEditItemScreenState();
}

class _AddEditItemScreenState extends State<AddEditItemScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _stockController;
  late TextEditingController _locationController;
  late TextEditingController _rulesController;
  late TextEditingController _imageUrlController;
  late TextEditingController _priceController;

  late String _category;
  late String _condition;
  bool _isLoading = false;

  final List<String> _conditions = ['Sangat Baik', 'Baik', 'Cukup Baik', 'Perlu Pemeliharaan'];

  // Sample Unsplash image presets by category
  static const Map<String, String> _imageSuggestions = {
    'Elektronik & IT': 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=800&q=80',
    'Alat Presentasi': 'https://images.unsplash.com/photo-1517245386807-bb43f82c33c4?w=800&q=80',
    'Audio Visual': 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800&q=80',
    'Alat Laboratorium': 'https://images.unsplash.com/photo-1532094349884-543bc11b234d?w=800&q=80',
    'Perlengkapan Kegiatan': 'https://images.unsplash.com/photo-1504704911898-68304a7d2807?w=800&q=80',
    'Alat Olahraga': 'https://images.unsplash.com/photo-1517649763962-0c623066013b?w=800&q=80',
    'Perlengkapan Outdoor': 'https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800&q=80',
    'Kamera & Fotografi': 'https://images.unsplash.com/photo-1502920917128-1aa500764cbd?w=800&q=80',
    'Alat Musik': 'https://images.unsplash.com/photo-1511379938547-c1f69419868d?w=800&q=80',
    'Meubelair': 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=800&q=80',
    'Lainnya': 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800&q=80',
  };

  @override
  void initState() {
    super.initState();
    final item = widget.itemToEdit;
    _nameController = TextEditingController(text: item?.name ?? '');
    _descController = TextEditingController(text: item?.description ?? '');
    _stockController = TextEditingController(text: item != null ? '${item.totalStock}' : '1');
    _locationController = TextEditingController(text: item?.location ?? '');
    _rulesController = TextEditingController(
      text: item?.borrowRules ??
          '1. Maksimal peminjaman 3 hari kerja.\n2. Wajib membawa KTM asli saat serah terima.\n3. Mengembalikan barang tepat waktu & dalam keadaan bersih.',
    );
    _imageUrlController = TextEditingController(text: item?.imageUrl ?? '');
    _priceController = TextEditingController(
      text: item != null && item.rentalPricePerDay > 0
          ? item.rentalPricePerDay.toStringAsFixed(0)
          : '',
    );

    _category = item?.category ?? 'Elektronik & IT';
    _condition = item?.condition ?? 'Sangat Baik';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _stockController.dispose();
    _locationController.dispose();
    _rulesController.dispose();
    _imageUrlController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _applyCategoryImage() {
    final suggestion = _imageSuggestions[_category] ??
        'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800&q=80';
    setState(() {
      _imageUrlController.text = suggestion;
    });
  }

  void _saveItem() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    final appState = Provider.of<AppStateProvider>(context, listen: false);
    final user = appState.currentUser;
    final totalStock = int.tryParse(_stockController.text.trim()) ?? 1;
    final rentalPrice = double.tryParse(_priceController.text.trim()) ?? 0;
    final imageUrl = _imageUrlController.text.trim().isNotEmpty
        ? _imageUrlController.text.trim()
        : (_imageSuggestions[_category] ?? '');

    final ownerName = user?.unitName ?? 'Teknologi Rekayasa Internet';
    final ownerDepartment = user?.department ?? 'Teknologi Informasi';
    final ownerType = user?.role == UserRole.ukm ? 'ukm' : 'prodi';

    if (widget.itemToEdit != null) {
      final existing = widget.itemToEdit!;
      final diff = totalStock - existing.totalStock;
      final newAvailable = (existing.availableStock + diff).clamp(0, totalStock);

      final updated = existing.copyWith(
        name: _nameController.text.trim(),
        category: _category,
        description: _descController.text.trim(),
        totalStock: totalStock,
        availableStock: newAvailable,
        condition: _condition,
        location: _locationController.text.trim(),
        borrowRules: _rulesController.text.trim(),
        imageUrl: imageUrl,
        rentalPricePerDay: rentalPrice,
      );

      appState.updateInventoryItem(updated);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Inventaris berhasil diperbarui!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } else {
      final newItem = InventoryItem(
        id: 'item_${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text.trim(),
        category: _category,
        description: _descController.text.trim(),
        ownerName: ownerName,
        ownerDepartment: ownerDepartment,
        ownerType: ownerType,
        totalStock: totalStock,
        availableStock: totalStock,
        condition: _condition,
        location: _locationController.text.trim(),
        borrowRules: _rulesController.text.trim(),
        imageUrl: imageUrl,
        rentalPricePerDay: rentalPrice,
        isVerified: false,
        createdAt: DateTime.now(),
      );

      appState.addInventoryItem(newItem);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Inventaris baru berhasil ditambahkan ke katalog!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }

    setState(() => _isLoading = false);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.itemToEdit != null;
    final catOptions = PolinelaUnitData.inventoryCategories
        .where((c) => c != 'Semua Kategori')
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Ubah Inventaris' : 'Tambah Inventaris Baru'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── PREVIEW GAMBAR ──────────────────────────────────────
                _sectionLabel('Foto Barang'),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  height: 180,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderLight),
                    color: AppColors.surface,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _imageUrlController.text.isNotEmpty
                      ? ItemImageWidget(
                          imageUrl: _imageUrlController.text.trim(),
                          category: _category,
                          itemName: _nameController.text,
                          borderRadius: 14,
                          fit: BoxFit.cover,
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.add_photo_alternate_outlined, size: 44, color: AppColors.textMuted),
                            SizedBox(height: 8),
                            Text('Masukkan URL gambar di bawah', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                          ],
                        ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _imageUrlController,
                        label: 'URL Gambar Barang',
                        hint: 'https://images.unsplash.com/...',
                        prefixIcon: Icons.link,
                        keyboardType: TextInputType.url,
                        onChanged: (v) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Tooltip(
                      message: 'Gunakan foto sesuai kategori',
                      child: ElevatedButton(
                        onPressed: _applyCategoryImage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlueLight,
                          foregroundColor: AppColors.primaryNavy,
                          padding: const EdgeInsets.all(12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Icon(Icons.auto_awesome, size: 20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Ketuk ✨ untuk auto-isi foto sesuai kategori pilihan',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted.withValues(alpha: 0.8)),
                ),
                const SizedBox(height: 20),

                // ── INFORMASI DASAR ─────────────────────────────────────
                _sectionLabel('Informasi Barang'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomTextField(
                        controller: _nameController,
                        label: 'Nama Inventaris / Barang',
                        hint: 'misal: Proyektor Epson EB-X500 3600 Lumens',
                        prefixIcon: Icons.devices,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Nama barang wajib diisi' : null,
                      ),
                      const SizedBox(height: 14),

                      // Kategori
                      const Text('Kategori Inventaris', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _category,
                            isExpanded: true,
                            items: catOptions.map((c) {
                              return DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13.5)));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _category = val);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Stok & Kondisi
                      Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: CustomTextField(
                              controller: _stockController,
                              label: 'Total Stok',
                              hint: '1',
                              prefixIcon: Icons.format_list_numbered,
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if (v == null || int.tryParse(v) == null || int.parse(v) <= 0) {
                                  return 'Min. 1';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Kondisi Barang', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: AppColors.borderLight),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _condition,
                                      isExpanded: true,
                                      items: _conditions.map((cond) {
                                        return DropdownMenuItem(value: cond, child: Text(cond, style: const TextStyle(fontSize: 13)));
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) setState(() => _condition = val);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      CustomTextField(
                        controller: _locationController,
                        label: 'Lokasi Penyimpanan / Pengambilan',
                        hint: 'misal: Gedung TI Lt. 2 - Lab Jaringan',
                        prefixIcon: Icons.location_on_outlined,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Lokasi wajib diisi' : null,
                      ),
                      const SizedBox(height: 14),

                      CustomTextField(
                        controller: _descController,
                        label: 'Deskripsi & Spesifikasi',
                        hint: 'Tuliskan deskripsi rinci, fungsi, spesifikasi teknis barang...',
                        prefixIcon: Icons.description_outlined,
                        maxLines: 3,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Deskripsi wajib diisi' : null,
                      ),
                      const SizedBox(height: 14),

                      CustomTextField(
                        controller: _rulesController,
                        label: 'Ketentuan & Syarat Peminjaman',
                        hint: 'misal: Jaminan KTM, maksimal 3 hari kerja...',
                        prefixIcon: Icons.rule,
                        maxLines: 3,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Ketentuan wajib diisi' : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── HARGA SEWA ──────────────────────────────────────────
                _sectionLabel('Harga Peminjaman'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: _priceController,
                              label: 'Harga Sewa per Hari (Rp)',
                              hint: '0 = Gratis',
                              prefixIcon: Icons.payments_outlined,
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if (v != null && v.trim().isNotEmpty) {
                                  if (double.tryParse(v.trim()) == null) return 'Masukkan angka yang valid';
                                  if (double.parse(v.trim()) < 0) return 'Harga tidak boleh negatif';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlueLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, size: 16, color: AppColors.primaryNavy),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Isi 0 atau kosongkan jika peminjaman gratis. '
                                'Total biaya dihitung otomatis: Harga × Jumlah Unit × Lama Pinjam.',
                                style: const TextStyle(fontSize: 11.5, color: AppColors.primaryNavy),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // ── SAVE BUTTON ─────────────────────────────────────────
                CustomButton(
                  text: isEditing ? 'Simpan Perubahan' : 'Tambahkan ke Inventaris',
                  onPressed: _saveItem,
                  isLoading: _isLoading,
                  icon: Icons.save_rounded,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryNavy,
        letterSpacing: 0.1,
      ),
    );
  }
}
