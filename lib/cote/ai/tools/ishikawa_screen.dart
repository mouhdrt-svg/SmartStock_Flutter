import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';

// 🚨 Initialisation de l'API Gemini (même clé que SWOT)
const String GEMINI_API_KEY = "AIzaSyAVQvZYn6-gMVM5E7QESyI98eQAH-NyViY";

GenerativeModel? geminiModel;

class IshikawaScreen extends StatefulWidget {
  const IshikawaScreen({super.key});

  static const routeName = '/ai/ishikawa';

  @override
  State<IshikawaScreen> createState() => _IshikawaScreenState();
}

class _IshikawaScreenState extends State<IshikawaScreen> {
  // ------------------------- Controllers & Variables -------------------------
  final TextEditingController problemDescController = TextEditingController();
  // Traductions des types de problèmes:
  String selectedProblemType = "Rupture de Stock";
  double problemSeverity = 3.0; // Slider value (Moyen)

  bool isLoading = false;
  String analysisError = "";

  // Résultats de l'analyse (que nous allons décoder depuis JSON)
  String rootCause = "";
  List<Map<String, dynamic>> recommendations = [];
  Map<String, List<Map<String, dynamic>>> causes = {
    'Man': [],
    'Machine': [],
    'Method': [],
    'Material': [],
    'Measurement': [],
    'Environment': [],
  };

  // Liste des types de problèmes traduits
  final List<String> problemTypes = [
    "Rupture de Stock", "Retard Fournisseur", "Taux de Retour Élevé",
    "Problème de Qualité", "Excès de Stock", "Autre"
  ];

  @override
  void initState() {
    super.initState();
    // ✅ Initialisation du modèle Gemini 2.5 Flash
    if (GEMINI_API_KEY.isNotEmpty && geminiModel == null) {
      try {
        // 🚨 Changement pour utiliser gemini-2.5-flash
        geminiModel = GenerativeModel(model: 'gemini-2.5-flash', apiKey: GEMINI_API_KEY);
      } catch (e) {
        debugPrint("Error initializing Gemini Model: $e");
      }
    }
  }

  // ===================== LOGIQUE IA ICI (Implémentation Arête de Poisson) =============================
  Future<void> _generateFishboneAnalysis() async {
    final problem = problemDescController.text;

    if (problem.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez saisir une description du problème de base.")),
      );
      return;
    }

    setState(() {
      isLoading = true;
      analysisError = "";
      rootCause = "";
      recommendations = [];
      causes = {
        'Man': [], 'Machine': [], 'Method': [],
        'Material': [], 'Measurement': [], 'Environment': [],
      };
    });

    if (geminiModel == null) {
      setState(() {
        analysisError = "🛑 Erreur de configuration: Le modèle Gemini n'est pas initialisé. (Vérifiez la clé API)";
        isLoading = false;
      });
      return;
    }

    // 2. Création du Prompt (Message de requête)
    final prompt = """
      You are an operational excellence expert.
      Your task is to perform a detailed Fishbone (Ishikawa) analysis for the following problem in a supply chain context.
      You must return the entire result structured EXCLUSIVELY in a single JSON object.

      PROBLEM DETAILS:
      - Problem: ${problem}
      - Type: ${selectedProblemType}
      - Severity: ${problemSeverity.round()} out of 5

      Format Required (JSON):
      {
        "rootCause": "The most probable root cause conclusion in a concise paragraph.",
        "recommendations": [
          {"action": "Action 1", "impact": "High Impact", "type": "High impact"},
          {"action": "Action 2", "impact": "Quick Win", "type": "Quick win"},
          {"action": "Action 3", "impact": "Medium Impact", "type": "Medium impact"}
        ],
        "causes": {
          "Man": [
            {"cause": "Cause 1", "score": 5},
            {"cause": "Cause 2", "score": 3}
          ],
          "Machine": [
            {"cause": "Cause 1", "score": 4}
          ],
          "Method": [
            {"cause": "Cause 1", "score": 5}
          ],
          "Material": [
            {"cause": "Cause 1", "score": 4}
          ],
          "Measurement": [
            {"cause": "Cause 1", "score": 3}
          ],
          "Environment": [
            {"cause": "Cause 1", "score": 2}
          ]
        }
      }
      Please ensure all text (causes, rootCause, actions) is in French, matching the UI language.
    """;

    try {
      final response = await geminiModel!.generateContent([Content.text(prompt)]);
      final responseJsonText = response.text;

      if (responseJsonText == null || responseJsonText.isEmpty) {
        throw Exception("Aucune réponse reçue de l'Intelligence Artificielle.");
      }

      // 4. Analyse de la Réponse (Parsing)
      final jsonString = responseJsonText.replaceAll('```json', '').replaceAll('```', '').replaceAll('```', '').trim();
      final Map<String, dynamic> ishikawaResult = json.decode(jsonString);

      // 5. Mise à jour de l'Interface
      setState(() {
        rootCause = ishikawaResult['rootCause'] ?? "Cause Racine introuvable.";
        recommendations = List<Map<String, dynamic>>.from(ishikawaResult['recommendations'] ?? []);
        causes.forEach((key, value) {
          if (ishikawaResult['causes'] != null && ishikawaResult['causes'][key] is List) {
            causes[key] = List<Map<String, dynamic>>.from(ishikawaResult['causes'][key]);
          }
        });
        isLoading = false;
      });

    } catch (e) {
      debugPrint("Gemini API Error: $e");
      setState(() {
        analysisError = "❌ Une erreur s'est produite lors de la connexion ou de l'analyse de la réponse. Vérifiez la clé API et réessayez. Erreur technique: $e";
        isLoading = false;
      });
    }
  }

  // ===================== BUILDERS (Le reste du code reste le même) =============================

  @override
  Widget build(BuildContext context) {
    // Changement de la directionnalité pour le français (Gauche à Droite)
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          // Ajout du bouton de retour
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
            tooltip: "Retour au Menu Précédent",
          ),
          title: const Text("Ishikawa (Diagramme en Arête de Poisson)"),
          backgroundColor: Colors.teal.shade700, // <--- تم تغيير هذا السطر للون الأخضر الداكن
          foregroundColor: Colors.white, // <--- هذا سيجعل النص والأيقونات بيضاء
          elevation: 1,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------------------- 1. Définition du Problème ----------------------
              _buildProblemDefinitionCard(),
              const SizedBox(height: 16),

              // ------------------------ Bouton Générer ----------------------
              ElevatedButton.icon(
                onPressed: (isLoading || geminiModel == null) ? null : _generateFishboneAnalysis,
                icon: isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.psychology_alt_outlined),
                label: Text(isLoading ? "Analyse de l'Arête de Poisson en cours..." : "Analyser la Cause Racine"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 5,
                ),
              ),

              if (analysisError.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(analysisError, style: const TextStyle(color: Colors.red, fontSize: 16)),
              ],

              const SizedBox(height: 25),

              // ---------------------- 2. Sortie: Catégories Arête de Poisson ----------------------
              if (causes['Man']!.isNotEmpty) _buildCategoryGrid(),

              // ---------------------- 3. Cause Racine ----------------------
              if (rootCause.isNotEmpty) _buildRootCauseCard(),

              // ---------------------- 4. Recommandations ----------------------
              if (recommendations.isNotEmpty) _buildRecommendationsCard(),

              // ---------------------- 5. Vue du Diagramme (Optionnel/Mise à niveau) ----------------------
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProblemDefinitionCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Définition du Problème de Base",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 20),

            // Problem Description
            TextField(
              controller: problemDescController,
              maxLines: 4,
              textAlign: TextAlign.left, // Alignement à gauche pour le français
              decoration: InputDecoration(
                hintText: "Exemple: Rupture de stock répétée du produit X durant le pic de demande...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 16),

            // Problem Type
            const Text("Type de Problème", style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(
              value: selectedProblemType,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: problemTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
              onChanged: (val) => setState(() => selectedProblemType = val!),
            ),
            const SizedBox(height: 16),

            // Problem Severity
            Row(
              children: [
                const Text("Niveau d'Impact du Problème:", style: TextStyle(fontWeight: FontWeight.bold)),
                Expanded(
                  child: Slider(
                    value: problemSeverity,
                    min: 1,
                    max: 5,
                    divisions: 4,
                    label: problemSeverity.round().toString(),
                    onChanged: (double value) => setState(() => problemSeverity = value),
                  ),
                ),
                Text(
                  problemSeverity.round() == 5 ? "Critique" : problemSeverity.round() == 1 ? "Faible" : "Moyen",
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryGrid() {
    final categoryKeys = causes.keys.toList();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.9,
      ),
      itemCount: categoryKeys.length,
      itemBuilder: (context, index) {
        final key = categoryKeys[index];
        return _buildCauseCard(key, causes[key]!);
      },
    );
  }

  Widget _buildCauseCard(String title, List<Map<String, dynamic>> causesList) {
    IconData icon;
    Color color;

    switch (title) {
      case 'Man': icon = Icons.people; color = Colors.blue.shade100; break;
      case 'Machine': icon = Icons.precision_manufacturing; color = Colors.purple.shade100; break;
      case 'Method': icon = Icons.checklist; color = Colors.green.shade100; break;
      case 'Material': icon = Icons.widgets; color = Colors.orange.shade100; break;
      case 'Measurement': icon = Icons.bar_chart; color = Colors.red.shade100; break;
      case 'Environment': icon = Icons.public; color = Colors.teal.shade100; break;
      default: icon = Icons.info; color = Colors.grey.shade100;
    }

    return Card(
      color: color,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 24, color: Colors.grey.shade800),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: causesList.length,
                itemBuilder: (context, index) {
                  final cause = causesList[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("• ", style: TextStyle(fontSize: 16)),
                        Expanded(
                          child: Text(cause['cause']!, style: const TextStyle(fontSize: 14)),
                        ),
                        _buildImpactIndicator(cause['score']),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImpactIndicator(int score) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          Icons.circle,
          size: 8,
          color: index < score ? Colors.red.shade700 : Colors.grey.shade300,
        );
      }).toList(),
    );
  }

  Widget _buildRootCauseCard() {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Colors.red.shade50,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 24),
                const SizedBox(width: 8),
                Text("Cause Racine", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red.shade800)),
              ],
            ),
            const Divider(),
            Text(rootCause, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationsCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.lightbulb_outline, color: Colors.orange, size: 24),
                const SizedBox(width: 8),
                const Text("Recommandations Applicables", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recommendations.length,
              itemBuilder: (context, index) {
                final rec = recommendations[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: Colors.blue.shade700,
                        child: Text("${index + 1}", style: const TextStyle(color: Colors.white, fontSize: 12)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(rec['action']!, style: const TextStyle(fontSize: 16)),
                            const SizedBox(height: 4),
                            _buildRecommendationLabel(rec['type']!),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationLabel(String type) {
    Color color;
    String text;

    if (type.toLowerCase().contains('quick win')) {
      color = Colors.green.shade700;
      text = 'Quick Win - Gain Rapide';
    } else if (type.toLowerCase().contains('high impact')) {
      color = Colors.red.shade700;
      text = 'High Impact - Impact Élevé';
    } else {
      color = Colors.orange.shade700;
      text = 'Medium Impact - Impact Moyen';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}