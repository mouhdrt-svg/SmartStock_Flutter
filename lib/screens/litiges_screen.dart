// lib/screens/litiges_screen.dart

import 'package:flutter/material.dart';

class LitigesScreen extends StatelessWidget {
  const LitigesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Les couleurs utilisées :
    const Color darkBackgroundColor = Color(0xFF1E2130);
    const Color cardBackgroundColor = Color(0xFF282C3E);
    // Couleur principale du module Litiges (Rouge d'alerte fort)
    const Color litigesPrimaryColor = Color(0xFFD32F2F);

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

                // 2. Titre Principal
                const Text(
                  "Litiges et Affaires", // "Litiges et Affaires" au lieu de "النزاعات والقضايا"
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),

                // 3. Champ de Recherche
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: cardBackgroundColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: litigesPrimaryColor.withOpacity(0.5), width: 1),
                    ),
                    child: const TextField(
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Rechercher un dossier ou une partie adverse...", // Traduction du hintText
                        hintStyle: TextStyle(color: Colors.white54, fontFamily: 'Cairo'),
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
              "Tableau de bord pour la gestion des litiges et des risques légaux et financiers", // Traduction
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 30),

            // --- 1. Indicateurs Clés (KPIs) ---
            _buildKpiRow(context),

            const SizedBox(height: 30),

            // --- 2. Liste des Affaires Critiques ---
            _buildCriticalCasesSection(context),

            const SizedBox(height: 30),

            // --- 3. Liens d'Actions Rapides ---
            _buildQuickActionsSection(context, litigesPrimaryColor),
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
        // Affaires Actives
        Expanded(
          child: _KpiCard(
            title: "Affaires Actives Actuellement", // Traduction
            value: "9",
            icon: Icons.gavel,
            color: Color(0xFFD32F2F), // Rouge
            subtitle: "3 devant les tribunaux", // Traduction
          ),
        ),
        // Exposition Financière Totale
        Expanded(
          child: _KpiCard(
            title: "Exposition Financière Totale", // Traduction
            value: "\$125K",
            icon: Icons.money_off,
            color: Color(0xFFFF5722), // Orange foncé
            subtitle: "Estimation la plus élevée de perte", // Traduction
          ),
        ),
        // Actions Urgentes
        Expanded(
          child: _KpiCard(
            title: "Actions Urgentes (7 jours)", // Traduction
            value: "3",
            icon: Icons.warning,
            color: Color(0xFFFBC02D), // Jaune
            subtitle: "Échéances de dépôt de dossiers", // Traduction
          ),
        ),
        // Affaires Clôturées avec Succès
        Expanded(
          child: _KpiCard(
            title: "Affaires Clôturées avec Succès", // Traduction
            value: "42",
            icon: Icons.check_circle,
            color: Color(0xFF4CAF50), // Vert
            subtitle: "Durant l'exercice fiscal", // Traduction
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Construction de la section des Affaires Critiques (DataTable)
  // -------------------------------------------------------------------------

  Widget _buildCriticalCasesSection(BuildContext context) {
    const Color cardBackgroundColor = Color(0xFF282C3E);
    const Color highImpactColor = Color(0xFFD32F2F);
    const Color mediumImpactColor = Color(0xFFFBC02D);
    const Color lowImpactColor = Color(0xFF1976D2);

    // Traduction des données factices
    final List<Map<String, dynamic>> cases = [
      {
        'ref': "#LG-2025-015",
        'party': "Al Bayan Logistique S.A.R.L.",
        'type': "Litige Commercial", // نزاع تجاري
        'status': "Devant le Tribunal", // في المحكمة
        'impact': "Très Élevé", // عالي جداً
        'next_date': "2025-11-15",
        'assignee': "Avocat Youssef", // المحامي يوسف
        'color': highImpactColor
      },
      {
        'ref': "#LG-2025-016",
        'party': "Fournisseur (ABC Supply)",
        'type': "Conflit Fournisseur", // خلاف مع مورد
        'status': "En Règlement", // قيد التسوية
        'impact': "Moyen", // متوسط
        'next_date': "2025-11-10",
        'assignee': "Secrétaire Contrats", // أمين قسم العقود
        'color': mediumImpactColor
      },
      {
        'ref': "#LG-2025-017",
        'party': "Employé Khalid",
        'type': "Affaire Sociale", // قضية عمالية
        'status': "Jugement Initial", // حكم أولي
        'impact': "Faible", // منخفض
        'next_date': "2025-11-30",
        'assignee': "Département RH", // قسم الموارد البشرية
        'color': lowImpactColor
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
            "Affaires et Litiges Critiques", // Traduction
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
              // En-têtes de colonnes (Traduction)
              columns: const [
                DataColumn(label: Text('N° Dossier', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Partie Adverse', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Type de Litige', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Statut Légal', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Impact Financier', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Prochaine Procédure', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Responsable', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              ],
              // Lignes de données
              rows: cases.map((file) => DataRow(
                  cells: [
                    DataCell(Text(file['ref'], style: const TextStyle(color: Colors.white))),
                    DataCell(Text(file['party'], style: const TextStyle(color: Colors.white))),
                    DataCell(Text(file['type'], style: const TextStyle(color: Colors.white70))),
                    DataCell(Text(file['status'], style: const TextStyle(color: Colors.white))),
                    DataCell(_buildImpactTag(file['impact'], file['color'])), // Utilisation de la fonction d'aide
                    DataCell(Text(file['next_date'], style: const TextStyle(color: Color(0xFFFBC02D), fontWeight: FontWeight.bold))),
                    DataCell(Text(file['assignee'], style: const TextStyle(color: Colors.white))),
                  ]
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // Fonction d'aide pour afficher l'Impact de manière distinctive
  Widget _buildImpactTag(String text, Color color) {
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
          title: "Ouvrir un Nouveau Dossier de Litige", // Traduction
          icon: Icons.add_box,
          color: color,
        ),
        _buildModuleLink(
          context,
          title: "Dépôt des Documents Légaux", // Traduction
          icon: Icons.folder_open,
          color: color,
        ),
        _buildModuleLink(
          context,
          title: "Rapports de Conformité et Risques", // Traduction
          icon: Icons.policy,
          color: color,
        ),
        _buildModuleLink(
          context,
          title: "Historique des Règlements", // Traduction
          icon: Icons.handshake,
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
          // TODO: Lier ces boutons à leurs pages internes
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