import 'package:flutter/material.dart';

// 💡 يجب التأكد من صحة مسارات الاستيراد هذه بناءً على هيكل مجلدات مشروعك
import 'package:drm_ai/screens/interface/qualite/indicators_screen.dart';
import 'package:drm_ai/screens/interface/qualite/audits_screen.dart';
import 'package:drm_ai/screens/interface/qualite/certifications_screen.dart';
import 'package:drm_ai/screens/interface/qualite/nonconformities_screen.dart';
import 'package:drm_ai/screens/interface/qualite/documents_screen.dart';
import 'package:drm_ai/screens/interface/qualite/settings_screen.dart';

// --------------------------------------------------
// 💡 الـ Widget الجديد: محتوى لوحة التحكم (Dashboard)
// --------------------------------------------------

// تم إنشاء هذا الـ Widget لاستضافة محتوى لوحة التحكم (القسم 0 في الشريط الجانبي)
class DashboardContent extends StatelessWidget {
  const DashboardContent({super.key});

  // يجب استخدام نفس الألوان أو جلبها من الـ Theme
  final Color textDark = const Color(0xFF2C3E50);
  final Color textSecondary = const Color(0xFF8899A6);
  final Color cardColor = Colors.white;

  @override
  Widget build(BuildContext context) {
    // للوصول إلى الدوال المساعدة (Helper Functions) في State
    final _QualityDashboardScreenState state =
    context.findAncestorStateOfType<_QualityDashboardScreenState>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        state._buildTitleSection(textDark, textSecondary),
        const SizedBox(height: 30),
        state._buildKPICardsQuality(), // مؤشرات الجودة
        const SizedBox(height: 50),
        state._buildRecentActivitiesSectionQuality(textDark, cardColor, textSecondary), // أنشطة الجودة
      ],
    );
  }
}

// --------------------------------------------------
// La classe principale du tableau de bord Qualité
// --------------------------------------------------
class QualityDashboardScreen extends StatefulWidget {
  const QualityDashboardScreen({super.key});

  @override
  State<QualityDashboardScreen> createState() => _QualityDashboardScreenState();
}

class _QualityDashboardScreenState extends State<QualityDashboardScreen> {
  int _selectedIndex = 0;

  // Liste des éléments de la barre latérale pour le module Qualité
  final List<Map<String, dynamic>> _sidebarItems = [
    {"title": "DASHBOARD", "icon": Icons.bar_chart_rounded},
    {"title": "INDICATEURS", "icon": Icons.analytics_rounded},
    {"title": "AUDITS", "icon": Icons.check_circle_outline_rounded},
    {"title": "CERTIFICATIONS", "icon": Icons.verified_rounded},
    {"title": "NON-CONFORMITÉS", "icon": Icons.warning_amber_rounded},
    {"title": "DOCUMENTS", "icon": Icons.folder_open_rounded},
    {"title": "PARAMÈTRES", "icon": Icons.settings_rounded},
  ];

  // 💡 القائمة الجديدة: ربط مؤشر الـ index بالـ Widget الصحيح
  final List<Widget> _pages = const [
    // 0: DASHBOARD
    DashboardContent(),
    // 1: INDICATEURS
    IndicatorsScreen(),
    // 2: AUDITS
    AuditsScreen(),
    // 3: CERTIFICATIONS
    CertificationsScreen(),
    // 4: NON-CONFORMITÉS
    NonconformitiesScreen(),
    // 5: DOCUMENTS
    DocumentsScreen(),
    // 6: PARAMÈTRES
    SettingsScreen(),
  ];


  // Les couleurs utilisées dans le design
  final Color darkBackgroundColor = const Color(0xFF131A26);
  final Color primaryColor = const Color(0xFF5532A5); // Couleur principale (Violet)
  final Color secondaryColor = const Color(0xFFFFFFFF);
  final Color dashboardBackgroundColor = const Color(0xFFF0F2F5);
  final Color cardColor = Colors.white;
  final Color textDark = const Color(0xFF2C3E50);
  final Color textSecondary = const Color(0xFF8899A6);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Barre latérale
          _buildSidebar(darkBackgroundColor, primaryColor, secondaryColor),

          // 2. Contenu الرئيسي
          Expanded(
            child: Container(
              color: dashboardBackgroundColor,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.only(top: 20, right: 40, left: 40, bottom: 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(textDark), // يحتوي على زر العودة
                      const SizedBox(height: 30),

                      // 💡 التصحيح هنا: يتم عرض الـ Widget الصحيح من قائمة _pages
                      _pages[_selectedIndex],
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

// --------------------------------------------------
// Fonctions du Tableau de Bord Spécifiques à la Qualité
// (هذه الدوال لم يتم تغييرها، بل تم نقل استدعائها إلى DashboardContent)
// --------------------------------------------------

  // 1. En-tête (Header) - Intègre le bouton de retour
  Widget _buildHeader(Color textDark) {
    return Row(
      children: [
        // 💡 Ajout d'InkWell pour rendre l'icône cliquable
        InkWell(
          onTap: () {
            // Retour à l'écran précédent dans la pile de navigation
            Navigator.pop(context);
          },
          child: const Padding(
            padding: EdgeInsets.all(4.0), // Pour faciliter le clic
            child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Color(0xFF2C3E50),
                size: 20
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          "Dashboard Qualité",
          style: TextStyle(
            color: textDark,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // 2. Titre principal de la section
  Widget _buildTitleSection(Color textDark, Color textSecondary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Vue d'ensemble Qualité",
          style: TextStyle(
            color: textDark,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // 3. Cartes de statistiques (KPIs) pour la Qualité
  Widget _buildKPICardsQuality() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Carte 1: Taux de Conformité
          _buildStatCard(
            "98.5%",
            "Taux de Conformité",
            Icons.verified_user_rounded,
            const Color(0xFF27AE60),
            "+0.5%",
            Colors.green.shade600,
          ),
          const SizedBox(width: 30),

          // Carte 2: Non-Conformités Ouvertes
          _buildStatCard(
            "7",
            "Non-Conformités Ouvertes",
            Icons.bug_report_rounded,
            Colors.red.shade700,
            "+2",
            Colors.red.shade600,
          ),
          const SizedBox(width: 30),

          // Carte 3: Certifications sur le point d'expirer
          _buildStatCard(
            "3",
            "Certifications Expirant",
            Icons.date_range_rounded,
            Colors.orange.shade700,
            null,
            null,
          ),
        ],
      ),
    );
  }

  // 4. Section des Activités Récentes pour la Qualité
  Widget _buildRecentActivitiesSectionQuality(Color textDark, Color cardColor, Color textSecondary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Activités Qualité Récentes",
          style: TextStyle(
            color: textDark,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        // Carte 1: Nouvel Audit
        _buildActivityCard(
          "Audit Interne Planifié",
          "Unité de Production - 2025/11/15", // Traduction du sous-titre
          Icons.schedule_rounded,
          Colors.blue.shade600,
          cardColor,
          textSecondary,
        ),
        const SizedBox(height: 15),
        // Carte 2: Clôture d'une Non-Conformité
        _buildActivityCard(
          "Non-Conformité #45 Clôturée",
          "Problème d'emballage résolu", // Traduction du sous-titre
          Icons.done_all_rounded,
          Colors.green.shade600,
          cardColor,
          textSecondary,
        ),
        const SizedBox(height: 15),
        // Carte 3: Nouveau Document
        _buildActivityCard(
          "Mise à Jour Document QC-001",
          "Nouvelle procédure de contrôle des matières premières", // Traduction du sous-titre
          Icons.description_rounded,
          Colors.indigo.shade600,
          cardColor,
          textSecondary,
        ),
      ],
    );
  }

// --------------------------------------------------
// Fonctions d'aide هيكلية (لم يتم تغييرها)
// --------------------------------------------------

  // Structure de carte KPI
  Widget _buildStatCard(String value, String title, IconData icon, Color iconColor, String? changeText, Color? changeColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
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
                Icon(icon, color: iconColor, size: 28),
                if (changeText != null && changeColor != null)
                  Text(
                    changeText,
                    style: TextStyle(
                      color: changeColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              value,
              style: TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade900,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Structure de carte d'activité
  Widget _buildActivityCard(String title, String subtitle, IconData icon, Color iconColor, Color cardColor, Color subtitleColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: subtitleColor,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF8899A6)),
        ],
      ),
    );
  }

  // Barre latérale (Sidebar)
  Widget _buildSidebar(Color backgroundColor, Color selectedColor, Color textColor) {
    return Container(
      width: 250,
      color: backgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 40, left: 20, bottom: 30),
            child: Text(
              "SMARTSTOCK",
              style: TextStyle(
                color: textColor,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: _sidebarItems.length,
              itemBuilder: (context, index) {
                final item = _sidebarItems[index];

                return _buildSidebarItem(
                    item['title'],
                    item['icon'],
                    isSelected: _selectedIndex == index,
                    selectedColor: selectedColor,
                    textColor: textColor,
                    onTap: () {
                      setState(() {
                        _selectedIndex = index;
                      });
                    }
                );
              },
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // Élément dans la barre latérale
  Widget _buildSidebarItem(String title, IconData icon, {required bool isSelected, required Color selectedColor, required Color textColor, required VoidCallback onTap}) {
    final itemColor = isSelected ? selectedColor.withOpacity(0.9) : Colors.transparent;
    final itemTextColor = isSelected ? Colors.white : textColor.withOpacity(0.8);

    return Container(
      margin: const EdgeInsets.only(right: 15),
      decoration: BoxDecoration(
        color: itemColor,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        // Utilise une bordور (Border) على اليسار للتأكيد على الاختيار
        border: isSelected ? Border(left: BorderSide(color: selectedColor, width: 4)) : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Row(
              children: [
                Icon(icon, color: itemTextColor, size: 24),
                const SizedBox(width: 15),
                Text(
                  title,
                  style: TextStyle(
                    color: itemTextColor,
                    fontSize: 16,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}