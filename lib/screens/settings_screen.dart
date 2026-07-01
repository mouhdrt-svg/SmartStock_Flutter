import 'package:flutter/material.dart';
// Les chemins d'importation sont conservés tels quels
import 'appearance_settings.dart';
import 'security_settings.dart';
import 'support_settings.dart';
import 'data_system_settings.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _selectedIndex = 0;

  final List<Map<String, dynamic>> _settingsTabs = [
    // Traduction des titres des onglets
    {'title': 'Langue et Apparence', 'icon': Icons.language_outlined, 'screen': const AppearanceSettingsScreen()}, // اللغة والمظهر
    {'title': 'Sécurité et Confidentialité', 'icon': Icons.security_outlined, 'screen': const SecuritySettingsScreen()}, // الأمان والخصوصية
    {'title': 'Données et Système', 'icon': Icons.storage_outlined, 'screen': const DataSystemSettingsScreen()}, // إدارة البيانات والنظام
    {'title': 'Support et Assistance', 'icon': Icons.help_outline, 'screen': const SupportSettingsScreen()}, // الدعم والمساعدة
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Row(
        children: [
          // 1. Contenu de la Page Spécifique (Content Area) - تم تبديل الترتيب ليناسب LTR
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: _settingsTabs[_selectedIndex]['screen'],
            ),
          ),

          // 2. Barre Latérale des Paramètres (Side Menu)
          Container(
            width: 280,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, // تغيير للغة الفرنسية (LTR)
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 30, 20, 10),
                  child: Text(
                    "Paramètres de l'Application", // إعدادات التطبيق
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A202C)),
                    textAlign: TextAlign.left, // تغيير للغة الفرنسية
                  ),
                ),
                const Divider(color: Colors.grey, indent: 20, endIndent: 20),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: 10),
                    itemCount: _settingsTabs.length,
                    itemBuilder: (context, index) {
                      return _buildTabItem(
                        index: index,
                        title: _settingsTabs[index]['title'],
                        icon: _settingsTabs[index]['icon'],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ].reversed.toList(), // ** عكس ترتيب الـ Row لوضع الشريط الجانبي على اليمين (مثل التصميم العربي) **
      ),
    );
  }

  Widget _buildTabItem({required int index, required String title, required IconData icon}) {
    final bool isSelected = _selectedIndex == index;
    final Color activeColor = const Color(0xFF4CAF50);
    final Color inactiveColor = Colors.grey.shade600;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: isSelected ? Border.all(color: activeColor.withOpacity(0.3)) : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start, // تغيير للغة الفرنسية
          children: [
            Icon( // وضع الأيقونة أولاً لـ LTR
              icon,
              color: isSelected ? activeColor : inactiveColor,
              size: 24,
            ),
            const SizedBox(width: 15),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? activeColor : inactiveColor,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}