
// lib/screens/gestion_des_risques_screen.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../interface//detail/amdec_processus_screen.dart'; // <-- IMPORTANT : importer صفحة AMDEC

class GestionDesRisquesScreen extends StatelessWidget {
  const GestionDesRisquesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color darkBackgroundColor = Color(0xFF1E2130);
    const Color cardBackgroundColor = Color(0xFF282C3E);
    const Color primaryTextColor = Colors.white;
    const Color riskPrimaryColor = Color(0xFFE57373);

    return Scaffold(
      backgroundColor: darkBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, riskPrimaryColor),
            const SizedBox(height: 20),

            // 🔥🔥 زر AMDEC الجديد 🔥🔥
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AmdecProcessusScreen()),
                  );
                },
                icon: const Icon(Icons.assessment, color: Colors.black),
                label: const Text(
                  "Analyse AMDEC",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: riskPrimaryColor,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),

            const SizedBox(height: 30),

            _buildKpiRow(riskPrimaryColor, cardBackgroundColor, primaryTextColor),
            const SizedBox(height: 40),

            _buildRiskAnalysisSection(riskPrimaryColor, cardBackgroundColor, primaryTextColor),
            const SizedBox(height: 40),

            _buildHighPriorityRisksTable(riskPrimaryColor, cardBackgroundColor, primaryTextColor),
            const SizedBox(height: 40),

            _buildFullRiskRegister(riskPrimaryColor, cardBackgroundColor, primaryTextColor),
          ],
        ),
      ),
    );
  }

  // -------- Header --------
  Widget _buildHeader(BuildContext context, Color color) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 24),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        const SizedBox(width: 15),
        Text(
          "Gestion des Risques",
          style: TextStyle(
            color: color,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // باقي الكود الخاص بـ KPI و Risk Analysis ... (بدون أي تغيير)

  Widget _buildKpiRow(Color color, Color cardColor, Color textColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildKpiCard(
          title: "Risques Ouverts",
          value: "18",
          icon: Icons.warning,
          color: color,
          cardColor: cardColor,
          textColor: textColor,
        ),
        _buildKpiCard(
          title: "Exposition Globale",
          value: "\$1.2M",
          icon: Icons.monetization_on,
          color: color,
          cardColor: cardColor,
          textColor: textColor,
        ),
        _buildKpiCard(
          title: "Plans de Traitement Actifs",
          value: "15",
          icon: Icons.task_alt,
          color: color,
          cardColor: cardColor,
          textColor: textColor,
        ),
      ],
    );
  }

  Widget _buildKpiCard({required String title, required String value, required IconData icon, required Color color, required Color cardColor, required Color textColor}) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
          border: Border.all(color: color.withOpacity(0.5), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Alignement LTR
          children: [
            Icon(icon, color: color, size: 35),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(color: textColor, fontSize: 36, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: TextStyle(color: textColor.withOpacity(0.7), fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskAnalysisSection(Color color, Color cardColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // Alignement LTR
        children: [
          Text(
            "📊 Analyse des Risques",
            style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const Divider(color: Colors.white12, height: 20),
          // Matrice des Risques
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Matrice des Risques (Probabilité vs. Impact)",
                  style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 300,
                  // Placeholder pour le graphique de la matrice (simulons une grille)
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 9,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 4,
                      mainAxisSpacing: 4,
                    ),
                    itemBuilder: (context, index) {
                      final zoneColor = index < 3
                          ? Colors.green.shade700.withOpacity(0.7)
                          : index < 5 ? Colors.orange.shade700.withOpacity(0.7) : Colors.red.shade700.withOpacity(0.7);
                      final zoneText = [
                        'Faible', 'Moyen-Faible', 'Moyen',
                        'Moyen-Faible', 'Moyen', 'Élevé',
                        'Moyen', 'Élevé', 'Critique'
                      ][index];
                      return Container(
                        decoration: BoxDecoration(
                          color: zoneColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          zoneText,
                          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Distribution des Risques par Catégorie (Pie Chart Placeholder)
          Text(
            "Distribution des Risques par Catégorie",
            style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Container(
            height: 150,
            alignment: Alignment.center,
            child: Text(
              "Graphique Circulaire de Distribution des Risques (Financiers, Opérationnels, Sécurité...)",
              textAlign: TextAlign.center,
              style: TextStyle(color: textColor.withOpacity(0.5)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighPriorityRisksTable(Color color, Color cardColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // Alignement LTR
        children: [
          Text(
            "🔥 Top 5 des Risques à Haute Priorité",
            style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const Divider(color: Colors.white12, height: 20),
          // En-têtes du tableau
          _buildRiskHeaderRow(textColor),
          const Divider(color: Colors.white12),

          // Lignes de données
          _buildRiskRow(
              name: "Défaillance Serveur Principal",
              impact: "Critique",
              probability: "Moyen",
              owner: "Équipe IT",
              color: Colors.red.shade700,
              textColor: textColor),
          _buildRiskRow(
              name: "Pénurie d'Inventaire Imprévue",
              impact: "Élevé",
              probability: "Élevé",
              owner: "Directeur des Stocks",
              color: Colors.red.shade400,
              textColor: textColor),
          _buildRiskRow(
              name: "Fuite de Données Clients",
              impact: "Critique",
              probability: "Faible",
              owner: "Sécurité Info.",
              color: Colors.orange.shade700,
              textColor: textColor),
          _buildRiskRow(
              name: "Augmentation des Taux d'Intérêt",
              impact: "Moyen",
              probability: "Moyen",
              owner: "Finances",
              color: Colors.orange.shade400,
              textColor: textColor),
          _buildRiskRow(
              name: "Retards de Livraison Fournisseurs",
              impact: "Moyen",
              probability: "Élevé",
              owner: "Achats",
              color: Colors.yellow.shade700,
              textColor: textColor),
        ],
      ),
    );
  }

  Widget _buildRiskHeaderRow(Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 3,
            child: Text("Nom du Risque", style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          Expanded(
            flex: 2,
            child: Text("Impact", style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          Expanded(
            flex: 2,
            child: Text("Probabilité", textAlign: TextAlign.center, style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          Expanded(
            flex: 2,
            child: Text("Propriétaire", textAlign: TextAlign.left, style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 16)), // Aligné à gauche en LTR
          ),
        ],
      ),
    );
  }

  Widget _buildRiskRow({required String name, required String impact, required String probability, required String owner, required Color color, required Color textColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 3,
            child: Text(name, style: TextStyle(color: textColor, fontSize: 16)),
          ),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(impact, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(probability, textAlign: TextAlign.center, style: TextStyle(color: textColor.withOpacity(0.8))),
          ),
          Expanded(
            flex: 2,
            child: Text(owner, textAlign: TextAlign.left, style: TextStyle(color: textColor.withOpacity(0.8))), // Aligné à gauche en LTR
          ),
        ],
      ),
    );
  }

  Widget _buildFullRiskRegister(Color color, Color cardColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // Alignement LTR
        children: [
          Text(
            "📋 Registre Principal des Risques",
            style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const Divider(color: Colors.white12, height: 20),
          // Placeholder pour le tableau de données principal
          Container(
            height: 400,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white24.withOpacity(0.5)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              "Tableau complet de tous les risques, avec filtres et recherche.",
              style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft, // Aligné à gauche en LTR
            child: ElevatedButton.icon(
              onPressed: () {
                // TODO: Fonctionnalité d'ajout d'un nouveau risque
              },
              icon: const Icon(Icons.add_circle_outline, color: Colors.black),
              label: const Text("Ajouter un nouveau risque", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


