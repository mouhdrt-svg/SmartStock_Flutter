import 'package:flutter/material.dart';

// ========================================================================
// 🚨 Vue Détection des Anomalies (AI Anomaly Detection)
//    Ce Widget représente le contenu affiché lorsque l'onglet est sélectionné.
// ========================================================================

class AnomalyDetectionView extends StatelessWidget {
  const AnomalyDetectionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 20, top: 10),
          child: Text(
            "Tableaux de bord des Anomalies (Détection d'erreurs, Fraude potentielle, Divergences de stock)",
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),

        // 1. Ligne des KPIs (4 Cartes d'indicateurs)
        Row(
          children: [
            _buildKPIAnomalieCard("Anomalies Actives", "14 Cas", Colors.redAccent, Icons.error_outline),
            const SizedBox(width: 15),
            _buildKPIAnomalieCard("Impact Financier Potentiel", "120,000 DA", Colors.orangeAccent, Icons.monetization_on),
            const SizedBox(width: 15),
            _buildKPIAnomalieCard("Score de Confiance du Stock", "92%", const Color(0xFF4CAF50), Icons.verified_user),
            const SizedBox(width: 15),
            _buildKPIAnomalieCard("Taux d'Erreur de Chargement", "1.5%", Colors.blueAccent, Icons.alt_route),
          ],
        ),
        const SizedBox(height: 30),

        // 2. Tableau des Anomalies Actives (Tableau des Actions)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Anomalies Récemment Détectées (Action Requise)",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              _buildAnomalyTable(),
            ],
          ),
        ),
      ],
    );
  }

  // دالة لبناء بطاقات KPIs (مُضمنة هنا لتكون جاهزة للاستخدام)
  Widget _buildKPIAnomalieCard(String title, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3), width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  // دالة لبناء الجدول (Tableau)
  Widget _buildAnomalyTable() {
    return Column(
      children: [
        // الصف الرأسي (Header)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            children: [
              Expanded(flex: 3, child: Text("Type d'Anomalie", style: TextStyle(fontWeight: FontWeight.bold))),
              Expanded(flex: 3, child: Text("Source", style: TextStyle(fontWeight: FontWeight.bold))),
              Expanded(flex: 2, child: Text("Gravité (IA)", style: TextStyle(fontWeight: FontWeight.bold))),
              Expanded(flex: 2, child: Text("Impact Estimé", style: TextStyle(fontWeight: FontWeight.bold))),
              Expanded(flex: 2, child: Text("Action", style: TextStyle(fontWeight: FontWeight.bold))),
            ],
          ),
        ),
        const Divider(),

        // صفوف البيانات (Rows)
        _buildAnomalyRow("Rupture de Stock Imminente", "Produit X", "Élevée", "N/A", Colors.red),
        _buildAnomalyRow("Erreur de Quantité", "Livraison N° 456", "Moyenne", "15,000 DA", Colors.orange),
        _buildAnomalyRow("Discrépance de Prix", "Facture Client N° 1001", "Faible", "2,500 DA", Colors.blue),

        const SizedBox(height: 10),
        Center(
          child: TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.list, color: Color(0xFF4CAF50)),
            label: const Text("Voir toutes les 14 anomalies actives", style: TextStyle(color: Color(0xFF4CAF50))),
          ),
        )
      ],
    );
  }

  // دالة لبناء صف بيانات (Row) في الجدول
  Widget _buildAnomalyRow(String type, String source, String severity, String impact, Color severityColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(type)),
          Expanded(flex: 3, child: Text(source)),
          Expanded(flex: 2, child: Text(severity, style: TextStyle(color: severityColor, fontWeight: FontWeight.w600))),
          Expanded(flex: 2, child: Text(impact)),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: severityColor,
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
              ),
              child: const Text("Investiguer", style: TextStyle(color: Colors.white, fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }
}