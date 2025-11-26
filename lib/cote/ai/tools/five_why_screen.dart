import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/services.dart';

// ⚠️ Clé API pour le modèle Gemini (Veuillez remplacer par votre clé réelle)
// Note: This is a placeholder. In a real app, use a secure method to store API keys.
const String GEMINI_API_KEY = "AIzaSyDneNT-u1l3Ltt-gQKAmWwx9KZxHSOFYrA";

class FiveWhyScreen extends StatefulWidget {
  const FiveWhyScreen({super.key});

  static const routeName = '/ai/five_why';

  @override
  State<FiveWhyScreen> createState() => _FiveWhyScreenState();
}

class _FiveWhyScreenState extends State<FiveWhyScreen> {
  // ------------------------- Controllers & Variables -------------------------
  final TextEditingController _problemController = TextEditingController();

  // Valeurs par défaut mises à jour en français
  String _selectedProblemType = "Stock";
  String _selectedSeverity = "Moyen"; // CHANGÉ: de "Medium" à "Moyen" pour éviter l'erreur

  bool _isLoading = false;
  String _analysisError = "";

  // Résultats analysés
  Map<String, String> _whys = {};
  String _rootCause = "";
  List<Map<String, dynamic>> _recommendations = [];

  // Options des listes déroulantes (Traduites en français)
  final List<String> _problemTypes = [
    "Stock", "Fournisseur", "Livraison", "Qualité",
    "Production", "Service client", "Autre"
  ];
  final List<String> _severityOptions = [
    "Faible", "Moyen", "Élevé", "Critique"
  ];

  GenerativeModel? _geminiModel;

  @override
  void initState() {
    super.initState();
    // ✅ Initialisation du modèle Gemini 2.5 Flash
    if (GEMINI_API_KEY.isNotEmpty) {
      try {
        _geminiModel = GenerativeModel(model: 'gemini-2.5-flash', apiKey: GEMINI_API_KEY);
      } catch (e) {
        debugPrint("Error initializing Gemini Model: $e");
      }
    }
  }

  // ===================== AI LOGIC (5 Whys Implementation) =============================
  Future<void> _generateAnalysis() async {
    final problem = _problemController.text;

    if (problem.isEmpty) {
      _showSnackBar("Veuillez d'abord saisir la description du problème de base.");
      return;
    }

    setState(() {
      _isLoading = true;
      _analysisError = "";
      _whys = {};
      _rootCause = "";
      _recommendations = [];
    });

    if (_geminiModel == null) {
      setState(() {
        _analysisError = "🛑 Erreur de configuration: Le modèle Gemini n'est pas initialisé. (Vérifiez la clé API)";
        _isLoading = false;
      });
      return;
    }

    // 2. Création du Prompt pour la demande JSON
    final prompt = """
      You are a world-class Lean management and root cause analysis expert.
      Your task is to perform a full 5 Whys Analysis for the following problem in a supply chain and operations context.
      You MUST return the entire result structured EXCLUSIVELY in a single JSON object.
      All text responses (Why answers, Root Cause, Actions) must be in FRENCH.

      PROBLEM DETAILS:
      - Problem Statement: ${problem}
      - Problem Type: ${_selectedProblemType}
      - Severity: ${_selectedSeverity}

      Format Required (JSON):
      {
        "why1": "The answer to: Why did the problem happen?",
        "why2": "The answer to: Why did the answer to why1 happen?",
        "why3": "The answer to: Why did the answer to why2 happen?",
        "why4": "The answer to: Why did the answer to why3 happen?",
        "why5": "The answer to: Why did the answer to why4 happen? (This should be the Root Cause)",
        "rootCause": "A concise summary of the final root cause (from why5).",
        "recommendations": [
          {
            "action": "Concrete, actionable step 1.",
            "impact": "High or Medium or Low",
            ""ease": "Easy or Moderate or Hard"
          },
          {
            "action": "Concrete, actionable step 2.",
            "impact": "High or Medium or Low",
            "ease": "Easy or Moderate or Hard"
          },
          {
            "action": "Concrete, actionable step 3.",
            "impact": "High or Medium or Low",
            "ease": "Easy or Moderate or Hard"
          },
          {
            "action": "Concrete, actionable step 4.",
            "impact": "High or Medium or Low",
            "ease": "Easy or Moderate or Hard"
          },
          {
            "action": "Concrete, actionable step 5.",
            "impact": "High or Medium or Low",
            "ease": "Easy or Moderate or Hard"
          }
        ]
      }
    """;

    try {
      final response = await _geminiModel!.generateContent([Content.text(prompt)]);
      final responseJsonText = response.text;

      if (responseJsonText == null || responseJsonText.isEmpty) {
        throw Exception("Aucune réponse reçue de l'IA.");
      }

      // 4. Analyse de la réponse (Parsing)
      final jsonString = responseJsonText
          .replaceAll('```json', '').replaceAll('```', '').replaceAll('json', '').trim();
      final Map<String, dynamic> fiveWhysResult = json.decode(jsonString);

      // 5. Mise à jour de l'interface
      setState(() {
        _whys = {
          'why1': fiveWhysResult['why1'] ?? 'Pas de réponse',
          'why2': fiveWhysResult['why2'] ?? 'Pas de réponse',
          'why3': fiveWhysResult['why3'] ?? 'Pas de réponse',
          'why4': fiveWhysResult['why4'] ?? 'Pas de réponse',
          'why5': fiveWhysResult['why5'] ?? 'Pas de réponse',
        };
        _rootCause = fiveWhysResult['rootCause'] ?? 'Cause racine non déterminée.';
        _recommendations = List<Map<String, dynamic>>.from(fiveWhysResult['recommendations'] ?? []);
        _isLoading = false;
      });

    } catch (e) {
      debugPrint("Gemini API Error: $e");
      setState(() {
        _analysisError = "❌ Une erreur est survenue lors de l'analyse. Vérifiez la clé API et réessayez. Erreur: $e";
        _isLoading = false;
      });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, textAlign: TextAlign.right)),
    );
  }

  // ===================== WIDGETS (L'interface) =============================

  @override
  Widget build(BuildContext context) {
    // Définir la direction de droite à gauche (RTL) - Maintenu comme demandé.
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F4F6), // Arrière-plan clair
        appBar: AppBar(
          title: const Text(
            "Outil d'Analyse 5 Pourquoi",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 1,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🟦 Section 1 - Définition du problème et bouton
              _buildProblemDefinitionCard(),
              const SizedBox(height: 16),

              _buildGenerateButton(),
              const SizedBox(height: 25),

              // Afficher l'erreur d'analyse (si elle existe)
              if (_analysisError.isNotEmpty) ...[
                Text(_analysisError, style: const TextStyle(color: Colors.red, fontSize: 14)),
                const SizedBox(height: 16),
              ],

              // Afficher l'indicateur de chargement
              if (_isLoading) _buildLoadingIndicator(),

              // 🟩 Section 2 - Résultats des 5 Whys
              if (_whys.isNotEmpty && _rootCause.isNotEmpty && !_isLoading)
                _buildWhysSection(),

              const SizedBox(height: 25),

              // 🟥 Section 3 - Cause Racine
              if (_rootCause.isNotEmpty && !_isLoading)
                _buildRootCauseCard(),

              const SizedBox(height: 25),

              // 🟧 Section 4 - Recommandations
              if (_recommendations.isNotEmpty && !_isLoading)
                _buildRecommendationsCard(),

              const SizedBox(height: 30),

              // 🪪 Section 5 - Boutons d'action
              if (_rootCause.isNotEmpty && !_isLoading)
                _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  // Widget: Définition du problème
  Widget _buildProblemDefinitionCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "🟦 Définition du Problème",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
            ),
            const Divider(height: 20),

            // 1. Énoncé du problème
            const Text("1. Description du problème", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4B5563))),
            const SizedBox(height: 8),
            TextField(
              controller: _problemController,
              maxLines: 5,
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                hintText: "Exemple: Retard de réception des commandes à l'entrepôt de 72 heures...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                fillColor: Colors.grey.shade50,
                filled: true,
              ),
            ),
            const SizedBox(height: 16),

            // 2. Type de problème
            _buildDropdown(
              "2. Type de problème",
              _problemTypes,
              _selectedProblemType,
                  (String? newValue) {
                setState(() {
                  _selectedProblemType = newValue!;
                });
              },
            ),
            const SizedBox(height: 16),

            // 3. Gravité
            _buildDropdown(
              "3. Niveau de Gravité (Severity)",
              _severityOptions,
              _selectedSeverity,
                  (String? newValue) {
                setState(() {
                  _selectedSeverity = newValue!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  // Widget: Dropdown Helper
  Widget _buildDropdown(String label, List<String> items, String currentValue, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4B5563))),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: currentValue,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            fillColor: Colors.grey.shade50,
            filled: true,
          ),
          items: items.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  // Widget: Bouton d'analyse
  Widget _buildGenerateButton() {
    return ElevatedButton.icon(
      onPressed: _isLoading ? null : _generateAnalysis,
      icon: _isLoading
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : const Icon(Icons.psychology_alt_outlined),
      label: Text(_isLoading ? "Analyse des 5 Pourquoi en cours..." : "🤖 Analyser 5 Whys"),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF1D4ED8), // Bleu foncé
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        minimumSize: const Size(double.infinity, 55),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 6,
      ),
    );
  }

  // Widget: Indicateur de chargement
  Widget _buildLoadingIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(width: 15),
          Text("L'IA effectue l'analyse de la cause racine...", style: TextStyle(color: Color(0xFF1D4ED8))),
        ],
      ),
    );
  }

  // Widget: Section des 5 Whys
  Widget _buildWhysSection() {
    final whyLabels = {
      'why1': 'Pourquoi 1', 'why2': 'Pourquoi 2', 'why3': 'Pourquoi 3',
      'why4': 'Pourquoi 4', 'why5': 'Pourquoi 5 (Cause Racine)'
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "🟩 Étapes de l'Analyse (5 Whys)",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
        ),
        const SizedBox(height: 10),

        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 5,
          itemBuilder: (context, index) {
            final key = 'why${index + 1}';
            final label = whyLabels[key]!;
            final answer = _whys[key] ?? '... Réponse en cours de détermination';

            // Design élégant pour les cartes d'étapes
            return Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: Color(0xFF60A5FA).withOpacity(0.5), width: 1), // Bordure légère
                ),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.question_answer, color: Color(0xFF1D4ED8), size: 20),
                          SizedBox(width: 8),
                          Text(
                            label,
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8)),
                          ),
                        ],
                      ),
                      const Divider(height: 10, color: Colors.grey),
                      Text(
                        answer,
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 15, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // Widget: Carte de la Cause Racine
  Widget _buildRootCauseCard() {
    return Card(
      color: Colors.red.shade50,
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.local_fire_department, color: Color(0xFFDC2626), size: 28),
                const SizedBox(width: 10),
                Text(
                  "🔥 Cause Racine Déterminée",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFDC2626)),
                ),
              ],
            ),
            const Divider(height: 15, color: Color(0xFFFCA5A5)),
            Text(
              _rootCause,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  // Widget: Section des Recommandations
  Widget _buildRecommendationsCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "🟧 Recommandations Applicables",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF059669)), // Vert foncé
            ),
            const Divider(height: 20),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _recommendations.length,
              itemBuilder: (context, index) {
                final rec = _recommendations[index];
                return _buildRecommendationItem(index + 1, rec);
              },
            ),
          ],
        ),
      ),
    );
  }

  // Widget: Élément de Recommandation
  Widget _buildRecommendationItem(int index, Map<String, dynamic> rec) {
    Color impactColor = _getImpactColor(rec['impact']);
    Color easeColor = _getEaseColor(rec['ease']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: Color(0xFF059669),
            child: Text("$index", style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rec['action']!,
                  textAlign: TextAlign.right, // Maintenu RTL pour la cohérence visuelle
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildLabel('Impact: ${rec['impact']}', impactColor),
                    const SizedBox(width: 8),
                    _buildLabel('Facilité: ${rec['ease']}', easeColor),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget: Construction du bouton d'action
  Widget _buildActionButtons() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        _buildActionButton("Sauvegarder l'Analyse", Icons.save, Colors.blue),
        _buildActionButton("Exporter en PDF", Icons.picture_as_pdf, Colors.red),
        _buildActionButton("Ajouter au Tableau de bord", Icons.dashboard, Colors.purple),
        _buildActionButton("Partager", Icons.share, Colors.green),
        // Vous pouvez ajouter le bouton "Mode Interactif" ici plus tard
      ],
    );
  }

  // Widget: Bouton d'action individuel
  Widget _buildActionButton(String title, IconData icon, Color color) {
    final MaterialColor mColor = color as MaterialColor;

    return ElevatedButton.icon(
      onPressed: () => _showSnackBar("La fonction '$title' n'est pas encore activée."),
      icon: Icon(icon, size: 18),
      label: Text(title),
      style: ElevatedButton.styleFrom(
        // Utilisation de shade50 pour l'arrière-plan clair
        backgroundColor: mColor.shade50,
        // Utilisation de shade800 pour le texte foncé
        foregroundColor: mColor.shade800,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  // Helper: Déterminer la couleur de l'Impact
  Color _getImpactColor(String impact) {
    switch (impact.toLowerCase()) {
      case 'high': return Colors.red.shade700;
      case 'medium': return Colors.orange.shade700;
      case 'low': return Colors.green.shade700;
      default: return Colors.grey.shade700;
    }
  }

  // Helper: Déterminer la couleur de la Facilité
  Color _getEaseColor(String ease) {
    switch (ease.toLowerCase()) {
      case 'easy': return Colors.green.shade700;
      case 'moderate': return Colors.orange.shade700;
      case 'hard': return Colors.red.shade700;
      default: return Colors.grey.shade700;
    }
  }

  // Helper: Construire l'étiquette (Label)
  Widget _buildLabel(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  void dispose() {
    _problemController.dispose();
    super.dispose();
  }
}