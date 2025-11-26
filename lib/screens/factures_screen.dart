import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart'; // 💡 Importation de la librairie de graphiques
// ⚠️ Le chemin que vous utilisez actuellement, nous supposerons donc que le fichier est ici:
import '../modals/new_facture_screen.dart';

// Écran du tableau de bord des factures
class FacturesScreen extends StatelessWidget {
  const FacturesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 800) {
          return _buildDesktopLayout(context);
        } else {
          return _buildMobileLayout();
        }
      },
    );
  }

  // ===================================================================
  // 💻 Conception de l'écran large (Desktop Layout)
  // ===================================================================

  Widget _buildDesktopLayout(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Couleur de fond claire
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section gauche : Filtres de recherche de factures
          _buildFiltersPanel(),

          // Section droite : Contenu principal
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _buildHeaderWithActionButton(context), // 🌟 Inclut le bouton de retour
                    const SizedBox(height: 24),

                    // 1. Cartes de résumé statistique
                    _buildStatCards(),

                    const SizedBox(height: 30),

                    // 2. Section des graphiques avancés
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 2,
                          child: _buildMonthlyInvoiceChartCard(), // Graphique linéaire
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 1,
                          child: _buildStatusPieChartCard(), // Graphique circulaire
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      'Liste des factures récentes',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A202C)),
                    ),
                    const SizedBox(height: 16),

                    // 3. Tableau des factures
                    _buildFacturesTable(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===================================================================
  // ⚙️ Fonctions d'aide pour l'analyse graphique
  // ===================================================================

  // --- Graphique linéaire (Line Chart) pour suivre les factures mensuelles ---
  Widget _buildMonthlyInvoiceChartCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Évolution du total des factures émises (derniers 6 mois)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A202C)),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 250,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          const months = ['Janv', 'Fév', 'Mars', 'Avril', 'Mai', 'Juin'];
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(months[value.toInt() % months.length], style: const TextStyle(fontSize: 12)),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: defaultGetTitles,
                      ),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border.all(color: const Color(0xff37434d), width: 1),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: const [
                        FlSpot(0, 1000),
                        FlSpot(1, 1500),
                        FlSpot(2, 1200),
                        FlSpot(3, 1800),
                        FlSpot(4, 1600),
                        FlSpot(5, 2200),
                      ],
                      isCurved: true,
                      color: Colors.brown.shade400,
                      barWidth: 4,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.brown.shade100.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Fonction d'aide pour LineChart
  static Widget defaultGetTitles(double value, TitleMeta meta) {
    if (value % 500 == 0 && value != 0) {
      return Text('${value.toInt()}', style: const TextStyle(fontSize: 10));
    }
    return Container();
  }


  // --- Graphique circulaire (Pie Chart) pour les statuts de factures ---
  Widget _buildStatusPieChartCard() {
    // Données fictives pour l'état des factures
    final data = [
      {'status': 'Payée', 'value': 80.0, 'color': Colors.green.shade500},
      {'status': 'En Attente', 'value': 15.0, 'color': Colors.blue.shade500},
      {'status': 'En Retard', 'value': 5.0, 'color': Colors.red.shade500},
    ];

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Distribution de l\'état des factures (%)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A202C)),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: data.map((item) {
                    final double value = item['value'] as double;
                    return PieChartSectionData(
                      color: item['color'] as Color,
                      value: value,
                      title: '${value.toInt()}%',
                      radius: 60,
                      titleStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 10),
            // Légende des couleurs (Legend)
            ...data.map((item) => _buildLegendItem(item['status'] as String, item['color'] as Color)),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }


  // ===================================================================
  // Fonctions restantes
  // ===================================================================

  // --- En-tête et bouton d'action ---
  Widget _buildHeaderWithActionButton(BuildContext context) {
    const Color primaryColor = Color(0xFF8B4513); // Couleur marron forte (Factures)

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          children: [
            // 👈👈 Bouton de retour à l'écran précédent (Tableau de bord)
            IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1A202C)),
              onPressed: () {
                // Utilisation de Navigator.pop pour revenir à l'écran précédent
                Navigator.pop(context);
              },
            ),
            const SizedBox(width: 8),
            const Text(
              "Tableau de bord des factures",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A202C)),
            ),
          ],
        ),

        // Bouton "Créer une nouvelle facture"
        ElevatedButton.icon(
          onPressed: () {
            // 🛑🛑🛑 C'est la modification demandée : utiliser Navigator.push 🛑🛑🛑
            Navigator.push(
              context,
              MaterialPageRoute(
                // 💡 NewFactureScreen est le nom de la classe que vous avez créée
                builder: (context) => const NewFactureScreen(),
              ),
            );
          },
          icon: const Icon(Icons.add_shopping_cart_outlined, color: Colors.white, size: 20),
          label: const Text(
            "Créer une nouvelle facture",
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: 8,
          ),
        ),
      ],
    );
  }

  // --- Cartes de résumé statistique ---
  Widget _buildStatCards() {
    return const Row(
      children: [
        _StatCard(title: "Total des factures", value: "1,250", icon: Icons.receipt_long, color: Color(0xFF8B4513)),
        SizedBox(width: 16),
        _StatCard(title: "Montant dû", value: "\$7,500", icon: Icons.payment, color: Colors.redAccent),
        SizedBox(width: 16),
        _StatCard(title: "Factures Payées", value: "1,190", icon: Icons.check_circle_outline, color: Colors.green),
        SizedBox(width: 16),
        _StatCard(title: "Factures en Retard", value: "15", icon: Icons.warning_amber_outlined, color: Colors.orange),
      ],
    );
  }

  // --- Panneau de filtres latéral ---
  Widget _buildFiltersPanel() {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Filtres de recherche de factures",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF8B4513)),
          ),
          const Divider(height: 20),
          // Champ de recherche par numéro de facture
          const TextField(
            decoration: InputDecoration(
              labelText: "Numéro de facture",
              prefixIcon: Icon(Icons.numbers, size: 20),
              border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
              isDense: true,
            ),
          ),
          const SizedBox(height: 15),
          // Liste déroulante pour l'état de paiement
          DropdownButtonFormField<String>(
            decoration: InputDecoration(
              labelText: "État du paiement",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              isDense: true,
            ),
            value: 'All',
            items: const [
              DropdownMenuItem(value: 'All', child: Text('Tout')),
              DropdownMenuItem(value: 'Paid', child: Text('Payée')),
              DropdownMenuItem(value: 'Pending', child: Text('En Attente')),
              DropdownMenuItem(value: 'Overdue', child: Text('En Retard')),
            ],
            onChanged: (value) {},
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              // TODO: Logique d'application du filtre
            },
            icon: const Icon(Icons.filter_alt),
            label: const Text("Appliquer le filtre"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8B4513),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 40),
            ),
          ),
        ],
      ),
    );
  }

  // --- Tableau des factures ---
  Widget _buildFacturesTable() {
    // Données fictives pour le tableau
    final List<Map<String, dynamic>> facturesData = [
      {"id": "F001250", "client": "Mohamed Ali", "date": "2025-10-30", "amount": 550.00, "status": "Payée"},
      {"id": "F001249", "client": "Laila Murad", "date": "2025-10-28", "amount": 1200.50, "status": "En Attente"},
      {"id": "F001248", "client": "Ahmed Ben Youssef", "date": "2025-10-25", "amount": 150.00, "status": "En Retard"},
      {"id": "F001247", "client": "Fatima Zahra", "date": "2025-10-20", "amount": 340.75, "status": "Payée"},
      {"id": "F001246", "client": "Omar Farouk", "date": "2025-10-15", "amount": 99.99, "status": "Payée"},
    ];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: MaterialStateProperty.resolveWith((states) => Colors.grey.shade100),
          columnSpacing: 40,
          columns: const [
            DataColumn(label: Text('N° Facture', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Client', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Montant (\$)', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
            DataColumn(label: Text('État du paiement', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
          ],
          rows: facturesData.map((facture) {
            Color statusColor;
            switch (facture['status']) {
              case 'Payée':
                statusColor = Colors.green;
                break;
              case 'En Attente':
                statusColor = Colors.blue;
                break;
              case 'En Retard':
                statusColor = Colors.red;
                break;
              default:
                statusColor = Colors.grey;
            }

            return DataRow(cells: [
              DataCell(Text(facture['id'] as String)),
              DataCell(Text(facture['client'] as String)),
              DataCell(Text(facture['date'] as String)),
              DataCell(Text((facture['amount'] as double).toStringAsFixed(2), textAlign: TextAlign.end)),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    facture['status'] as String,
                    style: TextStyle(color: statusColor, fontSize: 12),
                  ),
                ),
              ),
              DataCell(
                Row(
                  children: [
                    IconButton(icon: const Icon(Icons.visibility, size: 20, color: Colors.blue), onPressed: () {}),
                    IconButton(icon: const Icon(Icons.print, size: 20, color: Color(0xFF8B4513)), onPressed: () {}),
                  ],
                ),
              ),
            ]);
          }).toList(),
        ),
      ),
    );
  }

  // --- Mise en page mobile (Mobile Layout) ---
  Widget _buildMobileLayout() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24.0),
        child: Text(
          "Écran des factures - Pour une meilleure visualisation, veuillez utiliser un navigateur avec une plus grande largeur d'affichage.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      ),
    );
  }
}

// Widget d'aide pour la carte de statistiques afin d'organiser le code
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                  Icon(icon, color: color, size: 28),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}