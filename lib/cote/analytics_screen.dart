import 'package:flutter/material.dart';
import 'package:drm_ai/cote/ai/smart_ai_analyzer.dart';
import 'ai_chat_page.dart';
import 'ai/anomaly_detection_view.dart';
import 'ai/sales_forecast_view.dart';
import 'ai/smart_ai_analyzer.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  String _selectedTab = 'StockForecast';

  final Map<String, String> _tabs = {
    'StockForecast': "Prévisions du Stock",
    'AnomalyDetection': "Détection des Anomalies",
    'SalesForecast': "Prévisions des ventes",
    'ClientAnalysis': "Analyse client",
    'SupplierEfficiency': "Efficacité des fournisseurs",
    'PriceAnalysis': "Analyse des prix",
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000033),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAnalyticsHeader(context),
            const SizedBox(height: 30),
            _buildAnalyticsTabs(),
            const SizedBox(height: 30),
            _buildTabContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTab) {
      case 'StockForecast':
        return _buildStockForecastView();
      case 'AnomalyDetection':
        return const AnomalyDetectionView();
      case 'SalesForecast':
        return const SalesForecastView();
      default:
        return Center(
          child: Text(
            "Contenu de l'onglet: ${_tabs[_selectedTab]} (En cours de développement)",
            style: const TextStyle(color: Colors.white70, fontSize: 18),
          ),
        );
    }
  }

  Widget _buildStockForecastView() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Column(
            children: [
              _buildAIBigChartCard(title: "Prévision du Stock: Intelligence Artificielle"),
              const SizedBox(height: 20),
              _buildRiskHeatmap(),
            ],
          ),
        ),
        const SizedBox(width: 25),
        Expanded(
          flex: 1,
          child: Column(
            children: [
              _buildAIPredictionCard(
                title: "Articles à Risque",
                value: "12 articles",
                trend: "Basé sur 5 critères IA",
                icon: Icons.inventory_2,
                color: Colors.red.shade600,
              ),
              const SizedBox(height: 20),
              _buildAIPredictionCard(
                title: "Valeur de Stock Prévue",
                value: "25.7M DA",
                trend: "+15% vs mois dernier",
                icon: Icons.paid_outlined,
                color: Colors.blue.shade600,
              ),
              const SizedBox(height: 20),
              _buildAITrendsCard(context, "Suggestions pour l'Achat (IA)"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticsHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          "Analyses و Prédictions IA",
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SmartAIAnalyzer())),
              icon: const Icon(Icons.flash_on),
              label: const Text("Smart AI Analyzer"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D1B2A),
                foregroundColor: Colors.lightBlueAccent,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              ),
            ),
            const SizedBox(width: 15),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AIChatPage())),
              icon: const Icon(Icons.psychology_outlined),
              label: const Text("Ouvrir Chat IA"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D1B2A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAnalyticsTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _tabs.entries.map((entry) {
          return _buildTabButton(
            title: entry.value,
            isSelected: _selectedTab == entry.key,
            onTap: () => setState(() => _selectedTab = entry.key),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTabButton({required String title, required bool isSelected, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.only(right: 12.0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF4CAF50) : Colors.white10,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAIBigChartCard({required String title}) {
    return Container(
      padding: const EdgeInsets.all(25),
      height: 400,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Spacer(),
          const Center(child: Text("Graphique IA Complexe Ici", style: TextStyle(color: Colors.grey))),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildRiskHeatmap() {
    return Container(
      padding: const EdgeInsets.all(25),
      height: 300,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text("Heatmap des Risques de Stock", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Spacer(),
          Center(child: Text("Visualisation Matrice de Risque", style: TextStyle(color: Colors.grey))),
          Spacer(),
        ],
      ),
    );
  }

  Widget _buildAIPredictionCard({required String title, required String value, required String trend, required IconData icon, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
          const SizedBox(height: 5),
          Text(trend, textAlign: TextAlign.right, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildAITrendsCard(BuildContext context, String title) {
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
          _buildRecommendationItem("Augmenter de 20%", "Produit #102 - Huile", Colors.green),
          _buildRecommendationItem("Réduire commande", "Produit #405 - Farine", Colors.red),
          _buildRecommendationItem("Surveiller prix", "Produit #221 - Semoule", Colors.orange),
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
          Text(item, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 15),
          Text(action, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          const SizedBox(width: 10),
          Icon(Icons.lightbulb_outline, color: color, size: 20),
        ],
      ),
    );
  }
}