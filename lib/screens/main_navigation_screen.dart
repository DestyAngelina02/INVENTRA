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

    // Ensure valid index if switched from 5-item tabs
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
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primaryNavy,
          unselectedItemColor: AppColors.textMuted,
          selectedFontSize: 11.5,
          unselectedFontSize: 11,
          type: BottomNavigationBarType.fixed,
          items: isAdmin
              ? [
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.dashboard_outlined),
                    activeIcon: Icon(Icons.dashboard),
                    label: 'Dashboard',
                  ),
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.grid_view_outlined),
                    activeIcon: Icon(Icons.grid_view),
                    label: 'Katalog',
                  ),
                  BottomNavigationBarItem(
                    icon: _buildBadgeIcon(Icons.swap_horiz_outlined, pendingCount),
                    activeIcon: _buildBadgeIcon(Icons.swap_horiz, pendingCount),
                    label: 'Transaksi',
                  ),
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.manage_accounts_outlined),
                    activeIcon: Icon(Icons.manage_accounts),
                    label: 'Pengguna',
                  ),
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline),
                    activeIcon: Icon(Icons.person),
                    label: 'Profil',
                  ),
                ]
              : [
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.home_outlined),
                    activeIcon: Icon(Icons.home),
                    label: 'Beranda',
                  ),
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.grid_view_outlined),
                    activeIcon: Icon(Icons.grid_view),
                    label: 'Katalog',
                  ),
                  BottomNavigationBarItem(
                    icon: _buildBadgeIcon(Icons.inventory_outlined, pendingCount),
                    activeIcon: _buildBadgeIcon(Icons.inventory_2, pendingCount),
                    label: 'Peminjaman',
                  ),
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.history_outlined),
                    activeIcon: Icon(Icons.history),
                    label: 'Riwayat',
                  ),
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline),
                    activeIcon: Icon(Icons.person),
                    label: 'Profil',
                  ),
                ],
        ),
      ),
    );
  }

  Widget _buildBadgeIcon(IconData icon, int count) {
    if (count <= 0) {
      return Icon(icon);
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
        Positioned(
          right: -6,
          top: -4,
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              color: AppColors.danger,
              shape: BoxShape.circle,
            ),
            constraints: const BoxConstraints(
              minWidth: 15,
              minHeight: 15,
            ),
            child: Text(
              '$count',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
