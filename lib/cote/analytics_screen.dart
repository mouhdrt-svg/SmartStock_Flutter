import 'package:flutter/material.dart';
import 'package:smartstock/cote/ai/smart_ai_analyzer.dart';
import 'ai_chat_page.dart'; // 💡 Assurez-vous du bon chemin d'importation
import 'ai/anomaly_detection_view.dart'; // تأكد من مسار الملف ا
import 'ai/sales_forecast_view.dart'; // Assurez-vous du chemin correct
import 'ai/smart_ai_analyzer.dart'; // 🚀 تم إضافة استيراد الملف الجديد

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  // 💡 L'état pour suivre l'onglet sélectionné.
  // Les options sont : 'StockForecast', 'AnomalyDetection', 'SalesForecast', 'ClientAnalysis', etc.
  String _selectedTab = 'StockForecast';

  // Définition des onglets disponibles (Map pour faciliter la gestion)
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
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAnalyticsHeader(context),
            const SizedBox(height: 24),

            _buildAnalyticsTabs(),
            const SizedBox(height: 24),

            // 👇 Utilisation de la méthode pour afficher le contenu du tab sélectionné
            _buildTabContent(),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------------------
  // 🛠️ Contenu dynamique selon l'onglet
  // ----------------------------------------------------------------------

  Widget _buildTabContent() {
    // 💡 Ici, vous pouvez afficher les différents Widgets (Graphiques, Tableaux)
    // pour chaque onglet. Pour l'instant, c'est un Placeholder simple.
    switch (_selectedTab) {
      case 'StockForecast':
      // Correspond à la fonctionnalité: 'AI Forecast'
        return _buildStockForecastView();
      case 'AnomalyDetection':
      // Correspond à la fonctionnalité: 'AI Anomaly Detection'
        return _buildAnomalyDetectionView();
      case 'SalesForecast':
        return _buildSalesForecastView();
    // Ajoutez d'autres cas pour les autres onglets si nécessaire
      default:
        return Center(
            child: Text(
                "Contenu de l'onglet: ${_tabs[_selectedTab]} (En cours de développement)",
                style: const TextStyle(color: Colors.white70, fontSize: 20)));
    }
  }

  // --- Vues Spécifiques ---

  Widget _buildStockForecastView() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Réutilisation des cartes originales pour l'onglet Forecast
              _buildAIBigChartCard(title: "Prévision du Stock: Évolution de la Demande Future (IA)"),
              const SizedBox(height: 20),
              _buildRiskHeatmap(),
            ],
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          flex: 1,
          child: Column(
            children: [
              _buildAIPredictionCard(
                title: "Articles à Commander",
                value: "12 articles",
                trend: "5 nécessitent une nouvelle commande",
                icon: Icons.inventory_2,
                color: Colors.red.shade600,
              ),
              const SizedBox(height: 15),
              _buildAIPredictionCard(
                title: "Valeur du Stock Prévue",
                value: "25,750 DA",
                trend: "+15% par rapport à la prévision précédente",
                icon: Icons.paid_outlined,
                color: Colors.blue.shade600,
              ),
              const SizedBox(height: 15),
              _buildAITrendsCard(context, "Suggestions pour l'Achat (IA)"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnomalyDetectionView() {
    // 🚨 الآن تستدعي الـ Widget الذي تم فصله
    return const AnomalyDetectionView();
  }

  Widget _buildSalesForecastView() {
    return const SalesForecastView();
  }

  // ----------------------------------------------------------------------
  // ⚙️ Composants UI (Headers, Tabs, Cards)
  // ----------------------------------------------------------------------

  Widget _buildAnalyticsHeader(BuildContext context) {
    return Row(
      children: [
        const Text("Analyses et Prédictions IA",
            style: TextStyle(
                fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
        const Spacer(),

        // 🚀 الزر الجديد: Smart AI Analyzer
        Padding(
          padding: const EdgeInsets.only(right: 12.0),
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SmartAIAnalyzer(), // الانتقال للصفحة الجديدة
                ),
              );
            },
            icon: const Icon(Icons.flash_on, size: 20), // أيقونة مناسبة
            label: const Text("Smart AI Analyzer"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D1B2A),
              foregroundColor: Colors.lightBlueAccent, // لون مختلف للتمييز
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),

        // 💡 الزر الأصلي: Poser une question à l'IA
        ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AIChatPage(),
              ),
            );
          },
          icon: const Icon(Icons.psychology_outlined, size: 20),
          label: const Text("Poser une question à l'IA"),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0D1B2A),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticsTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _tabs.entries.map((entry) {
          final String key = entry.key;
          final String title = entry.value;

          return _buildTabButton(
            title: title,
            isSelected: _selectedTab == key,
            onTap: () {
              setState(() {
                _selectedTab = key;
              });
            },
          );
        }).toList(),
      ),
    );
  }

  // Modification de _buildTabButton pour accepter la fonction onTap
  Widget _buildTabButton({required String title, required bool isSelected, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: GestureDetector( // Utilisation de GestureDetector pour le clic
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF4CAF50) : Colors.white,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
                color: isSelected ? const Color(0xFF4CAF50) : Colors.grey.shade300),
            boxShadow: isSelected
                ? [
              BoxShadow(
                  color: const Color(0xFF4CAF50).withOpacity(0.3),
                  blurRadius: 5)
            ]
                : null,
          ),
          child: Text(title,
              style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  Widget _buildAIBigChartCard({required String title}) {
    return Container(
      padding: const EdgeInsets.all(20),
      height: 400,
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
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Expanded(
            child: Center(
              child: Text(
                "Graphique de prévision (FlChart)\n(La ligne pointillée représente la prévision de l'IA)",
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.grey.shade400,
                    fontStyle: FontStyle.italic,
                    fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskHeatmap() {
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
          const Text(
              "Matrice des Produits (Rentabilité vs. Risque de Rupture)",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Center(
            child: Text(
              "Voici une carte thermique (Heatmap) générée par l'IA\npour identifier les produits à forte marge/haut risque.",
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.grey.shade400,
                  fontStyle: FontStyle.italic,
                  fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIPredictionCard(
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
              color: color.withOpacity(0.1), blurRadius: 5, offset: const Offset(0, 2))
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

  Widget _buildAITrendsCard(BuildContext context, String title) {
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
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          _buildRecommendationItem("Augmenter le stock", "Produit No. 102",
              Colors.green),
          _buildRecommendationItem(
              "Réviser les prix", "Produit X Y Z", Colors.orange),
          _buildRecommendationItem(
              "Liquider le stock", "Produit Obsolete 55", Colors.red),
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