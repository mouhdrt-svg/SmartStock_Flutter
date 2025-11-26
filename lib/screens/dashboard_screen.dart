// lib/screens/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// 🛑 Importation des pages de base
import 'login_page.dart'; // Pour y retourner lors de la déconnexion
import 'main_dashboard_page.dart'; // La page principale (les 16 modules)

// 🛑 Importation des autres pages qui apparaissent dans la barre latérale
// (Nous utilisons les chemins qui étaient présents dans main.dart)
import '../cote/products_page.dart';
import '../cote/analytics_screen.dart';
import '../client_dashboard_screen.dart';
import '../suppliers_dashboard_screen.dart';
import '../cote/user_management_screen.dart';
import '../settings_screen.dart';


class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedPageIndex = 0;
  bool isSidebarVisible = true;
  final PageController _pageController = PageController();

  // 🛑 Liste des pages contrôlées par la barre latérale
  final List<Widget> _pages = [
    const MainDashboardPage(),
    const ProductsPage(),
    const AnalyticsPage(),
    const ClientDashboardScreen(),
    const SupplierDashboardScreen(),
    const UserManagementScreen(),
    const SettingsScreen(),
  ];

  void _onMenuItemTapped(int index) {
    setState(() {
      _selectedPageIndex = index;
    });
    _pageController.jumpToPage(index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: isSidebarVisible ? 260 : 0,
            color: const Color(0xFF1A202C), // Arrière-plan sombre de la barre latérale
            child: isSidebarVisible
                ? ListView(
              padding: const EdgeInsets.symmetric(vertical: 20),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    children: [
                      Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                              color: const Color(0xFF4CAF50),
                              borderRadius: BorderRadius.circular(12)
                          ),
                          child: const Icon(Icons.inventory_2 , color: Colors.white , size: 24)
                      ),
                      const SizedBox(width: 12),
                      const Text(
                          "SmartStock",
                          style: TextStyle(
                              color: Colors.white ,
                              fontSize: 20,
                              fontWeight: FontWeight.bold ,
                              letterSpacing: 1.1
                          )
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _buildSidebarSectionTitle("Navigation Principale"),
                _buildMenuItem(0, Icons.dashboard_rounded , "Modules Principaux"),
                _buildMenuItem(1, Icons.inventory_2_outlined , "Produits"),
                _buildMenuItem(2, Icons.analytics_outlined , "Analytique"),

                const Divider(color: Colors.white12 , indent: 20, endIndent: 20, height: 30),

                _buildSidebarSectionTitle("Relations Commerciales"),
                _buildMenuItem(3, Icons.people_outline , "Clients"),
                _buildMenuItem(4, Icons.store_mall_directory_outlined , "Fournisseurs"),

                const Divider(color: Colors.white12 , indent: 20, endIndent: 20, height: 30),

                _buildSidebarSectionTitle("Système & Aide"),
                _buildMenuItem(5, Icons.manage_accounts_outlined ,"Gestion des Utilisateurs"),
                _buildMenuItem(6, Icons.settings_outlined , "Paramètres"),

                const SizedBox(height: 50),

                _buildMenuItem(7, Icons.logout_rounded , "Se Déconnecter", isLogout: true),
              ],
            )
                : const SizedBox(),
          ),
          Expanded(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  color: const Color(0xFF283A59), // Couleur sombre de l'AppBar pour correspondre au nouveau design
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                            isSidebarVisible ? Icons.menu_open_rounded : Icons.menu_rounded ,
                            size: 28,
                            color: Colors.white70 // Couleur de l'icône
                        ),
                        onPressed: () => setState(() => isSidebarVisible = !isSidebarVisible),
                      ),
                      const Spacer(),
                      IconButton(
                          onPressed: (){},
                          icon: const Icon(
                              Icons.notifications_outlined ,
                              size: 28,
                              color: Colors.white70 // Couleur de l'icône
                          )
                      ),
                      const SizedBox(width: 10),
                      const CircleAvatar(
                        backgroundColor: Color(0xFF4CAF50),
                        child: Icon(Icons.person , color: Colors.white ),
                      ),
                    ],
                  ),
                ),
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

  Widget _buildMenuItem(int index, IconData icon, String label, {bool isLogout = false}) {
    bool isSelected = _selectedPageIndex == index;
    Color activeColor = Colors.white ;
    Color inactiveColor = Colors.blueGrey.shade300; // Couleur cohérente avec l'arrière-plan sombre
    Color color = isLogout ? Colors.red.shade400 : (isSelected ? activeColor : inactiveColor);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
      child: InkWell(
        onTap: () {
          if (isLogout) {
            FirebaseAuth.instance.signOut();
            // 🛑 Navigation vers LoginPage depuis le nouveau fichier
            Navigator.pushReplacement (
              context,
              MaterialPageRoute(builder: (context) => const LoginPage()),
            );
          } else {
            _onMenuItemTapped(index);
          }
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF4CAF50).withOpacity(0.15) : Colors.transparent ,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 16),
              Text(
                label,
                style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Colors.grey[600], // Couleur plus claire pour apparaître sur l'arrière-plan sombre
          fontSize: 12,
          fontWeight: FontWeight.bold ,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}