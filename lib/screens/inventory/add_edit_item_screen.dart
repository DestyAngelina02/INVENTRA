import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../models/inventory_item.dart';
import '../../models/department_model.dart';
import '../../services/app_state_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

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

  late String _category;
  late String _condition;
  bool _isLoading = false;

  final List<String> _conditions = ['Sangat Baik', 'Baik', 'Cukup Baik', 'Perlu Pemeliharaan'];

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
    super.dispose();
  }

  void _saveItem() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    final appState = Provider.of<AppStateProvider>(context, listen: false);
    final user = appState.currentUser;
    final totalStock = int.tryParse(_stockController.text.trim()) ?? 1;

    final ownerName = user?.unitName ?? 'Teknologi Rekayasa Internet';
    final ownerDepartment = user?.department ?? 'Teknologi Informasi';
    final ownerType = user?.role == UserRole.ukm ? 'ukm' : 'prodi';

    if (widget.itemToEdit != null) {
      // Edit existing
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
      );

      appState.updateInventoryItem(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inventaris berhasil diperbarui!')),
      );
    } else {
      // Create new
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
        imageUrl: 'assets/device.png',
        isVerified: true,
        createdAt: DateTime.now(),
      );

      appState.addInventoryItem(newItem);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Inventaris baru berhasil ditambahkan ke katalog!'),
          backgroundColor: AppColors.success,
        ),
      );
    }

    setState(() {
      _isLoading = false;
    });

    Navigator.of(context).pop();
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
          padding: const EdgeInsets.all(18),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Box
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlueLight.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFD4E3FA)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, size: 20, color: AppColors.primaryNavy),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Pastikan data spesifikasi, lokasi pengambilan, dan jumlah unit inventaris diisi secara akurat.',
                          style: TextStyle(fontSize: 12.5, color: AppColors.primaryNavy),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Form Container
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nama Barang
                      CustomTextField(
                        controller: _nameController,
                        label: 'Nama Inventaris / Barang',
                        hint: 'misal: Proyektor Epson EB-X500 3600 Lumens',
                        prefixIcon: Icons.devices,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Nama barang wajib diisi' : null,
                      ),
                      const SizedBox(height: 14),

                      // Kategori Dropdown
                      const Text(
                        'Kategori Inventaris',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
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

                      // Jumlah Stok & Kondisi Row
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
                                  return 'Stok minimal 1';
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
                                const Text(
                                  'Kondisi Barang',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                ),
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

                      // Lokasi Penyimpanan
                      CustomTextField(
                        controller: _locationController,
                        label: 'Lokasi Penyimpanan / Pengambilan',
                        hint: 'misal: Gedung TI Lt. 2 - Ruang Lab Multimedia MI',
                        prefixIcon: Icons.location_on_outlined,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Lokasi penyimpanan wajib diisi' : null,
                      ),
                      const SizedBox(height: 14),

                      // Deskripsi
                      CustomTextField(
                        controller: _descController,
                        label: 'Deskripsi Lengkap & Spesifikasi',
                        hint: 'Tuliskan deskripsi rinci, fungsi, spesifikasi teknis barang...',
                        prefixIcon: Icons.description_outlined,
                        maxLines: 3,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Deskripsi wajib diisi' : null,
                      ),
                      const SizedBox(height: 14),

                      // Ketentuan Peminjaman
                      CustomTextField(
                        controller: _rulesController,
                        label: 'Ketentuan & Syarat Peminjaman',
                        hint: 'misal: Jaminan KTM, maksimal 3 hari kerja, pengembalian tepat waktu',
                        prefixIcon: Icons.rule,
                        maxLines: 3,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Ketentuan wajib diisi' : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Save Button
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
}
