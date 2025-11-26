import 'package:flutter/material.dart';

// 1. Nom de la classe pour refléter la fonction de rapports stratégiques
class StrategicReportingScreen extends StatefulWidget {
  const StrategicReportingScreen({super.key});

  @override
  State<StrategicReportingScreen> createState() => _StrategicReportingScreenState();
}

class _StrategicReportingScreenState extends State<StrategicReportingScreen> {
  int _selectedIndex = 0;

  // 2. Liste des éléments de la barre latérale pour l'unité de rapports
  final List<Map<String, dynamic>> _sidebarItems = [
    {"title": "DASHBOARD", "icon": Icons.speed_rounded},
    {"title": "ANALYSE DES KPI's", "icon": Icons.analytics_rounded},
    {"title": "TABLEAUX DE BORD", "icon": Icons.grid_view_rounded},
    {"title": "RAPPORTS PERSONNALISÉS", "icon": Icons.bar_chart_rounded},
    {"title": "PRÉVISIONS", "icon": Icons.trending_up_rounded},
    {"title": "ARCHIVES & HISTORIQUE", "icon": Icons.history_rounded},
    {"title": "PARAMÈTRES", "icon": Icons.settings_rounded},
  ];

  // Couleurs (le même style sombre est conservé)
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
          // Barre latérale (Largeur 300)
          _buildSidebar(darkBackgroundColor, primaryColor, secondaryColor),

          // Contenu principal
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
                      if (_selectedIndex == 0)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTitleSection(textDark, textSecondary),
                            const SizedBox(height: 30),
                            _buildKPICardsStrategic(), // KPIs Stratégiques
                            const SizedBox(height: 50),
                            _buildChartAndSummarySection(textDark, cardColor, textSecondary), // Graphiques et tableaux
                          ],
                        )
                      else
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(50.0),
                            child: Text(
                              "La page ${_sidebarItems[_selectedIndex]['title']} est en construction...",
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
// Fonctions du tableau de bord dédiées au Reporting
// --------------------------------------------------

  Widget _buildHeader(Color textDark) {
    return Row(
      children: [
        // Activation du bouton de retour
        InkWell(
          onTap: () => Navigator.pop(context),
          child: const Padding(
            padding: EdgeInsets.all(4.0),
            child: Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2C3E50), size: 20),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          "Reporting Stratégique",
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
          "Tableau de Bord Exécutif",
          style: TextStyle(
            color: textDark,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Cartes de statistiques (KPIs) - KPIs Stratégiques et agrégés
  Widget _buildKPICardsStrategic() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // KPI 1: Taux de Marge Brute (High-Level Finance)
          _buildStatCard(
            "25.4%",
            "Taux de Marge Brute Global",
            Icons.money_off_csred_rounded, // Icône financière
            const Color(0xFF27AE60), // Vert
            "+1.2%",
            Colors.green.shade600,
          ),
          const SizedBox(width: 30),

          // KPI 2: Taux de Rotation des Stocks (High-Level Stock)
          _buildStatCard(
            "5.2",
            "Rotation de Stock (x/an)",
            Icons.swap_horiz_rounded, // Icône de mouvement
            Colors.blue.shade700,
            "-0.4", // Légère baisse
            Colors.red.shade600,
          ),
          const SizedBox(width: 30),

          // KPI 3: Satisfaction Client (High-Level Commercial)
          _buildStatCard(
            "89%",
            "Satisfaction Client (T3)",
            Icons.mood_rounded, // Icône de bonheur
            Colors.orange.shade700,
            null,
            null,
          ),
        ],
      ),
    );
  }

  // Section des graphiques et des résumés (Section la plus importante)
  Widget _buildChartAndSummarySection(Color textDark, Color cardColor, Color textSecondary) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Partie Gauche : Graphique des revenus
        Expanded(
          flex: 2,
          child: _buildChartCard(
            "Évolution des Revenus (Annuel)",
            cardColor,
            // 💡 Note : Une bibliothèque de graphiques comme fl_chart ou syncfusion_flutter_charts devrait être intégrée ici
            Text("Graphique montrant les revenus vs dépenses", style: TextStyle(color: textSecondary)),
          ),
        ),
        const SizedBox(width: 30),

        // Partie Droite : Tableau récapitulatif des KPIs
        Expanded(
          flex: 1,
          child: _buildKPISummaryTable(textDark, cardColor),
        ),
      ],
    );
  }

  // Structure de la carte de graphique
  Widget _buildChartCard(String title, Color cardColor, Widget chartWidget) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey.shade900),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 300, // Hauteur fixe pour le graphique
            child: Center(child: chartWidget),
          )
        ],
      ),
    );
  }

  // Tableau récapitulatif des KPIs
  Widget _buildKPISummaryTable(Color textDark, Color cardColor) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Synthèse des 4 indicateurs clés",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey.shade900),
          ),
          const SizedBox(height: 20),

          // Tableau simple pour l'affichage des données
          _buildSummaryRow("Marge Brute", "25.4%", Colors.green),
          _buildSummaryRow("Taux de R.S.", "5.2x", Colors.red),
          _buildSummaryRow("Sat. Client", "89%", Colors.blue),
          _buildSummaryRow("Rés. Anomalie", "3.5 jours", Colors.orange),
        ],
      ),
    );
  }

  // Ligne dans le tableau récapitulatif
  Widget _buildSummaryRow(String title, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontSize: 16, color: Colors.grey.shade700)),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: valueColor)),
        ],
      ),
    );
  }

// --------------------------------------------------
// Fonctions d'aide structurelles
// --------------------------------------------------

  // Structure de la carte KPI
  Widget _buildStatCard(String value, String title, IconData icon, Color iconColor, String? changeText, Color? changeColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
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
                    style: TextStyle(color: changeColor, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              value,
              style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold, color: Colors.grey.shade900),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  // Barre latérale (Sidebar) - Correction de la largeur à 300
  Widget _buildSidebar(Color backgroundColor, Color selectedColor, Color textColor) {
    return Container(
      width: 300, // Valeur fixe pour la barre latérale
      color: backgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 40, left: 20, bottom: 30),
            child: Text("SMARTSTOCK", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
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
        borderRadius: const BorderRadius.only(topRight: Radius.circular(20), bottomRight: Radius.circular(20)),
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
                // Solution pour éviter le dépassement de texte
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(color: itemTextColor, fontSize: 16, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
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