import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../models/department_model.dart';
import '../../services/app_state_provider.dart';
import '../../widgets/custom_text_field.dart';

class AdminAddEditUserScreen extends StatefulWidget {
  final UserModel? userToEdit;
  const AdminAddEditUserScreen({super.key, this.userToEdit});

  @override
  State<AdminAddEditUserScreen> createState() => _AdminAddEditUserScreenState();
}

class _AdminAddEditUserScreenState extends State<AdminAddEditUserScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _identifierCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;

  UserRole _selectedRole = UserRole.mahasiswa;
  String _selectedJurusan = '';
  String _selectedUnit = '';
  bool _isActive = true;
  bool _isLoading = false;

  bool get isEditMode => widget.userToEdit != null;

  @override
  void initState() {
    super.initState();
    final u = widget.userToEdit;
    _nameCtrl = TextEditingController(text: u?.name ?? '');
    _identifierCtrl = TextEditingController(text: u?.identifier ?? '');
    _emailCtrl = TextEditingController(text: u?.email ?? '');
    _phoneCtrl = TextEditingController(text: u?.phone ?? '');
    _selectedRole = u?.role ?? UserRole.mahasiswa;
    _selectedJurusan = u?.department ?? PolinelaUnitData.allJurusan.first;
    _isActive = u?.isActive ?? true;

    // Determine selected unit
    if (u != null) {
      _selectedUnit = u.unitName;
    } else {
      final units = _availableUnits;
      _selectedUnit = units.isNotEmpty ? units.first : '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _identifierCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  List<String> get _availableUnits {
    if (_selectedRole == UserRole.ukm) {
      return PolinelaUnitData.allUKM;
    }
    return PolinelaUnitData.prodiByJurusan[_selectedJurusan] ?? [];
  }

  void _onRoleChanged(UserRole? role) {
    if (role == null) return;
    setState(() {
      _selectedRole = role;
      if (role == UserRole.ukm) {
        _selectedJurusan = 'UKM';
        final ukms = PolinelaUnitData.allUKM;
        _selectedUnit = ukms.isNotEmpty ? ukms.first : '';
      } else {
        _selectedJurusan = PolinelaUnitData.allJurusan.first;
        final units = PolinelaUnitData.prodiByJurusan[_selectedJurusan] ?? [];
        _selectedUnit = units.isNotEmpty ? units.first : '';
      }
    });
  }

  void _onJurusanChanged(String? jurusan) {
    if (jurusan == null) return;
    setState(() {
      _selectedJurusan = jurusan;
      final units = PolinelaUnitData.prodiByJurusan[jurusan] ?? [];
      _selectedUnit = units.isNotEmpty ? units.first : '';
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedUnit.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih Program Studi atau UKM terlebih dahulu.')),
      );
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    final appState = Provider.of<AppStateProvider>(context, listen: false);

    if (isEditMode) {
      final updated = widget.userToEdit!.copyWith(
        name: _nameCtrl.text.trim(),
        identifier: _identifierCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        role: _selectedRole,
        department: _selectedJurusan,
        unitName: _selectedUnit,
        isActive: _isActive,
      );
      appState.updateUser(updated);
    } else {
      appState.registerUser(
        name: _nameCtrl.text.trim(),
        identifier: _identifierCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        role: _selectedRole,
        department: _selectedJurusan,
        unitName: _selectedUnit,
        phone: _phoneCtrl.text.trim(),
      );
    }

    setState(() => _isLoading = false);
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditMode ? 'Data pengguna berhasil diperbarui.' : 'Pengguna baru berhasil ditambahkan.'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final units = _availableUnits;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Data Pengguna' : 'Tambah Pengguna Baru'),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Role Selector
              _sectionTitle('Role Pengguna'),
              const SizedBox(height: 10),
              Row(
                children: UserRole.values.map((role) {
                  final isSel = _selectedRole == role;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => _onRoleChanged(role),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isSel ? AppColors.primaryNavy : AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSel ? AppColors.primaryNavy : AppColors.borderLight,
                          ),

                          
                        ),
                        child: Column(
                          children: [
                            Icon(
                              role == UserRole.admin
                                  ? Icons.admin_panel_settings
                                  : role == UserRole.ukm
                                      ? Icons.groups_outlined
                                      : Icons.person_outline,
                              size: 20,
                              color: isSel ? Colors.white : AppColors.textSecondary,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              role.shortBadge,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isSel ? Colors.white : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Informasi Dasar
              _sectionTitle('Informasi Dasar'),
              const SizedBox(height: 10),
              CustomTextField(
                controller: _nameCtrl,
                label: 'Nama Lengkap',
                hint: 'Masukkan nama lengkap',
                prefixIcon: Icons.person_outline,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Nama tidak boleh kosong';
                  if (v.trim().length < 3) return 'Nama minimal 3 karakter';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _identifierCtrl,
                label: 'NIM / NIP / ID Organisasi',
                hint: 'Contoh: 2301020001',
                prefixIcon: Icons.badge_outlined,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'ID identitas tidak boleh kosong';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _emailCtrl,
                label: 'Email',
                hint: 'nama@polinela.ac.id',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Email tidak boleh kosong';
                  if (!v.contains('@')) return 'Format email tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _phoneCtrl,
                label: 'Nomor HP (Opsional)',
                hint: '08xxxxxxxxxx',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 20),

              // Unit / Prodi
              _sectionTitle('Jurusan & Unit'),
              const SizedBox(height: 10),

              if (_selectedRole != UserRole.ukm) ...[
                _buildDropdownField(
                  label: 'Jurusan',
                  value: _selectedJurusan.isNotEmpty ? _selectedJurusan : null,
                  items: PolinelaUnitData.allJurusan,
                  onChanged: _onJurusanChanged,
                  hint: 'Pilih Jurusan',
                ),
                const SizedBox(height: 14),
              ],

              _buildDropdownField(
                label: _selectedRole == UserRole.ukm ? 'Nama UKM' : 'Program Studi',
                value: _selectedUnit.isNotEmpty && units.contains(_selectedUnit) ? _selectedUnit : null,
                items: units,
                onChanged: (val) => setState(() => _selectedUnit = val ?? ''),
                hint: _selectedRole == UserRole.ukm ? 'Pilih UKM' : 'Pilih Program Studi',
              ),
              const SizedBox(height: 20),

              // Status
              if (isEditMode) ...[
                _sectionTitle('Status Akun'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _isActive,
                    onChanged: (val) => setState(() => _isActive = val),
                    title: Text(
                      _isActive ? 'Akun Aktif' : 'Akun Nonaktif',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _isActive ? AppColors.success : AppColors.textMuted,
                      ),
                    ),
                    subtitle: Text(
                      _isActive
                          ? 'Pengguna dapat mengakses sistem INVENTRA'
                          : 'Pengguna tidak dapat masuk ke sistem',
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                    ),
                    activeThumbColor: AppColors.success,
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _save,
                  icon: Icon(isEditMode ? Icons.save_outlined : Icons.person_add_outlined, size: 18),
                  label: Text(
                    isEditMode ? 'Simpan Perubahan' : 'Tambah Pengguna',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryNavy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryNavy,
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(
            hintText: hint,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.borderLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.borderLight),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primaryNavy, width: 1.5),
            ),
            filled: true,
            fillColor: AppColors.surface,
          ),
          items: items.map((item) => DropdownMenuItem(value: item, child: Text(item, style: const TextStyle(fontSize: 13)))).toList(),
          onChanged: onChanged,
          validator: (v) => v == null || v.isEmpty ? '$label wajib dipilih' : null,
        ),
      ],
    );
  }
}

