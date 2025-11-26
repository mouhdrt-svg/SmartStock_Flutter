import 'package:flutter/material.dart';

// ------------------------------------------------------------------
// 1. Enums & Models - Définition
// ------------------------------------------------------------------
enum RiskValue {
  veryLow(1, 'Très Faible'),
  low(2, 'Faible'),
  medium(3, 'Moyen'),
  high(4, 'Élevé'),
  veryHigh(5, 'Très Élevé');

  final int value;
  final String label;
  const RiskValue(this.value, this.label);
}

enum RiskCategory {
  low(5, 'RISQUE FAIBLE', Colors.green),
  medium(10, 'RISQUE MOYEN', Colors.amber),
  high(15, 'RISQUE ÉLEVÉ', Colors.deepOrange),
  critical(25, 'RISQUE CRITIQUE', Colors.red);

  final int maxScore;
  final String label;
  final Color color;
  const RiskCategory(this.maxScore, this.label, this.color);

  static RiskCategory getCategory(int score) {
    if (score <= RiskCategory.low.maxScore) return RiskCategory.low;
    if (score <= RiskCategory.medium.maxScore) return RiskCategory.medium;
    if (score <= RiskCategory.high.maxScore) return RiskCategory.high;
    return RiskCategory.critical;
  }
}

// Modèle simple pour stocker le résultat de l'analyse
class RiskAnalysisResult {
  final int score;
  final RiskCategory category;
  final String interpretation;
  final List<String> preventiveActions;
  final List<String> mitigationActions;
  final String responsibleUnit;
  final RiskValue probability;
  final RiskValue impact;

  RiskAnalysisResult({
    required this.score,
    required this.category,
    required this.interpretation,
    required this.preventiveActions,
    required this.mitigationActions,
    required this.responsibleUnit,
    required this.probability,
    required this.impact,
  });
}

// ------------------------------------------------------------------
// 2. Écran Principal (StatefulWidget)
// ------------------------------------------------------------------
class RiskMatrixScreen extends StatefulWidget {
  const RiskMatrixScreen({super.key});

  static const routeName = '/ai/risk-matrix';

  @override
  State<RiskMatrixScreen> createState() => _RiskMatrixScreenState();
}

class _RiskMatrixScreenState extends State<RiskMatrixScreen> {
  // Variables d'état pour la Saisie (Input)
  String _riskName = "";
  String _riskDescription = "";
  RiskValue _probability = RiskValue.medium;
  RiskValue _impact = RiskValue.medium;

  // Variable d'état pour la Sortie (Output)
  RiskAnalysisResult? _analysisResult;
  bool _isLoading = false;

  // Fonction de simulation d'appel à l'IA (pour les tests)
  Future<void> _generateAnalysis() async {
    if (_riskName.isEmpty || _riskDescription.isEmpty) {
      // Vous pouvez ajouter un ScaffoldMessenger pour afficher un message d'erreur
      return;
    }

    setState(() {
      _isLoading = true;
      _analysisResult = null;
    });

    // ********** L'intégration de l'API Gemini se fera ici **********
    await Future.delayed(const Duration(seconds: 3)); // Simulation du délai

    final score = _probability.value * _impact.value;
    final category = RiskCategory.getCategory(score);

    // Résultats simulés par l'IA
    final mockResult = RiskAnalysisResult(
      score: score,
      category: category,
      probability: _probability,
      impact: _impact,
      interpretation: "Ce risque, lié à '$_riskName', présente un niveau de gravité élevé compte tenu de sa probabilité moyenne et de son impact critique sur les opérations. Cela pourrait entraîner des pertes financières et des perturbations de la production.",
      preventiveActions: [
        "Mettre en œuvre une infrastructure informatique robuste pour tous les systèmes de chaîne d'approvisionnement et de production.",
        "Effectuer une maintenance préventive régulière des logiciels et du matériel.",
      ],
      mitigationActions: [
        "Développer et tester un plan complet de continuité des activités et de reprise après sinistre (PCA/PRA).",
        "Maintenir des niveaux de stock de sécurité pour les pièces et composants critiques.",
      ],
      responsibleUnit: "Département IT / Gestion de la Chaîne d'Approvisionnement",
    );

    setState(() {
      _analysisResult = mockResult;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Analyse de la Matrice des Risques (Risk Matrix)")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Section 1: Saisie des Données (Input Card)
            _buildInputCard(context),

            const SizedBox(height: 20),

            // Section 2: Sortie de l'Analyse (Output Section)
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _analysisResult != null
                ? _buildOutputSection(_analysisResult!)
                : const Center(
              child: Text(
                "Entrez les données de risque et appuyez sur 'Analyser' pour commencer l'évaluation...",
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // 3. Construction de l'Interface de Saisie (Input Card)
  // ------------------------------------------------------------------
  Widget _buildInputCard(BuildContext context) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "📊 Saisie des Données de Risque",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 30),

            // Titre du Risque
            TextField(
              decoration: const InputDecoration(
                labelText: "Titre du Risque (Risk Title)",
                hintText: "Exemple: Retard de livraison des fournisseurs",
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => _riskName = v,
            ),
            const SizedBox(height: 16),

            // Description du Risque
            TextField(
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Description du Risque (Risk Description)",
                hintText: "Description détaillée des causes et conséquences du risque potentiel...",
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => _riskDescription = v,
            ),
            const SizedBox(height: 16),

            // Dropdown Probabilité
            DropdownButtonFormField<RiskValue>(
              decoration: const InputDecoration(
                labelText: "Probabilité d'Occurrence (Probability)",
                border: OutlineInputBorder(),
              ),
              value: _probability,
              items: RiskValue.values.map((v) {
                return DropdownMenuItem(
                  value: v,
                  child: Text("${v.label} (${v.value}/5)"),
                );
              }).toList(),
              onChanged: (value) => setState(() => _probability = value!),
            ),
            const SizedBox(height: 16),

            // Dropdown Impact
            DropdownButtonFormField<RiskValue>(
              decoration: const InputDecoration(
                labelText: "Degré d'Impact (Impact)",
                border: OutlineInputBorder(),
              ),
              value: _impact,
              items: RiskValue.values.map((v) {
                return DropdownMenuItem(
                  value: v,
                  child: Text("${v.label} (${v.value}/5)"),
                );
              }).toList(),
              onChanged: (value) => setState(() => _impact = value!),
            ),

            const SizedBox(height: 30),

            // Bouton Générer
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _generateAnalysis,
                icon: const Icon(Icons.analytics_outlined),
                label: const Text(
                  "🤖 Générer l'Analyse de la Matrice des Risques",
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // 4. Construction de l'Interface de Sortie (Output Section)
  // ------------------------------------------------------------------
  Widget _buildOutputSection(RiskAnalysisResult result) {
    return Column(
      children: [
        // 1. Bannière de Niveau de Risque
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: result.category.color.withOpacity(0.9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(
                result.category.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "Score de Risque: ${result.score} (Probabilité: ${result.probability.value} × Impact: ${result.impact.value})",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // 2. Interprétation IA & Recommandations
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Interprétation
                const Text("📖 Interprétation du Risque", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Divider(),
                Text(result.interpretation),
                const SizedBox(height: 20),

                // Recommandations
                const Text("💡 Recommandations de l'IA", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Divider(),

                _buildRecommendationList('✔️ Actions Préventives', result.preventiveActions, Colors.green),
                _buildRecommendationList('⚠️ Actions d\'Atténuation', result.mitigationActions, Colors.amber),

                const SizedBox(height: 10),
                Text(
                  "👥 Unité Responsable: ${result.responsibleUnit}",
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        // 3. Matrice des Risques (Grille 5x5)
        _buildRiskMatrixPlot(result.probability.value, result.impact.value),

        const SizedBox(height: 20),

        // 4. Boutons d'Action (Footer)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.save_outlined),
              label: const Text("Sauvegarder le Résultat"),
            ),
            TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text("Exporter en PDF"),
            ),
          ],
        ),
      ],
    );
  }

  // ------------------------------------------------------------------
  // 5. Construction de la Liste de Recommandations
  // ------------------------------------------------------------------
  Widget _buildRecommendationList(String title, List<String> items, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
          child: Text(
            title,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
          ),
        ),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(left: 10.0, bottom: 4.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("• ", style: TextStyle(color: color, fontSize: 16)),
              Expanded(child: Text(item)),
            ],
          ),
        )),
        const SizedBox(height: 10),
      ],
    );
  }

  // ------------------------------------------------------------------
  // 6. Construction de la Matrice des Risques (5x5 Grid)
  // ------------------------------------------------------------------
  Widget _buildRiskMatrixPlot(int prob, int impact) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("📍 Matrice des Risques (5x5)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),

            // Étiquette de l'Axe X (Impact)
            const Center(child: Text("Degré d'Impact (Impact) →", style: TextStyle(fontWeight: FontWeight.bold))),

            const SizedBox(height: 10),

            // Grille de la Matrice
            Row(
              children: [
                // Étiquette de l'Axe Y (Probabilité)
                RotatedBox(
                  quarterTurns: -1,
                  child: const Text("Probabilité d'Occurrence (Probability) →", style: TextStyle(fontWeight: FontWeight.bold)),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      crossAxisSpacing: 4,
                      mainAxisSpacing: 4,
                    ),
                    itemCount: 25,
                    itemBuilder: (context, index) {
                      // Impact (Colonne) est (index % 5) + 1
                      final currentImpact = (index % 5) + 1;
                      // Probabilité (Ligne) est 5 - (index ~/ 5)
                      final currentProb = 5 - (index ~/ 5);
                      final score = currentProb * currentImpact;
                      final category = RiskCategory.getCategory(score);

                      final isTargetCell = currentProb == prob && currentImpact == impact;

                      return Container(
                        decoration: BoxDecoration(
                          color: isTargetCell
                              ? category.color // Couleur du risque réel
                              : category.color.withOpacity(0.5), // Couleur de fond
                          borderRadius: BorderRadius.circular(4),
                          border: isTargetCell
                              ? Border.all(color: Colors.black, width: 3)
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$score',
                          style: TextStyle(
                            color: isTargetCell ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}