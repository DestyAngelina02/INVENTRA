import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../services/app_state_provider.dart';
import '../../widgets/inventory_card.dart';
import '../../widgets/notification_sheet.dart';
import '../catalog/item_detail_screen.dart';
import '../inventory/manage_inventory_screen.dart';

class HomeScreen extends StatefulWidget {
  final Function(int tabIndex)? onNavigateTab;

  const HomeScreen({super.key, this.onNavigateTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoanReady = true;

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);
    final user = appState.currentUser;
    final items = appState.items;
    final recentItems = items.take(5).toList();

    final totalItems = appState.totalItemsCount;
    final availableItems = appState.totalAvailableItemsCount;
    final percentAvailable = totalItems > 0 ? ((availableItems / totalItems) * 100).round() : 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC), // Soft modern iLab light-blue background
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryNavy,
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 400));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Top Header: User avatar, greeting, ON/OFF toggle, notification bell
                _buildHeader(context, user, appState),
                const SizedBox(height: 16),

                // 2. Hero Progress Card (matching reference design with circular gauge & action pill)
                _buildHeroProgressCard(context, availableItems, totalItems, percentAvailable),
                const SizedBox(height: 22),

                // 3. Menu Utama (8-tile squircle grid matching the user's reference image)
                _buildMenuUtama(context, appState.pendingApprovalsCount),
                const SizedBox(height: 22),

                // 4. Kategori Inventaris Horizontal Carousel (matching "Kategori Kelas" cards in reference)
                _buildKategoriHorizontal(context),
                const SizedBox(height: 24),

                // 5. Daftar Barang Terbaru (with real equipment photos from iLab & Polinela)
                _buildRecentItemsSection(context, recentItems),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UserModel? user, AppStateProvider appState) {
    final firstName = user != null ? user.name.split(' ').first : 'Pengguna';
    final notificationCount = appState.pendingApprovalsCount;

    return Row(
      children: [
        // Avatar with green active status ring
        Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF00E676), Color(0xFF0D6EFD)],
                ),
              ),
              child: CircleAvatar(
                radius: 23,
                backgroundColor: AppColors.primaryNavy,
                child: Text(
                  firstName.isNotEmpty ? firstName[0].toUpperCase() : 'U',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 1,
              bottom: 1,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFF00E676),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 12),

        // Greeting
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo $firstName,',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                user != null ? '${user.unitName} • Polinela' : 'Civitas Polinela',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),

        // ON / OFF Toggle Pill (like reference image)
        GestureDetector(
          onTap: () {
            setState(() {
              _isLoanReady = !_isLoanReady;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  _isLoanReady
                      ? 'Status: Siap Meminjam & Berbagi Aset (ON)'
                      : 'Status: Mode Sibuk / Istirahat (OFF)',
                ),
                duration: const Duration(seconds: 1),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
            decoration: BoxDecoration(
              color: _isLoanReady ? const Color(0xFF3B82F6) : AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isLoanReady ? const Color(0xFF2563EB) : AppColors.borderLight,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _isLoanReady ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'ON',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: _isLoanReady ? AppColors.primaryNavy : AppColors.textMuted,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: !_isLoanReady ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'OFF',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: !_isLoanReady ? AppColors.danger : Colors.white70,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),

        // Bell Notification with Badge (like reference image)
        GestureDetector(
          onTap: () {
            NotificationSheet.show(context, appState);
          },
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2563EB).withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.notifications_outlined, color: Colors.white, size: 20),
                if (notificationCount > 0)
                  Positioned(
                    top: 8,
                    right: 8,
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
          ),
        ),
      ],
    );
  }

  Widget _buildHeroProgressCard(
    BuildContext context,
    int availableItems,
    int totalItems,
    int percentAvailable,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF0F1E36), // Deep rich navy matching reference
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0A192F).withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Background subtle wave
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.03),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 44),
            child: Row(
              children: [
                // Circular Progress Gauge (matching reference 75% green circle)
                SizedBox(
                  width: 68,
                  height: 68,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: percentAvailable / 100,
                        strokeWidth: 6.5,
                        backgroundColor: Colors.white.withValues(alpha: 0.12),
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00E676)),
                        strokeCap: StrokeCap.round,
                      ),
                      Text(
                        '$percentAvailable%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),

                // Card Text & Stats
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ketersediaan Aset Kampus',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      RichText(
                        text: TextSpan(
                          text: '$availableItems ',
                          style: const TextStyle(
                            color: Color(0xFF00E676),
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                          children: [
                            TextSpan(
                              text: 'dari $totalItems Unit ',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const TextSpan(
                              text: 'Siap Pakai',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Linear Progress Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: percentAvailable / 100,
                          minHeight: 5,
                          backgroundColor: Colors.white.withValues(alpha: 0.15),
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00E676)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Action Button popping out at bottom right (like "Lanjut Belajar ->" in reference)
          Positioned(
            right: 14,
            bottom: -15,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  if (widget.onNavigateTab != null) {
                    widget.onNavigateTab!(1); // Open catalog tab
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2563EB).withValues(alpha: 0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Cari Alat Lab',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuUtama(BuildContext context, int pendingCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        const Text(
          'Menu Utama',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 14),

        // Row 1 (4 items)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSquircleMenuTile(
              label: 'Katalog\nInventaris',
              icon: Icons.menu_book_rounded,
              iconColor: Colors.white,
              bgColor: const Color(0xFF132238), // Dark active state like reference
              textColor: Colors.white,
              onTap: () {
                if (widget.onNavigateTab != null) widget.onNavigateTab!(1);
              },
            ),
            _buildSquircleMenuTile(
              label: 'Alat Lab\nTerpadu',
              icon: Icons.science_rounded,
              iconColor: const Color(0xFF0D6EFD),
              badgeText: 'NEW',
              badgeColor: const Color(0xFF10B981),
              onTap: () {
                if (widget.onNavigateTab != null) widget.onNavigateTab!(1);
              },
            ),
            _buildSquircleMenuTile(
              label: 'Permintaan\nMasuk',
              icon: Icons.chat_bubble_rounded,
              iconColor: const Color(0xFF0D6EFD),
              badgeText: pendingCount > 0 ? '$pendingCount' : null,
              badgeColor: const Color(0xFFEF4444),
              onTap: () {
                if (widget.onNavigateTab != null) widget.onNavigateTab!(2);
              },
            ),
            _buildSquircleMenuTile(
              label: 'Riwayat\nPinjaman',
              icon: Icons.assignment_turned_in_rounded,
              iconColor: const Color(0xFF10B981),
              onTap: () {
                if (widget.onNavigateTab != null) widget.onNavigateTab!(3);
              },
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Row 2 (4 items)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSquircleMenuTile(
              label: 'Pengembalian\nAset',
              icon: Icons.campaign_rounded,
              iconColor: const Color(0xFF0D6EFD),
              onTap: () {
                if (widget.onNavigateTab != null) widget.onNavigateTab!(3);
              },
            ),
            _buildSquircleMenuTile(
              label: 'Jadwal\nAmbil',
              icon: Icons.calendar_month_rounded,
              iconColor: const Color(0xFF38BDF8),
              onTap: () {
                if (widget.onNavigateTab != null) widget.onNavigateTab!(2);
              },
            ),
            _buildSquircleMenuTile(
              label: 'Aset Unit\nSaya',
              icon: Icons.folder_special_rounded,
              iconColor: const Color(0xFF2563EB),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ManageInventoryScreen()),
                );
              },
            ),
            _buildSquircleMenuTile(
              label: 'Semua\nKategori',
              icon: Icons.grid_view_rounded,
              iconColor: const Color(0xFFF59E0B),
              onTap: () {
                if (widget.onNavigateTab != null) widget.onNavigateTab!(1);
              },
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 3-dot carousel indicator like reference image
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 18,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF94A3B8),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 6,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 6,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSquircleMenuTile({
    required String label,
    required IconData icon,
    required Color iconColor,
    Color? bgColor,
    Color? textColor,
    String? badgeText,
    Color? badgeColor,
    required VoidCallback onTap,
  }) {
    final isCustomBg = bgColor != null;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 84,
          decoration: BoxDecoration(
            color: bgColor ?? const Color(0xFFE5EEF9), // Soft light-blue neumorphic background
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCustomBg ? Colors.transparent : const Color(0xFFD6E4F5),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isCustomBg ? 0.15 : 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Badge if any
              if (badgeText != null)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: badgeColor ?? const Color(0xFFEF4444),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badgeText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),

              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 26, color: iconColor),
                    const SizedBox(height: 5),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: textColor ?? const Color(0xFF1E293B),
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKategoriHorizontal(BuildContext context) {
    final clusters = [
      {
        'title': 'Lab Komputer & IT',
        'sub': 'Proyektor, Switch & IoT',
        'items': '6 Aset Terdaftar',
        'percent': 0.85,
        'color': const Color(0xFF102A45),
        'accent': const Color(0xFF38BDF8),
        'icon': Icons.computer_rounded,
      },
      {
        'title': 'Lab Terpadu & Riset',
        'sub': 'Spektrofotometer & Mikroskop',
        'items': '5 Aset Terdaftar',
        'percent': 0.70,
        'color': const Color(0xFF0F3B3E),
        'accent': const Color(0xFF00E676),
        'icon': Icons.biotech_rounded,
      },
      {
        'title': 'Peralatan Ormawa & UKM',
        'sub': 'Tenda, Sound & Drone',
        'items': '8 Aset Terdaftar',
        'percent': 0.60,
        'color': const Color(0xFF281E48),
        'accent': const Color(0xFFA855F7),
        'icon': Icons.groups_rounded,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Kelompok Inventaris Lab',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.2,
              ),
            ),
            GestureDetector(
              onTap: () {
                if (widget.onNavigateTab != null) widget.onNavigateTab!(1);
              },
              child: const Text(
                'Lihat Semua',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2563EB),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        SizedBox(
          height: 105,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: clusters.length,
            separatorBuilder: (c, i) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final c = clusters[index];
              final percent = c['percent'] as double;
              final accent = c['accent'] as Color;
              final bg = c['color'] as Color;

              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  if (widget.onNavigateTab != null) widget.onNavigateTab!(1);
                },
                child: Container(
                  width: 175,
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: bg.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(c['icon'] as IconData, size: 20, color: accent),
                          Text(
                            '${(percent * 100).toInt()}% Siap',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: accent,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c['title'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            c['items'] as String,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: percent,
                          minHeight: 3.5,
                          backgroundColor: Colors.white.withValues(alpha: 0.15),
                          valueColor: AlwaysStoppedAnimation<Color>(accent),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRecentItemsSection(BuildContext context, List<dynamic> recentItems) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aset Inventaris Terbaru',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.2,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Foto & data alat praktikum iLab Polinela',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                if (widget.onNavigateTab != null) widget.onNavigateTab!(1);
              },
              child: const Text(
                'Lihat Semua',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2563EB),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: recentItems.length,
          itemBuilder: (context, index) {
            final item = recentItems[index];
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
      ],
    );
  }
}
