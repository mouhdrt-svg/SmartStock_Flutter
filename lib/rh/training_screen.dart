import 'package:flutter/material.dart';

class TrainingScreen extends StatefulWidget {
  const TrainingScreen({super.key});

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  int _selectedIndex = 0;

  // 💡 Changement ici : Propriétés des Ressources Humaines (RH) au lieu du Stock
  final List<Map<String, dynamic>> _sidebarItems = [
    {"title": "DASHBOARD", "icon": Icons.dashboard_rounded}, // Icône générale
    {"title": "EMPLOYES", "icon": Icons.people_alt_rounded}, // Gestion des employés
    {"title": "CONGÉS", "icon": Icons.calendar_today_rounded}, // Gestion des congés
    {"title": "FORMATION", "icon": Icons.school_rounded}, // Formation et développement
    {"title": "ÉVALUATIONS", "icon": Icons.trending_up_rounded}, // Évaluation et performance
    {"title": "RECRUTEMENT", "icon": Icons.person_add_alt_1_rounded}, // Recrutement
    {"title": "PARAMÈTRES", "icon": Icons.settings_rounded},
  ];

  // Couleurs (sans changement)
  final Color darkBackgroundColor = const Color(0xFF131A26);
  final Color primaryColor = const Color(0xFF5532A5);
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
          _buildSidebar(darkBackgroundColor, primaryColor, secondaryColor),
          Expanded(
            child: Container(
              color: dashboardBackgroundColor,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.only(top: 20, right: 40, left: 40, bottom: 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(textDark),
                      const SizedBox(height: 30),
                      if (_selectedIndex == 0) // Contenu du tableau de bord RH
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTitleSection(textDark, textSecondary),
                            const SizedBox(height: 30),
                            _buildKPICardsRH(), // Indicateurs RH
                            const SizedBox(height: 50),
                            _buildRecentActivitiesSectionRH(textDark, cardColor, textSecondary), // Activités RH
                          ],
                        )
                      else
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(50.0),
                            child: Text(
                              "Page ${_sidebarItems[_selectedIndex]['title']} en construction...",
                              style: TextStyle(fontSize: 24, color: textSecondary),
                            ),
                          ),
                        )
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
  // Fonctions de construction de la barre latérale (restées les mêmes avec la nouvelle liste)
  // --------------------------------------------------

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

  // Élément de la barre latérale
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

// --------------------------------------------------
// Fonctions du tableau de bord (Indicateurs RH)
// --------------------------------------------------

  Widget _buildHeader(Color textDark) {
    return Row(
      children: [
        const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2C3E50), size: 20),
        const SizedBox(width: 10),
        Text(
          "Dashboard RH",
          style: TextStyle(
            color: textDark,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildTitleSection(Color textDark, Color textSecondary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Vue d'ensemble RH",
          style: TextStyle(
            color: textDark,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Cartes de statistiques (KPIs) - KPIs spécifiques aux Ressources Humaines
  Widget _buildKPICardsRH() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Carte 1: Nombre total d'employés
          _buildStatCard(
            "145",
            "Total Employés",
            Icons.people_alt_rounded,
            const Color(0xFF3498DB),
            "+5",
            Colors.green.shade600,
          ),
          const SizedBox(width: 30),

          // Carte 2: Taux d'absentéisme
          _buildStatCard(
            "4.2%",
            "Taux d'Absentéisme",
            Icons.sick_rounded,
            Colors.red.shade700,
            "-0.8%",
            Colors.green.shade600,
          ),
          const SizedBox(width: 30),

          // Carte 3: Employés en essai/entretiens
          _buildStatCard(
            "12",
            "Candidatures & Période d'essai",
            Icons.person_search_rounded,
            Colors.orange.shade700,
            null,
            null,
          ),
        ],
      ),
    );
  }

  // Structure de la carte KPI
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

  // Section des activités récentes (Activités RH Récentes)
  Widget _buildRecentActivitiesSectionRH(Color textDark, Color cardColor, Color textSecondary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Activités RH Récentes",
          style: TextStyle(
            color: textDark,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        // Carte 1: Nouvelle recrue
        _buildActivityCard(
          "Nouvelle Recrue Ajoutée",
          "Ahmed Cherif - A rejoint aujourd'hui!",
          Icons.person_add_alt_1_rounded,
          Colors.green.shade600,
          cardColor,
          textSecondary,
        ),
        const SizedBox(height: 15),
        // Carte 2: Fin de période d'essai
        _buildActivityCard(
          "Fin de Période d'Essai",
          "Fatima Zohra - Nécessite une révision de contrat",
          Icons.fact_check_rounded,
          Colors.indigo.shade600,
          cardColor,
          textSecondary,
        ),
        const SizedBox(height: 15),
        // Carte 3: Congé en attente
        _buildActivityCard(
          "Demande de Congé en Attente",
          "Yassine Belkacem - Congé annuel de 10 jours",
          Icons.calendar_today_rounded,
          Colors.orange.shade600,
          cardColor,
          textSecondary,
        ),
      ],
    );
  }

  // Structure de la carte d'activité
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
}