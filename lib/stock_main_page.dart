import 'package:flutter/material.dart';

// ✅ استيراد الشاشات
import 'screens/stock/main_app_screen.dart';
import 'screens/stock/BarcodeGeneratorScreen.dart';
import 'stock_dashboard.dart';
import 'stock_list.dart';
import 'stock_details.dart';
import 'mouvement_screen.dart';
import 'inventaire_screen.dart';
import 'anomalies_screen.dart';
import 'litiges_screen.dart';
import 'parametres_screen.dart';
import 'LogisticsMainPage.dart';

class StockMainPage extends StatefulWidget {
  const StockMainPage({super.key});

  @override
  State<StockMainPage> createState() => _StockMainPageState();
}

class _StockMainPageState extends State<StockMainPage> {
  // قائمة الوحدات التي ستظهر في الشريط الجانبي
  final List<Map<String, dynamic>> stockModules = [
    {
      "title": "ACCUEIL",
      "icon": Icons.home_rounded,
      "color": Color(0xFF42A5F5),
      "page": const MainAppScreen(), // 👈 شاشة البداية الجديدة
    },
    {
      "title": "DASHBOARD",
      "icon": Icons.analytics_outlined,
      "color": const Color(0xFF88D2FF),
      "page": const StockDashboard(),
    },
    {
      "title": "LISTE STOCK",
      "icon": Icons.inventory_2_rounded,
      "color": const Color(0xFF4CAF50),
      "page": const StockListPage(),
    },
    {
      "title": "MOUVEMENTS",
      "icon": Icons.swap_horiz_rounded,
      "color": const Color(0xFFC3A3FF),
      "page": const MouvementScreen(),
    },
    {
      "title": "GÉNÉRATEUR CODE",
      "icon": Icons.qr_code_rounded,
      "color": const Color(0xFF00BCD4),
      "page": const BarcodeGeneratorScreen(),
    },
    {
      "title": "GESTION CHARGEMENTS",
      "icon": Icons.local_shipping_outlined,
      "color": const Color(0xFFFFA000),
      "page": const LogisticsMainPage(),
    },
    {
      "title": "INVENTAIRE",
      "icon": Icons.fact_check_rounded,
      "color": const Color(0xFFFFCC80),
      "page": const InventaireScreen(),
    },
    {
      "title": "ANOMALIES",
      "icon": Icons.warning_amber_rounded,
      "color": const Color(0xFFF44336),
      "page": const AnomaliesScreen(),
    },
    {
      "title": "LITIGES",
      "icon": Icons.report_problem_rounded,
      "color": const Color(0xFFFF5722),
      "page": const LitigesScreen(),
    },
    {
      "title": "PARAMÈTRES",
      "icon": Icons.settings_rounded,
      "color": const Color(0xFF607D8B),
      "page": const ParametresScreen(),
    },
  ];

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    const Color darkBackgroundColor = Color(0xFF1E2734);
    const Color sidebarColor = Color(0xFF121820);

    final Widget currentPage = stockModules[_selectedIndex]['page'] as Widget;

    return Scaffold(
      backgroundColor: darkBackgroundColor,
      body: Row(
        children: [
          // الشريط الجانبي
          Container(
            width: 250,
            color: sidebarColor,
            child: Column(
              children: [
                Container(
                  padding:
                  const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                  child: const Text(
                    "SMARTSTOCK",
                    style: TextStyle(
                      color: Color(0xFF88D2FF),
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: stockModules.length,
                    itemBuilder: (context, index) {
                      final module = stockModules[index];
                      return _buildSidebarItem(
                        title: module['title'] as String,
                        icon: module['icon'] as IconData,
                        isSelected: index == _selectedIndex,
                        onTap: () {
                          setState(() {
                            _selectedIndex = index;
                          });
                        },
                      );
                    },
                  ),
                ),
                const Divider(color: Color(0xFF2C3E50), height: 1),
                Padding(
                  padding: const EdgeInsets.only(bottom: 20, top: 10),
                  child: _buildSidebarItem(
                    title: "DÉCONNEXION",
                    icon: Icons.logout_rounded,
                    isSelected: false,
                    onTap: () {
                      // منطق تسجيل الخروج هنا
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: currentPage),
        ],
      ),
    );
  }

  Widget _buildSidebarItem({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    const Color primaryTextColor = Colors.white;
    const Color unselectedIconColor = Color(0xFFA0AEC0);
    const Color selectionColor = Color(0xFF5F51A8);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        decoration: BoxDecoration(
          color:
          isSelected ? selectionColor.withOpacity(0.2) : Colors.transparent,
          border: isSelected
              ? const Border(left: BorderSide(color: selectionColor, width: 4))
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? selectionColor : unselectedIconColor,
              size: 20,
            ),
            const SizedBox(width: 15),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? primaryTextColor : unselectedIconColor,
                fontSize: 14,
                fontWeight:
                isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
