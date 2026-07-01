import 'package:flutter/material.dart';

class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Couleurs utilisées :
    const Color darkBackgroundColor = Color(0xFF1E2130); // Arrière-plan sombre principal
    const Color cardBackgroundColor = Color(0xFF282C3E); // Couleur de fond des cartes/champs
    const Color maintenancePrimaryColor = Color(0xFFDAA520); // Couleur or (doré) distinctive du module

    return Scaffold(
      backgroundColor: darkBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Alignement LTR
          children: [
            // 🆕 Barre de titre, bouton retour et champ de recherche
            Row(
              children: [
                // 1. Bouton Retour
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                  onPressed: () {
                    Navigator.pop(context); // Pour revenir à l'écran du tableau de bord
                  },
                ),
                const SizedBox(width: 15),

                // 2. Titre Principal
                const Text(
                  "Maintenance & Actifs",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(), // Pour pousser le champ de recherche à droite

                // 3. Champ de Recherche (TextField)
                Expanded(
                  flex: 2, // Pour rendre le champ de recherche plus large que le titre
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: cardBackgroundColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: maintenancePrimaryColor.withOpacity(0.5), width: 1),
                    ),
                    child: const TextField(
                      textAlign: TextAlign.left, // Alignement LTR
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Rechercher un actif ou un historique...",
                        hintStyle: TextStyle(color: Colors.white54),
                        border: InputBorder.none,
                        icon: Icon(Icons.search, color: Colors.white70),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 5),
            const Text(
              "Tableau de bord de la gestion des actifs et de la maintenance préventive",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 30),

            // Indicateurs Clés de Performance (KPIs)
            _buildKpiRow(context),
            const SizedBox(height: 30),
            // Section des tâches urgentes
            _buildUrgentTasksSection(context),
            const SizedBox(height: 30),
            // Liens rapides vers la gestion des actifs
            _buildAssetLinksSection(context, maintenancePrimaryColor),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Construction des Indicateurs Clés de Performance (KPIs)
  // -------------------------------------------------------------------------

  Widget _buildKpiRow(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: _KpiCard(
            title: "Requêtes en attente",
            value: "12",
            icon: Icons.pending_actions,
            color: Color(0xFFD32F2F), // Rouge
            subtitle: "+3 depuis la semaine dernière",
          ),
        ),
        Expanded(
          child: _KpiCard(
            title: "Actifs hors service",
            value: "4",
            icon: Icons.error_outline,
            color: Color(0xFFFBC02D), // Jaune
            subtitle: "Machine d'emballage #3 arrêtée",
          ),
        ),
        Expanded(
          child: _KpiCard(
            title: "Maintenance planifiée",
            value: "25",
            icon: Icons.calendar_month,
            color: Color(0xFF1976D2), // Bleu
            subtitle: "5 tâches cette semaine",
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Construction de la section des Tâches Urgentes (DataTable)
  // -------------------------------------------------------------------------

  Widget _buildUrgentTasksSection(BuildContext context) {
    const Color cardBackgroundColor = Color(0xFF282C3E);
    const Color urgentColor = Color(0xFFD32F2F);
    const Color highColor = Color(0xFFFBC02D);
    const Color mediumColor = Color(0xFF1976D2);

    // Données des tâches détaillées
    final List<Map<String, dynamic>> tasks = [
      {
        'asset': "M. Emballage #3",
        'issue': "Arrêt soudain de la ligne",
        'priority': "Très Élevée",
        'assignee': "Ahmed",
        'date': "2025-11-05",
        'dept': "Production",
        'color': urgentColor
      },
      {
        'asset': "Chariot Élévateur",
        'issue': "Dysfonctionnement du système de freinage",
        'priority': "Élevée",
        'assignee': "Khaled",
        'date': "2025-11-06",
        'dept': "Logistique",
        'color': highColor
      },
      {
        'asset': "Convoyeur #1",
        'issue': "Vibration anormale/chronique",
        'priority': "Moyenne",
        'assignee': "Équipe Maintenance",
        'date': "2025-11-04",
        'dept': "Entrepôt",
        'color': mediumColor
      },
    ];

    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: cardBackgroundColor,
        borderRadius: BorderRadius.circular(15.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Priorités de Maintenance Urgente",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(color: Colors.white12, height: 25),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 25,
              dataRowColor: MaterialStateProperty.resolveWith<Color?>((Set<MaterialState> states) {
                return cardBackgroundColor;
              }),
              headingRowColor: MaterialStateProperty.resolveWith<Color?>((Set<MaterialState> states) {
                return Colors.white12;
              }),
              columns: const [
                DataColumn(label: Text('Actif', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Nature du Problème', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Département', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Date de Signalement', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Priorité', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Assigné à', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              ],
              rows: tasks.map((task) => DataRow(
                  cells: [
                    DataCell(Text(task['asset'], style: const TextStyle(color: Colors.white))),
                    DataCell(Text(task['issue'], style: const TextStyle(color: Colors.white70))),
                    DataCell(Text(task['dept'], style: const TextStyle(color: Colors.white))),
                    DataCell(Text(task['date'], style: const TextStyle(color: Colors.white70))),
                    DataCell(_buildPriorityTag(task['priority'], task['color'])),
                    DataCell(Text(task['assignee'], style: const TextStyle(color: Colors.white))),
                  ]
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityTag(String priority, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
          priority,
          style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12
          )
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Construction des Liens de Gestion des Actifs (Liens rapides)
  // -------------------------------------------------------------------------

  Widget _buildAssetLinksSection(BuildContext context, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildModuleLink(
          context,
          title: "Registre Complet des Actifs",
          icon: Icons.inventory_2,
          color: color,
        ),
        _buildModuleLink(
          context,
          title: "Inventaire des Pièces Détachées",
          icon: Icons.handyman,
          color: color,
        ),
        _buildModuleLink(
          context,
          title: "Calendriers de Maintenance Préventive",
          icon: Icons.schedule,
          color: color,
        ),
        _buildModuleLink(
          context,
          title: "Historique des Interventions",
          icon: Icons.history,
          color: color,
        ),
      ],
    );
  }

  Widget _buildModuleLink(BuildContext context, {required String title, required IconData icon, required Color color}) {
    const Color cardBackgroundColor = Color(0xFF282C3E);
    return Expanded(
      child: InkWell(
        onTap: () {
          // TODO: Lier ces boutons aux pages internes correspondantes
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8.0),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardBackgroundColor,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: color.withOpacity(0.5), width: 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------------
// Classe d'aide pour les cartes KPI (KpiCard)
// -------------------------------------------------------------------------

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String subtitle;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: const Color(0xFF282C3E), // Couleur de fond de la carte
        borderRadius: BorderRadius.circular(15.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // Alignement LTR
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 30, color: color),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: TextStyle(color: color, fontSize: 12),
          ),
        ],
      ),
    );
  }
}