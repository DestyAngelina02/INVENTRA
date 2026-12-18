import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../models/user_model.dart';
import '../services/app_state_provider.dart';
import 'home/home_screen.dart';
import 'catalog/catalog_screen.dart';
import 'loans/incoming_loans_screen.dart';
import 'loans/loan_history_screen.dart';
import 'profile/profile_screen.dart';
import 'admin/admin_dashboard_screen.dart';
import 'admin/admin_users_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);
    final user = appState.currentUser;
    final isAdmin = user?.role == UserRole.admin;
    final pendingCount = appState.pendingApprovalsCount;

    // Normal User Screens
    final userScreens = [
      HomeScreen(onNavigateTab: _onTabTapped),
      const CatalogScreen(),
      const IncomingLoansScreen(),
      const LoanHistoryScreen(),
      const ProfileScreen(),
    ];

    // Admin Screens
    final adminScreens = [
      const AdminDashboardScreen(),
      const CatalogScreen(),
      const IncomingLoansScreen(), // Shows all campus loans
      const AdminUsersScreen(),
      const ProfileScreen(),
    ];

    final currentScreens = isAdmin ? adminScreens : userScreens;

    if (_currentIndex >= currentScreens.length) {
      _currentIndex = 0;
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: currentScreens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primaryNavy,
          unselectedItemColor: const Color(0xFF94A3B8),
          selectedFontSize: 11,
          unselectedFontSize: 10.5,
          type: BottomNavigationBarType.fixed,
          items: isAdmin
              ? [
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(Icons.dashboard_outlined, false),
                    activeIcon: _buildNavIcon(Icons.dashboard_rounded, true),
                    label: 'Dashboard',
                  ),
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(Icons.search_rounded, false),
                    activeIcon: _buildNavIcon(Icons.search_rounded, true),
                    label: 'Katalog',
                  ),
                  BottomNavigationBarItem(
                    icon: _buildCenterFloatingIcon(Icons.swap_horiz_rounded, pendingCount, false),
                    activeIcon: _buildCenterFloatingIcon(Icons.swap_horiz_rounded, pendingCount, true),
                    label: 'Transaksi',
                  ),
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(Icons.manage_accounts_outlined, false),
                    activeIcon: _buildNavIcon(Icons.manage_accounts_rounded, true),
                    label: 'Pengguna',
                  ),
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(Icons.person_outline_rounded, false),
                    activeIcon: _buildNavIcon(Icons.person_rounded, true),
                    label: 'Profil',
                  ),
                ]
              : [
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(Icons.home_outlined, false),
                    activeIcon: _buildNavIcon(Icons.home_filled, true),
                    label: 'Beranda',
                  ),
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(Icons.search_rounded, false),
                    activeIcon: _buildNavIcon(Icons.search_rounded, true),
                    label: 'Katalog',
                  ),
                  BottomNavigationBarItem(
                    icon: _buildCenterFloatingIcon(Icons.inventory_2_rounded, pendingCount, false),
                    activeIcon: _buildCenterFloatingIcon(Icons.inventory_2_rounded, pendingCount, true),
                    label: 'Pinjam',
                  ),
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(Icons.history_outlined, false),
                    activeIcon: _buildNavIcon(Icons.history_rounded, true),
                    label: 'Riwayat',
                  ),
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(Icons.person_outline_rounded, false),
                    activeIcon: _buildNavIcon(Icons.person_rounded, true),
                    label: 'Profil',
                  ),
                ],
        ),
      ),
    );
  }

  Widget _buildNavIcon(IconData icon, bool isSelected) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 23, color: isSelected ? AppColors.primaryNavy : const Color(0xFF94A3B8)),
        const SizedBox(height: 3),
        if (isSelected)
          Container(
            width: 4.5,
            height: 4.5,
            decoration: const BoxDecoration(
              color: AppColors.primaryNavy,
              shape: BoxShape.circle,
            ),
          )
        else
          const SizedBox(height: 4.5),
      ],
    );
  }

  Widget _buildCenterFloatingIcon(IconData icon, int count, bool isSelected) {
    return Container(
      width: 42,
      height: 42,
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withValues(alpha: isSelected ? 0.45 : 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 22),
          if (count > 0)
            Positioned(
              top: 5,
              right: 5,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444),
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
