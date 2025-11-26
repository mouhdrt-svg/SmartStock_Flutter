import 'package:flutter/material.dart';

class SAVScreen extends StatelessWidget {
  const SAVScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Couleurs utilisées:
    const Color darkBackgroundColor = Color(0xFF1E2130);
    const Color cardBackgroundColor = Color(0xFF282C3E);
    // Couleur principale de l'unité SAV (Bleu clair/Cyan, symbolisant le service et le calme)
    const Color savPrimaryColor = Color(0xFF00BFFF);

    return Scaffold(
      backgroundColor: darkBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Barre de titre, bouton de retour et champ de recherche ---
            Row(
              children: [
                // 1. Bouton de retour
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(width: 15),

                // 2. Titre principal
                const Text(
                  "Service Après-Vente",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    // fontFamily: 'Cairo', // Supprimé car le Français n'utilise pas la police Cairo
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(), // Pousse le champ de recherche à l'extrême droite

                // 3. Champ de recherche
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: cardBackgroundColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: savPrimaryColor.withOpacity(0.5), width: 1),
                    ),
                    child: const TextField(
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Rechercher un ticket ou un client...",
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
              "Tableau de bord et suivi des plaintes et demandes clients.",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 30),

            // --- 1. Indicateurs Clés de Performance (KPIs) ---
            _buildKpiRow(context),

            const SizedBox(height: 30),

            // --- 2. Liste des Tickets Prioritaires ---
            _buildUrgentTicketsSection(context),

            const SizedBox(height: 30),

            // --- 3. Liens d'Actions Rapides ---
            _buildQuickActionsSection(context, savPrimaryColor),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Construction des Indicateurs Clés (KPIs)
  // -------------------------------------------------------------------------

  Widget _buildKpiRow(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Taux de satisfaction client
        Expanded(
          child: _KpiCard(
            title: "Satisfaction Client (CSAT)",
            value: "92%",
            icon: Icons.sentiment_satisfied_alt,
            color: Color(0xFF4CAF50), // Vert
            subtitle: "Excellent ce mois-ci",
          ),
        ),
        // Tickets ouverts
        Expanded(
          child: _KpiCard(
            title: "Tickets Ouverts",
            value: "34",
            icon: Icons.error_outline,
            color: Color(0xFFD32F2F), // Rouge
            subtitle: "3 tickets en retard",
          ),
        ),
        // Temps moyen de résolution
        Expanded(
          child: _KpiCard(
            title: "Temps Moyen de Résolution",
            value: "2.5 jours",
            icon: Icons.timer,
            color: Color(0xFF1976D2), // Bleu
            subtitle: "Amélioration de 15% par rapport à avant",
          ),
        ),
        // Demandes de retour/échange
        Expanded(
          child: _KpiCard(
            title: "Demandes de Retour",
            value: "7",
            icon: Icons.cached,
            color: Color(0xFFFF9800), // Orange
            subtitle: "En attente d'approbation",
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Construction de la section des Tickets Prioritaires (DataTable)
  // -------------------------------------------------------------------------

  Widget _buildUrgentTicketsSection(BuildContext context) {
    const Color cardBackgroundColor = Color(0xFF282C3E);
    const Color highColor = Color(0xFFD32F2F);
    const Color mediumColor = Color(0xFFFBC02D);
    const Color lowColor = Color(0xFF1976D2);

    final List<Map<String, dynamic>> tickets = [
      {
        'ref': "#SAV-0014",
        'client': "Al-Nour Contracting Co.",
        'issue_type': "Panne technique (produit)",
        'status': "En cours de traitement",
        'priority': "Très Haute",
        'date': "2025-11-06",
        'assignee': "Fatima",
        'color': highColor
      },
      {
        'ref': "#SAV-0015",
        'client': "Mohamed Ali (particulier)",
        'issue_type': "Erreur de facturation",
        'status': "Nouveau",
        'priority': "Moyenne",
        'date': "2025-11-07",
        'assignee': "Service Comptable",
        'color': mediumColor
      },
      {
        'ref': "#SAV-0016",
        'client': "Algérie Commerce",
        'issue_type': "Retard d'expédition",
        'status': "En attente du client",
        'priority': "Basse",
        'date': "2025-11-05",
        'assignee': "Amin",
        'color': lowColor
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
            "Tickets et Plaintes Prioritaires",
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
              // En-têtes de colonnes
              columns: const [
                DataColumn(label: Text('Réf.', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Client', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Type de Problème', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Statut', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Priorité', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Assigné à', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Date du Rapport', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              ],
              // Lignes de données
              rows: tickets.map((ticket) => DataRow(
                  cells: [
                    DataCell(Text(ticket['ref'], style: const TextStyle(color: Colors.white))),
                    DataCell(Text(ticket['client'], style: const TextStyle(color: Colors.white))),
                    DataCell(Text(ticket['issue_type'], style: const TextStyle(color: Colors.white70))),
                    DataCell(Text(ticket['status'], style: const TextStyle(color: Colors.white))),
                    DataCell(_buildPriorityTag(ticket['priority'], ticket['color'])), // Utilisation de la fonction d'aide
                    DataCell(Text(ticket['assignee'], style: const TextStyle(color: Colors.white))),
                    DataCell(Text(ticket['date'], style: const TextStyle(color: Colors.white70))),
                  ]
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // Fonction d'aide pour afficher la priorité (utilisée aussi pour le statut et la priorité)
  Widget _buildPriorityTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
          text,
          style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12
          )
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Construction des Liens d'Actions Rapides (Quick Actions)
  // -------------------------------------------------------------------------

  Widget _buildQuickActionsSection(BuildContext context, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildModuleLink(
          context,
          title: "Ouvrir un Nouveau Ticket",
          icon: Icons.add_circle,
          color: color,
        ),
        _buildModuleLink(
          context,
          title: "Historique Clients et Plaintes",
          icon: Icons.people_alt,
          color: color,
        ),
        _buildModuleLink(
          context,
          title: "Rapports de Performance SAV",
          icon: Icons.bar_chart,
          color: color,
        ),
        _buildModuleLink(
          context,
          title: "Gestion des Retours",
          icon: Icons.local_shipping,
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
          // TODO: Lier ces boutons à leurs pages internes respectives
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
// Classe d'aide pour les cartes d'Indicateurs (KpiCard)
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
        crossAxisAlignment: CrossAxisAlignment.start,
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