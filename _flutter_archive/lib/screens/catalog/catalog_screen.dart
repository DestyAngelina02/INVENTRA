import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/inventory_item.dart';
import '../../models/department_model.dart';
import '../../services/app_state_provider.dart';
import '../../widgets/inventory_card.dart';
import '../../widgets/empty_state.dart';
import 'item_detail_screen.dart';
import '../inventory/add_edit_item_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'Semua Kategori';
  String _selectedDepartment = 'Semua Jurusan / UKM';
  String _selectedStatus = 'Semua Status';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final allDeptOptions = [
              'Semua Jurusan / UKM',
              ...PolinelaUnitData.allJurusan,
              'Unit Kegiatan Mahasiswa',
            ];

            final allStatusOptions = [
              'Semua Status',
              'Tersedia',
              'Stok Terbatas',
              'Habis Dipinjam',
            ];

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter Inventaris',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              _selectedCategory = 'Semua Kategori';
                              _selectedDepartment = 'Semua Jurusan / UKM';
                              _selectedStatus = 'Semua Status';
                            });
                            setState(() {});
                          },
                          child: const Text('Reset', style: TextStyle(color: AppColors.danger)),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 12),

                    // Kategori
                    const Text(
                      'Kategori Inventaris',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: PolinelaUnitData.inventoryCategories.map((cat) {
                        final isSel = _selectedCategory == cat;
                        return ChoiceChip(
                          label: Text(cat),
                          selected: isSel,
                          selectedColor: AppColors.primaryNavy,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            color: isSel ? Colors.white : AppColors.textPrimary,
                            fontWeight: isSel ? FontWeight.w600 : FontWeight.normal,
                          ),
                          onSelected: (selected) {
                            setModalState(() => _selectedCategory = cat);
                            setState(() {});
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),

                    // Jurusan / UKM
                    const Text(
                      'Jurusan atau UKM Pemilik',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedDepartment,
                          isExpanded: true,
                          items: allDeptOptions.map((dept) {
                            return DropdownMenuItem(
                              value: dept,
                              child: Text(dept, style: const TextStyle(fontSize: 13)),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setModalState(() => _selectedDepartment = val);
                              setState(() {});
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Status
                    const Text(
                      'Status Ketersediaan',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: allStatusOptions.map((st) {
                        final isSel = _selectedStatus == st;
                        return ChoiceChip(
                          label: Text(st),
                          selected: isSel,
                          selectedColor: AppColors.primaryNavy,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            color: isSel ? Colors.white : AppColors.textPrimary,
                            fontWeight: isSel ? FontWeight.w600 : FontWeight.normal,
                          ),
                          onSelected: (selected) {
                            setModalState(() => _selectedStatus = st);
                            setState(() {});
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // Apply Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryNavy,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('Terapkan Filter', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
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
    final appState = Provider.of<AppStateProvider>(context);
    final allItems = appState.items;
    final searchQuery = _searchController.text.trim().toLowerCase();

    // Filter Items
    final filteredItems = allItems.where((item) {
      // Search matching
      final matchesSearch = searchQuery.isEmpty ||
          item.name.toLowerCase().contains(searchQuery) ||
          item.description.toLowerCase().contains(searchQuery) ||
          item.ownerName.toLowerCase().contains(searchQuery);

      // Category matching
      final matchesCat = _selectedCategory == 'Semua Kategori' ||
          item.category == _selectedCategory;

      // Department matching
      final matchesDept = _selectedDepartment == 'Semua Jurusan / UKM' ||
          item.ownerDepartment == _selectedDepartment;

      // Status matching
      bool matchesStatus = true;
      if (_selectedStatus == 'Tersedia') {
        matchesStatus = item.status == ItemStatus.tersedia;
      } else if (_selectedStatus == 'Stok Terbatas') {
        matchesStatus = item.status == ItemStatus.terbatas;
      } else if (_selectedStatus == 'Habis Dipinjam') {
        matchesStatus = item.status == ItemStatus.habisDipinjam;
      }

      return matchesSearch && matchesCat && matchesDept && matchesStatus;
    }).toList();

    final isAnyFilterActive = _selectedCategory != 'Semua Kategori' ||
        _selectedDepartment != 'Semua Jurusan / UKM' ||
        _selectedStatus != 'Semua Status';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Katalog Inventaris'),
        actions: [
          IconButton(
            tooltip: 'Tambah Barang Baru',
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AddEditItemScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Filter Inventaris',
            icon: Stack(
              children: [
                const Icon(Icons.tune_rounded),
                if (isAnyFilterActive)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.accentGold,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: _showFilterModal,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            color: AppColors.surface,
            child: Column(
              children: [
                // Search Input Field
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() {}),
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Cari proyektor, switch, tenda, kamera...',
                      hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                      prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textMuted),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Quick horizontal Category Chips
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: PolinelaUnitData.inventoryCategories.length,
                    separatorBuilder: (context, i) => const SizedBox(width: 6),
                    itemBuilder: (context, index) {
                      final cat = PolinelaUnitData.inventoryCategories[index];
                      final isSelected = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategory = cat;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primaryNavy : AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? AppColors.primaryNavy : AppColors.borderLight,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              cat,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Total items indicator & active filter tags
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ditemukan ${filteredItems.length} barang',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (isAnyFilterActive)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = 'Semua Kategori';
                        _selectedDepartment = 'Semua Jurusan / UKM';
                        _selectedStatus = 'Semua Status';
                      });
                    },
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Hapus Filter',
                          style: TextStyle(fontSize: 12, color: AppColors.danger, fontWeight: FontWeight.w600),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.close, size: 14, color: AppColors.danger),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Inventory List
          Expanded(
            child: filteredItems.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Barang Tidak Ditemukan',
                    message: 'Tidak ada inventaris yang cocok dengan kriteria pencarian Anda. Coba ubah kata kunci atau reset filter.',
                    buttonText: 'Reset Filter',
                    onButtonPressed: () {
                      setState(() {
                        _searchController.clear();
                        _selectedCategory = 'Semua Kategori';
                        _selectedDepartment = 'Semua Jurusan / UKM';
                        _selectedStatus = 'Semua Status';
                      });
                    },
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];
                      return InventoryCard(
                        item: item,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => ItemDetailScreen(item: item),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

