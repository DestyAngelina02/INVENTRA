import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../models/department_model.dart';
import '../../services/app_state_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _identifierController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  UserRole _selectedRole = UserRole.mahasiswa;
  String _selectedJurusan = PolinelaUnitData.jurusanTI;
  String _selectedProdi = PolinelaUnitData.prodiTI.first;
  String _selectedUKM = PolinelaUnitData.allUKM.first;

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _identifierController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;

    final appState = Provider.of<AppStateProvider>(context, listen: false);

    final department = _selectedRole == UserRole.ukm
        ? 'Unit Kegiatan Mahasiswa'
        : _selectedJurusan;

    final unitName = _selectedRole == UserRole.ukm
        ? _selectedUKM
        : (_selectedRole == UserRole.admin ? 'Administrator Kampus' : _selectedProdi);

    final success = appState.registerUser(
      name: _nameController.text.trim(),
      identifier: _identifierController.text.trim(),
      email: _emailController.text.trim(),
      role: _selectedRole,
      department: department,
      unitName: unitName,
      phone: _phoneController.text.trim().isEmpty ? '081234567890' : _phoneController.text.trim(),
    );

    setState(() {
      _isLoading = false;
    });

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pendaftaran berhasil! Selamat datang di INVENTRA Polinela.'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop(); // Go back to login or home
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Registrasi Akun Baru'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Intro
                const Text(
                  'Buat Akun INVENTRA',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryNavy,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Bergabunglah dalam ekosistem berbagi inventaris Politeknik Negeri Lampung',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),

                // Kategori Pengguna Selection
                const Text(
                  'Kategori Pengguna',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildRoleOption(UserRole.mahasiswa, 'Mahasiswa', Icons.school_outlined),
                    const SizedBox(width: 8),
                    _buildRoleOption(UserRole.ukm, 'UKM', Icons.groups_outlined),
                    const SizedBox(width: 8),
                    _buildRoleOption(UserRole.admin, 'Admin', Icons.admin_panel_settings_outlined),
                  ],
                ),
                const SizedBox(height: 18),

                // Form Fields Container
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    children: [
                      // Nama Lengkap
                      CustomTextField(
                        controller: _nameController,
                        label: 'Nama Lengkap',
                        hint: 'misal: Rian Pratama',
                        prefixIcon: Icons.person_outline,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama lengkap wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // NIM / Nomor Identitas
                      CustomTextField(
                        controller: _identifierController,
                        label: _selectedRole == UserRole.mahasiswa
                            ? 'NIM (Nomor Induk Mahasiswa)'
                            : (_selectedRole == UserRole.ukm
                                ? 'ID / Nomor Registrasi UKM'
                                : 'NIP / NUPTK'),
                        hint: _selectedRole == UserRole.mahasiswa
                            ? 'contoh: 22753051'
                            : (_selectedRole == UserRole.ukm ? 'contoh: UKM-ROB-01' : '198005...'),
                        prefixIcon: Icons.badge_outlined,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nomor identitas wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Email Polinela
                      CustomTextField(
                        controller: _emailController,
                        label: 'Email Kampus / Organisasi',
                        hint: 'contoh: mahasiswa@polinela.ac.id',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Email wajib diisi';
                          }
                          if (!value.contains('@')) {
                            return 'Format email tidak valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Nomor WhatsApp / Telepon
                      CustomTextField(
                        controller: _phoneController,
                        label: 'Nomor WhatsApp / HP',
                        hint: 'contoh: 081234567890',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 14),

                      // Role Specific Dropdowns
                      if (_selectedRole == UserRole.mahasiswa || _selectedRole == UserRole.admin) ...[
                        // Jurusan Dropdown
                        _buildDropdownField(
                          label: 'Jurusan',
                          value: _selectedJurusan,
                          items: PolinelaUnitData.allJurusan,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedJurusan = val;
                                final availableProdi = PolinelaUnitData.prodiByJurusan[val] ?? [];
                                if (availableProdi.isNotEmpty) {
                                  _selectedProdi = availableProdi.first;
                                }
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 14),

                        if (_selectedRole == UserRole.mahasiswa) ...[
                          // Program Studi Dropdown
                          _buildDropdownField(
                            label: 'Program Studi',
                            value: _selectedProdi,
                            items: PolinelaUnitData.prodiByJurusan[_selectedJurusan] ?? PolinelaUnitData.prodiTI,
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedProdi = val;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 14),
                        ],
                      ],

                      if (_selectedRole == UserRole.ukm) ...[
                        // UKM Dropdown
                        _buildDropdownField(
                          label: 'Nama Unit Kegiatan Mahasiswa (UKM)',
                          value: _selectedUKM,
                          items: PolinelaUnitData.allUKM,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedUKM = val;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                      ],

                      // Password
                      CustomTextField(
                        controller: _passwordController,
                        label: 'Kata Sandi',
                        hint: 'Minimal 6 karakter',
                        obscureText: _obscurePassword,
                        prefixIcon: Icons.lock_outline,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off : Icons.visibility,
                            color: AppColors.textMuted,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Kata sandi wajib diisi';
                          }
                          if (value.length < 6) {
                            return 'Kata sandi minimal 6 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Konfirmasi Password
                      CustomTextField(
                        controller: _confirmPasswordController,
                        label: 'Konfirmasi Kata Sandi',
                        hint: 'Ulangi kata sandi Anda',
                        obscureText: _obscureConfirm,
                        prefixIcon: Icons.lock_clock_outlined,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirm ? Icons.visibility_off : Icons.visibility,
                            color: AppColors.textMuted,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureConfirm = !_obscureConfirm;
                            });
                          },
                        ),
                        validator: (value) {
                          if (value != _passwordController.text) {
                            return 'Konfirmasi kata sandi tidak cocok';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Register Button
                CustomButton(
                  text: 'Daftar Sekarang',
                  onPressed: _handleRegister,
                  isLoading: _isLoading,
                  icon: Icons.person_add_alt_1_rounded,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleOption(UserRole role, String label, IconData icon) {
    final isSelected = _selectedRole == role;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedRole = role;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryNavy : AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.primaryNavy : AppColors.borderLight,
              width: 1.2,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final effectiveItems = items.contains(value) ? items : [value, ...items];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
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
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.arrow_drop_down, color: AppColors.primaryNavy),
              items: effectiveItems.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(
                    item,
                    style: const TextStyle(fontSize: 13.5, color: AppColors.textPrimary),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

