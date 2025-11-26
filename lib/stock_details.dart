import 'package:flutter/material.dart';

class StockDetailsPage extends StatelessWidget {
  const StockDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF2C3E50)),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            "Détails du Produit",
            style: TextStyle(
              color: Color(0xFF2C3E50),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_rounded, color: Color(0xFFFF9800)),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.delete_rounded, color: Color(0xFFF44336)),
              onPressed: () {},
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Container(
              color: Colors.white,
              child: const TabBar(
                labelColor: Color(0xFFFF9800),
                unselectedLabelColor: Color(0xFF95A5A6),
                indicatorColor: Color(0xFFFF9800),
                indicatorWeight: 3,
                tabs: [
                  Tab(icon: Icon(Icons.info_rounded), text: "Infos"),
                  Tab(icon: Icon(Icons.history_rounded), text: "Mouvements"),
                  Tab(icon: Icon(Icons.bar_chart_rounded), text: "Stats"),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _buildInfoTab(),
            _buildMouvementsTab(),
            _buildStatsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF9800), Color(0xFFF57C00)],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF9800).withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Column(
              children: [
                Icon(Icons.inventory_2_rounded, size: 80, color: Colors.white),
                SizedBox(height: 16),
                Text(
                  "Pompe à eau électrique",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  "PME-2024-001",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          _buildInfoCard(
            Icons.category_rounded,
            "Catégorie",
            "Équipement hydraulique",
            const Color(0xFF2196F3),
          ),
          _buildInfoCard(
            Icons.inventory_rounded,
            "Quantité en stock",
            "120 unités",
            const Color(0xFF4CAF50),
          ),
          _buildInfoCard(
            Icons.attach_money_rounded,
            "Prix unitaire",
            "3,500 DA",
            const Color(0xFF9C27B0),
          ),
          _buildInfoCard(
            Icons.business_rounded,
            "Fournisseur",
            "HydroTech Algeria",
            const Color(0xFF00BCD4),
          ),
          _buildInfoCard(
            Icons.location_on_rounded,
            "Emplacement",
            "Entrepôt A - Rangée 3",
            const Color(0xFFFF5722),
          ),
          _buildInfoCard(
            Icons.calendar_today_rounded,
            "Date d'ajout",
            "15 Janvier 2025",
            const Color(0xFF607D8B),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF2C3E50),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMouvementsTab() {
    final List<Map<String, dynamic>> mouvements = [
      {
        "type": "Entrée",
        "qte": "+50",
        "date": "20 Jan 2025",
        "time": "14:30",
        "icon": Icons.arrow_downward_rounded,
        "color": const Color(0xFF4CAF50)
      },
      {
        "type": "Sortie",
        "qte": "-30",
        "date": "18 Jan 2025",
        "time": "10:15",
        "icon": Icons.arrow_upward_rounded,
        "color": const Color(0xFFF44336)
      },
      {
        "type": "Entrée",
        "qte": "+100",
        "date": "15 Jan 2025",
        "time": "09:00",
        "icon": Icons.arrow_downward_rounded,
        "color": const Color(0xFF4CAF50)
      },
      {
        "type": "Ajustement",
        "qte": "-5",
        "date": "10 Jan 2025",
        "time": "16:45",
        "icon": Icons.edit_rounded,
        "color": const Color(0xFFFF9800)
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: mouvements.length,
      itemBuilder: (context, index) {
        final m = mouvements[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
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
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      (m['color'] as Color).withOpacity(0.8),
                      m['color'] as Color,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  m['icon'] as IconData,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m['type'] as String,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.calendar_today_rounded, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          m['date'] as String,
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.access_time_rounded, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          m['time'] as String,
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: (m['color'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  m['qte'] as String,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: m['color'] as Color,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF9C27B0), Color(0xFF7B1FA2)],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF9C27B0).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(Icons.bar_chart_rounded, size: 80, color: Colors.white),
            ),
            const SizedBox(height: 30),
            const Text(
              "Statistiques Détaillées",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Graphiques et analyses à venir",
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}