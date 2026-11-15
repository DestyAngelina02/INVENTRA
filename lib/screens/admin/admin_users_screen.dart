import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../services/app_state_provider.dart';
import 'admin_add_edit_user_screen.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _searchController = TextEditingController();
  String _selectedRole = 'Semua';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _confirmDeleteUser(BuildContext context, AppStateProvider appState, UserModel user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Pengguna?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: Text(
          'Apakah Anda yakin ingin menghapus akun "${user.name}" (${user.identifier}) dari sistem?',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              appState.deleteUser(user.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pengguna berhasil dihapus.'),
                  backgroundColor: AppColors.danger,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);
    final users = appState.users;
    final query = _searchController.text.trim().toLowerCase();

    final filteredUsers = users.where((u) {
      final matchesSearch = query.isEmpty ||
          u.name.toLowerCase().contains(query) ||
          u.identifier.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query) ||
          u.unitName.toLowerCase().contains(query);

      bool matchesRole = true;
      if (_selectedRole == 'Mahasiswa') matchesRole = u.role == UserRole.mahasiswa;
      if (_selectedRole == 'UKM') matchesRole = u.role == UserRole.ukm;
      if (_selectedRole == 'Admin') matchesRole = u.role == UserRole.admin;

      return matchesSearch && matchesRole;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Data Pengguna Polinela'),
        actions: [
          IconButton(
            tooltip: 'Tambah Pengguna Baru',
            icon: const Icon(Icons.person_add_alt_1_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AdminAddEditUserScreen()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AdminAddEditUserScreen()),
          );
        },
        backgroundColor: AppColors.primaryNavy,
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text('Tambah Pengguna', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          // Search & Filter Box
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.surface,
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Cari nama, NIM, unit, email...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: ['Semua', 'Mahasiswa', 'UKM', 'Admin'].map((role) {
                    final isSel = _selectedRole == role;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(role),
                        selected: isSel,
                        selectedColor: AppColors.primaryNavy,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          color: isSel ? Colors.white : AppColors.textPrimary,
                          fontWeight: isSel ? FontWeight.w600 : FontWeight.normal,
                        ),
                        onSelected: (val) {
                          setState(() => _selectedRole = role);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // User count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Menampilkan ${filteredUsers.length} pengguna',
                  style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),

          // User list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filteredUsers.length,
              itemBuilder: (context, index) {
                final user = filteredUsers[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.primaryBlueLight,
                        child: Text(
                          user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    user.name,
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: user.isActive ? AppColors.successBg : AppColors.dangerBg,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: user.isActive ? AppColors.successBorder : AppColors.dangerBorder,
                                    ),
                                  ),
                                  child: Text(
                                    user.isActive ? 'Aktif' : 'Nonaktif',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: user.isActive ? AppColors.success : AppColors.danger,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'ID: ${user.identifier} • ${user.email}',
                              style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                            ),
                            Text(
                              '${user.unitName} (${user.department})',
                              style: const TextStyle(fontSize: 11.5, color: AppColors.primaryNavyLight, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primaryNavy),
                            tooltip: 'Ubah Data Pengguna',
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AdminAddEditUserScreen(userToEdit: user),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.danger),
                            tooltip: 'Hapus Pengguna',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _confirmDeleteUser(context, appState, user),
                          ),
                          IconButton(
                            icon: Icon(
                              user.isActive ? Icons.toggle_on : Icons.toggle_off,
                              size: 28,
                              color: user.isActive ? AppColors.success : AppColors.textMuted,
                            ),
                            tooltip: user.isActive ? 'Nonaktifkan Akun' : 'Aktifkan Akun',
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              appState.toggleUserStatus(user.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Status akun ${user.name} berhasil diubah ke ${!user.isActive ? "Aktif" : "Nonaktif"}',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

