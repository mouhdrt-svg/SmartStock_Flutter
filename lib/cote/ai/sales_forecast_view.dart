import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class SalesForecastView extends StatelessWidget {
  const SalesForecastView({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // القسم الأيسر: الرسم البياني الكبير
        Expanded(
          flex: 2,
          child: Column(
            children: [
              _buildSalesForecastChartCard(),
              const SizedBox(height: 25),
              _buildTopProductsCard(),
            ],
          ),
        ),
        const SizedBox(width: 25),
        // القسم الأيمن: البطاقات الجانبية
        Expanded(
          flex: 1,
          child: Column(
            children: [
              _buildPredictionCard(
                title: "Revenus Prévus (30j)",
                value: "25.4M DA",
                trend: "+15% via IA",
                icon: Icons.ssid_chart,
                color: Colors.blue.shade600,
              ),
              const SizedBox(height: 20),
              _buildPredictionCard(
                title: "Objectif de Ventes",
                value: "750 Unités",
                trend: "65% de l'objectif atteint",
                icon: Icons.assessment_outlined,
                color: Colors.green.shade600,
              ),
              const SizedBox(height: 20),
              _buildAITrendsCard("Stratégies de Vente Suggérées"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSalesForecastChartCard() {
    return Container(
      padding: const EdgeInsets.all(25),
      height: 400,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Prévision des Ventes (Intelligence Artificielle)",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 30),
          Expanded(
            child: LineChart(
              LineChartData(
                minX: 0, maxX: 11, minY: 0, maxY: 6,
                gridData: const FlGridData(show: false),
                titlesData: _buildChartTitles(),
                borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey.shade200, width: 1)),
                lineBarsData: [
                  // البيانات الحقيقية (الخط الأزرق)
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 3), FlSpot(1, 4), FlSpot(2, 3.5), FlSpot(3, 5), FlSpot(4, 4),
                      FlSpot(5, 5.2), FlSpot(6, 4.5), FlSpot(7, 4.8), FlSpot(8, 5.5), FlSpot(9, 4.9)
                    ],
                    isCurved: true,
                    color: Colors.blue.shade700,
                    barWidth: 4,
                    dotData: const FlDotData(show: false),
                  ),
                  // بيانات التوقع (الخط البرتقالي المقطع)
                  LineChartBarData(
                    spots: const [
                      FlSpot(9, 4.9), FlSpot(10, 5.8), FlSpot(11, 5.2)
                    ],
                    isCurved: true,
                    color: Colors.deepOrange.shade400,
                    barWidth: 4,
                    dashArray: [10, 5],
                    dotData: const FlDotData(show: true),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem(Colors.blue.shade700, "Ventes Réelles"),
              const SizedBox(width: 30),
              _buildLegendItem(Colors.deepOrange.shade400, "Prévision IA"),
            ],
          )
        ],
      ),
    );
  }

  FlTitlesData _buildChartTitles() {
    return FlTitlesData(
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 40,
          getTitlesWidget: (value, meta) => Text('${value.toInt()}K', style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (value, meta) {
            if (value == 0) return const Text('J-30', style: TextStyle(color: Colors.grey, fontSize: 12));
            if (value == 9) return const Text('Aujourd\'hui', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold));
            if (value == 11) return const Text('M+1', style: TextStyle(color: Colors.grey, fontSize: 12));
            return const Text('');
          },
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      children: [
        Container(width: 15, height: 4, color: color),
        const SizedBox(width: 10),
        Text(text, style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildTopProductsCard() {
    return Container(
      padding: const EdgeInsets.all(25),
      height: 350,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Top Produits Prévus (Prochain Mois)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Expanded(
            child: ListView(
              children: [
                _buildProductTile("Huile de Table 5L", "1", "95% probabilité"),
                _buildProductTile("Semoule Extra 10kg", "2", "88% probabilité"),
                _buildProductTile("Pâtes Spaghettis", "3", "82% probabilité"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductTile(String name, String rank, String prob) {
    return ListTile(
      leading: CircleAvatar(backgroundColor: Colors.blue.shade50, child: Text(rank)),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(prob),
      trailing: const Icon(Icons.trending_up, color: Colors.green),
    );
  }

  Widget _buildPredictionCard({required String title, required String value, required String trend, required IconData icon, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: color.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Icon(icon, color: color, size: 35),
          const SizedBox(height: 15),
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
          const SizedBox(height: 10),
          Text(trend, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildAITrendsCard(String title) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _buildRecommendationItem("Lancer une promotion", "Sur les produits de saison", Colors.green),
          _buildRecommendationItem("Ajuster les prix", "Selon la demande prévue", Colors.orange),
          _buildRecommendationItem("Optimiser le stock", "Éviter les ruptures", Colors.blue),
        ],
      ),
    );
  }

  Widget _buildRecommendationItem(String action, String desc, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(action, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(desc, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          const SizedBox(width: 15),
          Icon(Icons.lightbulb_outline, color: color, size: 24),
        ],
      ),
    );
  }
}