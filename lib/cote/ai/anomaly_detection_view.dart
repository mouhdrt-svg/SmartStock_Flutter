import 'package:flutter/material.dart';

class AnomalyDetectionView extends StatelessWidget {
  const AnomalyDetectionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Tableaux de bord des Anomalies (Détection IA)",
          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 25),

        // قسم الإحصائيات العلوي (KPIs)
        Row(
          children: [
            Expanded(child: _buildKPIAnomalieCard("Anomalies Détectées", "14 Cas", Colors.redAccent, Icons.error_outline)),
            const SizedBox(width: 20),
            Expanded(child: _buildKPIAnomalieCard("Impact Financier Est.", "120,500 DA", Colors.orangeAccent, Icons.monetization_on)),
            const SizedBox(width: 20),
            Expanded(child: _buildKPIAnomalieCard("Indice de Confiance IA", "92%", const Color(0xFF4CAF50), Icons.verified_user)),
            const SizedBox(width: 20),
            Expanded(child: _buildKPIAnomalieCard("Taux d'Erreur Prévu", "1.5%", Colors.blueAccent, Icons.alt_route)),
          ],
        ),

        const SizedBox(height: 30),

        // جدول التفاصيل
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)]
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Détails des Anomalies Récemment Détectées",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.refresh),
                    label: const Text("Relancer l'Analyse"),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1A237E), foregroundColor: Colors.white),
                  )
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: DataTable(
                  headingRowColor: MaterialStateProperty.all(Colors.grey.shade50),
                  columns: const [
                    DataColumn(label: Text("Type d'Anomalie", style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text("Source / Document", style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text("Gravité", style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text("Impact Estimé", style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text("Action Suggestion", style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: [
                    _buildAnomalyDataRow("Rupture de Stock Imminente", "Produit #102", "Élevée", "N/A", Colors.red),
                    _buildAnomalyDataRow("Écart de Quantité", "Bon Livraison #456", "Moyenne", "15,000 DA", Colors.orange),
                    _buildAnomalyDataRow("Différence de Prix", "Facture #1001", "Faible", "2,500 DA", Colors.blue),
                    _buildAnomalyDataRow("Doublon de Paiement", "Reçu #882", "Élevée", "45,000 DA", Colors.red),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKPIAnomalieCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 15),
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 5),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  DataRow _buildAnomalyDataRow(String type, String source, String severity, String impact, Color severityColor) {
    return DataRow(cells: [
      DataCell(Text(type, style: const TextStyle(fontWeight: FontWeight.w500))),
      DataCell(Text(source)),
      DataCell(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: severityColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Text(severity, style: TextStyle(color: severityColor, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ),
      DataCell(Text(impact)),
      DataCell(
        OutlinedButton(
          onPressed: () {},
          style: OutlinedButton.styleFrom(side: BorderSide(color: severityColor), foregroundColor: severityColor),
          child: const Text("Investiguer"),
        ),
      ),
    ]);
  }
}