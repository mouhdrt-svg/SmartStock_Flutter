import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// 🛑 Importation des pages
import 'login_page.dart';
import 'main_dashboard_page.dart';
import '../../cote/products_page.dart';
import '../../cote/analytics_screen.dart';
import '../interface/client_dashboard_screen.dart';
import '../../cote/suppliers_dashboard_screen.dart';
import '../../cote/user_management_screen.dart';
import '../settings_screen.dart';

// ─── Design Tokens (identiques à MainDashboardPage) ──────────────────────────
class _DC {
  static const bg       = Color(0xFF0D1627);
  static const surface  = Color(0xFF152035);
  static const surface2 = Color(0xFF1A2740);
  static const border   = Color(0x12FFFFFF);
  static const accent   = Color(0xFF3A86FF);
  static const text     = Color(0xFFE8EDF5);
  static const muted    = Color(0xFF6B7FA3);
  static const green    = Color(0xFF2D6A4F);
}
// ─────────────────────────────────────────────────────────────────────────────

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int  _selectedIndex  = 0;
  bool _sidebarVisible = true;
  final PageController _pageController = PageController();

  final List<Widget> _pages = const [
    MainDashboardPage(),
    ProductsPage(),
    AnalyticsPage(),
    ClientDashboardScreen(),
    SupplierDashboardScreen(),
    UserManagementScreen(),
    SettingsScreen(),
  ];

  void _selectPage(int index) {
    setState(() => _selectedIndex = index);
    _pageController.jumpToPage(index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // ─── BUILD ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _DC.bg,
      body: Row(
        children: [
          // ── SIDEBAR ────────────────────────────────────────────────────────────
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            width: _sidebarVisible ? 260 : 0,
            child: _sidebarVisible ? _buildSidebar() : const SizedBox.shrink(),
          ),

          // ── MAIN AREA ──────────────────────────────────────────────────────────
          Expanded(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: _pages,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── SIDEBAR ─────────────────────────────────────────────────────────────────
  Widget _buildSidebar() {
    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: _DC.surface,
        border: Border(right: BorderSide(color: _DC.border)),
      ),
      child: Column(
        children: [
          // Logo
          Container(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: _DC.border)),
            ),
            child: Image.asset(
              'assets/images/drm_ai.jpg',
              height: 46,
              fit: BoxFit.contain,
            ),
          ),

          // Nav items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              children: [
                _sectionLabel('Navigation Principale'),
                _navItem(0, Icons.dashboard_rounded,       'Modules Principaux'),
                _navItem(1, Icons.inventory_2_outlined,    'Produits'),
                _navItem(2, Icons.analytics_outlined,      'Analytique'),

                _divider(),

                _sectionLabel('Relations Commerciales'),
                _navItem(3, Icons.people_outline,                  'Clients'),
                _navItem(4, Icons.store_mall_directory_outlined,   'Fournisseurs'),

                _divider(),

                _sectionLabel('Système & Aide'),
                _navItem(5, Icons.manage_accounts_outlined, 'Gestion des Utilisateurs'),
                _navItem(6, Icons.settings_outlined,        'Paramètres'),

                const SizedBox(height: 24),
                _logoutItem(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: _DC.muted,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _divider() => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Divider(color: _DC.border, height: 1),
  );

  Widget _navItem(int index, IconData icon, String label) {
    final isActive = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _selectPage(index),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: isActive ? _DC.accent.withOpacity(0.15) : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(icon,
                  size: 19,
                  color: isActive ? _DC.accent : _DC.muted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(label,
                    style: TextStyle(
                      color: isActive ? _DC.accent : _DC.muted,
                      fontSize: 13.5,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
                if (isActive)
                  Container(
                    width: 5, height: 5,
                    decoration: const BoxDecoration(
                      color: _DC.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _logoutItem() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            FirebaseAuth.instance.signOut();
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginPage()),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.red.withOpacity(0.15)),
            ),
            child: const Row(
              children: [
                Icon(Icons.logout_rounded, size: 19, color: Color(0xFFFC8181)),
                SizedBox(width: 12),
                Text('Se Déconnecter',
                  style: TextStyle(
                    color: Color(0xFFFC8181),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── TOPBAR ───────────────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    final userName = FirebaseAuth.instance.currentUser?.displayName ?? 'Admin';

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: _DC.surface,
        border: Border(bottom: BorderSide(color: _DC.border)),
      ),
      child: Row(
        children: [
          // Toggle sidebar button
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => setState(() => _sidebarVisible = !_sidebarVisible),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  _sidebarVisible ? Icons.menu_open_rounded : Icons.menu_rounded,
                  size: 22,
                  color: _DC.muted,
                ),
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Page title
          Text(
            _pageTitle(_selectedIndex),
            style: const TextStyle(
              color: _DC.text,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),

          const Spacer(),

          // Notification
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(50),
            child: InkWell(
              borderRadius: BorderRadius.circular(50),
              onTap: () {},
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.notifications_outlined, color: _DC.text, size: 22),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Avatar + popup
          _buildAvatarMenu(userName),
        ],
      ),
    );
  }

  String _pageTitle(int index) {
    const titles = [
      'Modules Principaux',
      'Produits',
      'Analytique',
      'Clients',
      'Fournisseurs',
      'Gestion des Utilisateurs',
      'Paramètres',
    ];
    return index < titles.length ? titles[index] : '';
  }

  Widget _buildAvatarMenu(String userName) {
    return PopupMenuButton<String>(
      offset: const Offset(0, 50),
      color: _DC.surface2,
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      icon: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2D6A4F), Color(0xFF3A86FF)],
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
        ),
        child: const Icon(Icons.person, color: Colors.white, size: 18),
      ),
      onSelected: (v) {
        if (v == 'logout') {
          FirebaseAuth.instance.signOut();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginPage()),
          );
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          enabled: false,
          child: Text(userName,
              style: const TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'logout',
          child: Row(children: const [
            Icon(Icons.logout, color: Colors.redAccent, size: 18),
            SizedBox(width: 10),
            Text('Se Déconnecter',
                style: TextStyle(color: Colors.redAccent, fontSize: 13)),
          ]),
        ),
      ],
    );
  }
}