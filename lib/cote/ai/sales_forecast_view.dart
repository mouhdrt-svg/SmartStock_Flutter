import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart'; // 💡 استيراد مكتبة الرسوم البيانية

// ========================================================================
// 📈 Vue Prévisions des Ventes (Sales Forecast) - Coder Corrigé et Complet
// ========================================================================

class SalesForecastView extends StatelessWidget {
  const SalesForecastView({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Colonne 1 : Graphique principal de prévision
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ✅ استخدام الرسم البياني الحقيقي
              _buildSalesForecastChartCard(),

              const SizedBox(height: 20),
              // Cartes pour le TOP 5 des produits
              _buildTopProductsCard(),
            ],
          ),
        ),

        const SizedBox(width: 20),

        // Colonne 2 : Indicateurs clés (KPIs)
        Expanded(
          flex: 1,
          child: Column(
            children: [
              _buildPredictionCard(
                title: "Revenus Prévus (30 jours)",
                value: "25,750 DA",
                trend: "+15% par rapport à la prévision précédente",
                icon: Icons.ssid_chart,
                color: Colors.blue.shade600,
              ),
              const SizedBox(height: 15),
              _buildPredictionCard(
                title: "Objectif du Mois Restant",
                value: "750 Unités",
                trend: "65% de l'objectif total atteint",
                icon: Icons.assessment_outlined,
                color: Colors.green.shade600,
              ),
              const SizedBox(height: 15),
              _buildAITrendsCard("Stratégies de Vente Suggérées"),
            ],
          ),
        ),
      ],
    );
  }

  // ----------------------------------------------------------------------
  // 📊 MÉTRODE D'AFFICHAGE DU GRAPHIQUE
  // ----------------------------------------------------------------------

  Widget _buildSalesForecastChartCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      height: 400,
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Évolution Historique et Prévision des Ventes (IA)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Expanded(
            child: LineChart(
              LineChartData(
                minX: 0, maxX: 11, minY: 0, maxY: 6, // 12 شهرًا، مبيعات من 0 إلى 6K
                gridData: const FlGridData(show: false),
                titlesData: _buildChartTitles(),
                borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey.shade200, width: 1)),
                lineBarsData: [
                  // Ligne 1: Ventes Réelles (Historique) - اللون الأزرق
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 3), FlSpot(1, 4), FlSpot(2, 3.5), FlSpot(3, 5), FlSpot(4, 4),
                      FlSpot(5, 5.2), FlSpot(6, 4.5), FlSpot(7, 4.8), FlSpot(8, 5.5), FlSpot(9, 4.9)
                    ],
                    isCurved: true,
                    color: Colors.blue.shade700,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                  ),
                  // Ligne 2: Prévision IA (10 أشهر سابقة + شهران مستقبليان) - اللون البرتقالي المتقطع
                  LineChartBarData(
                    spots: const [
                      FlSpot(9, 4.9), FlSpot(10, 5.8), FlSpot(11, 5.2) // التوقعات تبدأ من النقطة الأخيرة
                    ],
                    isCurved: true,
                    color: Colors.deepOrange.shade400,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    dashArray: [5, 5], // لجعل الخط متقطع
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Légende (شرح الألوان)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem(Colors.blue.shade700, "Ventes Réelles"),
              const SizedBox(width: 20),
              _buildLegendItem(Colors.deepOrange.shade400, "Prévision IA"),
            ],
          )
        ],
      ),
    );
  }

  // --- دوال مساعدة للرسم البياني (تم التصحيح هنا) ---

  // ✅ تم استبدال TitlesData بـ FlTitlesData (للتوافق مع أحدث إصدارات fl_chart)
  FlTitlesData _buildChartTitles() {
    const style = TextStyle(color: Colors.grey, fontSize: 10);

    return FlTitlesData(
      // إخفاء العناوين العلوية واليمنى
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),

      // محور العناوين اليسرى (Y-axis)
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 30,
          // تنسيق الأرقام على محور Y (بالآلاف)
          getTitlesWidget: (value, meta) {
            if (value % 1 == 0 && value != 0) {
              return Text('${value.toInt()}K', style: style);
            }
            return const Text('');
          },
        ),
      ),

      // محور العناوين السفلية (X-axis)
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 22,
          // تسمية الشهور (محور X)
          getTitlesWidget: (value, meta) {
            switch (value.toInt()) {
              case 0: return const Text('J-9', style: style);
              case 3: return const Text('J-6', style: style);
              case 6: return const Text('J-3', style: style);
              case 9: return const Text('Mois Actuel', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 10));
              case 11: return const Text('M+2', style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold, fontSize: 10));
            }
            return const Text('');
          },
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      children: [
        Container(width: 12, height: 4, color: color),
        const SizedBox(width: 5),
        Text(text, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
      ],
    );
  }

  // ----------------------------------------------------------------------
  // 🏷️ المكونات الأخرى
  // ----------------------------------------------------------------------

  Widget _buildTopProductsCard() {
    final List<String> topProducts = [
      "Produit A (Forte Demande)",
      "Produit B (Saison)",
      "Produit C"
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      height: 300,
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Top 5 des Produits Prévus (Forte Vente)",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: topProducts.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.withOpacity(0.1),
                    child: Text('${index + 1}',
                        style: const TextStyle(
                            color: Colors.blue, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(topProducts[index],
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.trending_up, color: Colors.green),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionCard(
      {required String title,
        required String value,
        required String trend,
        required IconData icon,
        required Color color}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 5,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(title,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
              const SizedBox(width: 8),
              Icon(icon, color: color, size: 24),
            ],
          ),
          const SizedBox(height: 10),
          Text(value,
              style:
              const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(trend, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }

  Widget _buildAITrendsCard(String title) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          _buildRecommendationItem(
              "Lancer une promotion", "Clients VIP", Colors.green),
          _buildRecommendationItem(
              "Augmenter les stocks", "Produits de saison", Colors.orange),
          _buildRecommendationItem(
              "Cibler les clients perdus", "Segment A", Colors.blue),
        ],
      ),
    );
  }

  Widget _buildRecommendationItem(String action, String item, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
              child: Text(item,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 10),
          Text(action, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Icon(Icons.lightbulb_outline, color: color, size: 18),
        ],
      ),
    );
  }
}