import 'package:flutter/material.dart';

class PersonnelAdministrationScreen extends StatelessWidget {
  const PersonnelAdministrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Couleurs adoptées du tableau de bord principal (fond sombre)
    const Color darkBackgroundColor = Color(0xFF1B263B);
    const Color mainCardColor = Colors.white; // Cartes claires
    const Color accentColor = Color(0xFF3A86FF); // Couleur d'accentuation bleue (similaire au Dashboard)
    const Color secondaryTextColor = Color(0xFFB0C4DE); // Couleur de texte secondaire pour les fonds sombres

    return Scaffold(
      backgroundColor: darkBackgroundColor,

      // Barre d'application au design simple et moderne
      appBar: AppBar(
        backgroundColor: darkBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70),
          onPressed: () => Navigator.of(context).pop(), // Pour revenir à l'écran RH
        ),
        title: const Text(
          "Administration du Personnel et Dossiers",
          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre Principal
            const Text(
              "Vue d'ensemble de la gestion des employés",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 5),
            Text(
              "Suivi et gestion de toutes les tâches liées aux dossiers, contrats et présence des employés.",
              style: TextStyle(fontSize: 15, color: secondaryTextColor),
            ),
            const SizedBox(height: 30),

            // 1. Section des Statistiques (KPIs) - Design de cartes claires
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatCard("Total Employés", "125", "+10 nouveaux cette année", Icons.people_alt_rounded, accentColor, mainCardColor),
                const SizedBox(width: 20),
                _buildStatCard("Contrats à Expiration", "5", "Échéance dans les 60 jours", Icons.date_range_rounded, Colors.orange, mainCardColor),
                const SizedBox(width: 20),
                _buildStatCard("Taux d'Absentéisme", "3.2%", "-0.5% par rapport au mois dernier", Icons.trending_down_rounded, Colors.red, mainCardColor),
              ],
            ),
            const SizedBox(height: 40),

            // 2. Section des Actions Rapides (Quick Actions / Sous-tâches)
            const Text(
              "Tâches et Actions Principales",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 20),

            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 25,
                mainAxisSpacing: 25,
                childAspectRatio: 3 / 1, // Cartes larges
              ),
              children: [
                _buildQuickActionTile("Ajouter un Nouvel Employé", "Gérer les fiches d'employés (CRUD)", Icons.person_add_alt_1_rounded, Colors.green),
                _buildQuickActionTile("Gestion des Contrats", "Suivi des dates de début, fin et renouvellement", Icons.folder_shared_rounded, Colors.blue),
                _buildQuickActionTile("Absences et Congés", "Visualiser les soldes de congés et les approbations", Icons.calendar_today_rounded, Colors.orange),
                _buildQuickActionTile("Revue des Présences", "Registres de pointage et heures supplémentaires", Icons.access_time_filled, Colors.indigo),
                _buildQuickActionTile("Archive Électronique", "Télécharger et classer les documents des employés", Icons.archive_rounded, Colors.purple),
                _buildQuickActionTile("Rapports KPI", "Indicateurs de performance administrative", Icons.insights_rounded, Colors.cyan),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // Fonctions d'aide à la construction des éléments
  // --------------------------------------------------

  // Carte de Statistiques (Similaire au design du Dashboard Stock)
  Widget _buildStatCard(String title, String value, String subtitle, IconData icon, Color iconColor, Color cardColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        height: 150,
        decoration: BoxDecoration(
            color: cardColor, // Fond blanc/clair
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                Icon(icon, color: iconColor, size: 28),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.grey.shade900),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: iconColor.withOpacity(0.8), fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  // Carte d'Action Rapide (pour couvrir les 6 tâches)
  Widget _buildQuickActionTile(String title, String subtitle, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: const Color(0xFF283A59), // Carte sombre adaptée au fond
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))]
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade300),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Colors.white54),
        ],
      ),
    );
  }
}