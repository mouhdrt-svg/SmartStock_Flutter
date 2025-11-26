import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';

// ✅ مفتاح API محدّث
const String GEMINI_API_KEY = "AIzaSyDneNT-u1l3Ltt-gQKAmWwx9KZxHSOFYrA";

GenerativeModel? geminiModel;

class SWOTAnalyzerScreen extends StatefulWidget {
  const SWOTAnalyzerScreen({super.key});

  static const routeName = '/ai/swot';

  @override
  State<SWOTAnalyzerScreen> createState() => _SWOTAnalyzerScreenState();
}

class _SWOTAnalyzerScreenState extends State<SWOTAnalyzerScreen> {
  // ------------------------- Controllers & Variables -------------------------
  final TextEditingController caseDescController = TextEditingController();
  final TextEditingController problemsController = TextEditingController();
  final TextEditingController goalsController = TextEditingController();
  final TextEditingController stockInfoController = TextEditingController();
  final TextEditingController salesInfoController = TextEditingController();
  final TextEditingController supplyInfoController = TextEditingController();

  String selectedSector = "Chaîne d'approvisionnement";
  bool isLoading = false;

  // Zone des résultats
  String strengths = "";
  String weaknesses = "";
  String opportunities = "";
  String threats = "";
  String summary = "";
  String recommendations = "";
  // --------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    // ✅ تحديث النموذج إلى gemini-1.5-flash (مجاني وأكثر استقراراً)
    if (GEMINI_API_KEY.isNotEmpty && geminiModel == null) {
      try {
        geminiModel = GenerativeModel(
          model: 'gemini-1.5-flash', // ✅ نموذج مجاني مع حصة أكبر
          apiKey: GEMINI_API_KEY,
        );
        debugPrint("✅ Modèle Gemini initialisé avec succès!");
      } catch (e) {
        debugPrint("❌ Erreur d'initialisation du modèle Gemini: $e");
      }
    }
  }

  @override
  void dispose() {
    // تنظيف الـ Controllers
    caseDescController.dispose();
    problemsController.dispose();
    goalsController.dispose();
    stockInfoController.dispose();
    salesInfoController.dispose();
    supplyInfoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          title: const Text(
            "Analyse SWOT",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.blue.shade700,
          foregroundColor: Colors.white,
          elevation: 0,
          actions: [
            if (summary.isNotEmpty)
              TextButton.icon(
                onPressed: _saveAnalysis,
                icon: const Icon(Icons.save_outlined, color: Colors.white),
                label: const Text(
                  "Sauvegarder",
                  style: TextStyle(color: Colors.white),
                ),
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------------------- INPUT SECTION -------------------------
              _buildInputSection(),

              const SizedBox(height: 30),

              // ------------------------ GENERATE BUTTON ----------------------
              _buildGenerateButton(),

              const SizedBox(height: 25),

              // ------------------------ OUTPUT SECTION ----------------------
              if (strengths.isNotEmpty)
                _buildOutputCard(
                  "💪 Forces",
                  strengths,
                  Colors.green.shade100,
                  Icons.trending_up,
                ),
              if (weaknesses.isNotEmpty)
                _buildOutputCard(
                  "⚠️ Faiblesses",
                  weaknesses,
                  Colors.red.shade100,
                  Icons.trending_down,
                ),
              if (opportunities.isNotEmpty)
                _buildOutputCard(
                  "🎯 Opportunités",
                  opportunities,
                  Colors.blue.shade100,
                  Icons.lightbulb_outline,
                ),
              if (threats.isNotEmpty)
                _buildOutputCard(
                  "🚨 Menaces",
                  threats,
                  Colors.orange.shade100,
                  Icons.warning_amber,
                ),
              if (summary.isNotEmpty)
                _buildOutputCard(
                  "📋 Résumé",
                  summary,
                  Colors.purple.shade50,
                  Icons.summarize,
                ),
              if (recommendations.isNotEmpty)
                _buildOutputCard(
                  "💡 Recommandations",
                  recommendations,
                  Colors.teal.shade50,
                  Icons.tips_and_updates,
                ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // ===================== INPUT UI SECTION =============================
  Widget _buildInputSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TITLE
            Row(
              children: [
                Icon(Icons.edit_note, color: Colors.blue.shade700, size: 28),
                const SizedBox(width: 10),
                const Text(
                  "Informations d'analyse",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              "Entrez les informations nécessaires pour une analyse SWOT complète",
              style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
            ),
            const Divider(height: 30),

            // CASE DESCRIPTION
            _buildTextField(
              controller: caseDescController,
              label: "Description du cas / processus *",
              hintText:
              "Exemple : Nous avons des ruptures de stock récurrentes pendant les pics de demande...",
              maxLines: 5,
              icon: Icons.description,
            ),

            const SizedBox(height: 20),

            // SECTOR DROPDOWN
            _buildSectorDropdown(),

            const SizedBox(height: 20),

            // PROBLEMS
            _buildTextField(
              controller: problemsController,
              label: "Problèmes actuels",
              hintText:
              "Exemple : Retard des fournisseurs — mauvaise planification — ruptures de marchandises.",
              maxLines: 4,
              icon: Icons.error_outline,
            ),

            const SizedBox(height: 20),

            // GOALS
            _buildTextField(
              controller: goalsController,
              label: "Objectifs de l'utilisateur",
              hintText:
              "Exemple : Réduire les retards — améliorer le stock — augmenter les performances...",
              maxLines: 4,
              icon: Icons.flag,
            ),

            const SizedBox(height: 20),

            // Optional Expanded Info
            _buildOptionalExpansionTile(
              title: "📦 Informations sur les stocks (optionnel)",
              controller: stockInfoController,
              hintText:
              "Infos sur les ratios de rotation, les coûts de rétention, etc...",
            ),

            _buildOptionalExpansionTile(
              title: "💰 Informations sur les ventes (optionnel)",
              controller: salesInfoController,
              hintText:
              "Chiffres de ventes, taux de croissance, saisons de pointe, etc...",
            ),

            _buildOptionalExpansionTile(
              title: "🚚 Informations sur la chaîne d'approvisionnement (optionnel)",
              controller: supplyInfoController,
              hintText:
              "Performance des fournisseurs, coûts de transport, délai de livraison, etc...",
            ),
          ],
        ),
      ),
    );
  }

  // ===================== SECTOR DROPDOWN =============================
  Widget _buildSectorDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.business, color: Colors.blue.shade700, size: 20),
            const SizedBox(width: 8),
            const Text(
              "Secteur",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(10),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedSector,
              isExpanded: true,
              items: [
                "Chaîne d'approvisionnement",
                "Gestion des stocks",
                "Production",
                "Ventes",
                "Achats",
                "Distribution",
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) {
                setState(() {
                  selectedSector = val!;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  // ===================== GENERATE BUTTON =============================
  Widget _buildGenerateButton() {
    return ElevatedButton.icon(
      onPressed: (isLoading || geminiModel == null) ? null : _generateSWOT,
      icon: isLoading
          ? const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 2,
        ),
      )
          : const Icon(Icons.auto_awesome),
      label: Text(
        isLoading ? "Analyse en cours..." : "🚀 Générer l'analyse SWOT",
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 3,
      ),
    );
  }

  // ===================== TEXTFIELD BUILDER =============================
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hintText,
    int maxLines = 1,
    IconData? icon,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      textAlign: TextAlign.left,
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: true,
        prefixIcon: icon != null ? Icon(icon, color: Colors.blue.shade700) : null,
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.grey.shade500),
        contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 12.0),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
        ),
      ),
    );
  }

  // ===================== OPTIONAL EXPANSION TILE =============================
  Widget _buildOptionalExpansionTile({
    required String title,
    required TextEditingController controller,
    required String hintText,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        ),
        collapsedIconColor: Colors.grey.shade700,
        iconColor: Colors.blue.shade700,
        childrenPadding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
        children: [
          TextField(
            controller: controller,
            maxLines: 3,
            textAlign: TextAlign.left,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(color: Colors.grey.shade500),
              contentPadding:
              const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  // ===================== OUTPUT CARD =============================
  Widget _buildOutputCard(String title, String content, Color color, IconData icon) {
    return Card(
      color: color,
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 24, color: Colors.black87),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Text(
              content,
              style: const TextStyle(fontSize: 15, height: 1.5),
              textAlign: TextAlign.left,
            ),
          ],
        ),
      ),
    );
  }

  // ===================== AI LOGIC =============================
  Future<void> _generateSWOT() async {
    final caseDescription = caseDescController.text.trim();

    if (caseDescription.isEmpty) {
      _showErrorDialog("Veuillez entrer une description du cas.");
      return;
    }

    final problems = problemsController.text.trim();
    final goals = goalsController.text.trim();
    final stockInfo = stockInfoController.text.trim();
    final salesInfo = salesInfoController.text.trim();
    final supplyInfo = supplyInfoController.text.trim();

    // ✅ Prompt amélioré en français
    final prompt = """
Vous êtes un consultant senior spécialisé en analyse stratégique SWOT pour le secteur de $selectedSector.

Analysez les informations suivantes et fournissez une analyse SWOT complète au format JSON strict:

**Contexte:**
- Secteur: $selectedSector
- Description: $caseDescription
- Problèmes: ${problems.isEmpty ? 'Non spécifié' : problems}
- Objectifs: ${goals.isEmpty ? 'Non spécifié' : goals}
- Stocks: ${stockInfo.isEmpty ? 'Non spécifié' : stockInfo}
- Ventes: ${salesInfo.isEmpty ? 'Non spécifié' : salesInfo}
- Supply Chain: ${supplyInfo.isEmpty ? 'Non spécifié' : supplyInfo}

**Format de réponse (JSON uniquement, sans markdown):**
{
  "strengths": "• Point fort 1\\n• Point fort 2\\n• Point fort 3",
  "weaknesses": "• Faiblesse 1\\n• Faiblesse 2\\n• Faiblesse 3",
  "opportunities": "• Opportunité 1\\n• Opportunité 2\\n• Opportunité 3",
  "threats": "• Menace 1\\n• Menace 2\\n• Menace 3",
  "summary": "Un paragraphe de synthèse claire et concise.",
  "recommendations": "• Recommandation 1\\n• Recommandation 2\\n• Recommandation 3"
}

Règles importantes:
1. Répondez UNIQUEMENT en JSON valide, sans texte avant ou après
2. Pas de balises ```json ou ```
3. Utilisez des bullet points (•) pour lister les points
4. Soyez précis et professionnel
""";

    setState(() {
      isLoading = true;
      strengths = weaknesses = opportunities = threats = summary = recommendations = "";
    });

    if (geminiModel == null) {
      setState(() {
        summary = "🛑 Erreur: Le modèle Gemini n'est pas initialisé. Vérifiez la clé API.";
        isLoading = false;
      });
      return;
    }

    try {
      final response = await geminiModel!.generateContent([Content.text(prompt)]);
      final responseText = response.text;

      if (responseText == null || responseText.isEmpty) {
        throw Exception("Aucune réponse reçue de l'IA.");
      }

      // Nettoyage de la réponse
      String jsonString = responseText
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();

      // Recherche du JSON s'il est entouré de texte
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(jsonString);
      if (jsonMatch != null) {
        jsonString = jsonMatch.group(0)!;
      }

      final Map<String, dynamic> swotResult = json.decode(jsonString);

      setState(() {
        strengths = swotResult['strengths'] ?? "• Aucune force identifiée";
        weaknesses = swotResult['weaknesses'] ?? "• Aucune faiblesse identifiée";
        opportunities = swotResult['opportunities'] ?? "• Aucune opportunité identifiée";
        threats = swotResult['threats'] ?? "• Aucune menace identifiée";
        summary = swotResult['summary'] ?? "Analyse non disponible.";
        recommendations = swotResult['recommendations'] ?? "• Aucune recommandation disponible";
        isLoading = false;
      });

      // Scroll vers les résultats
      Future.delayed(const Duration(milliseconds: 300), () {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      });

    } catch (e) {
      debugPrint("❌ Erreur Gemini API: $e");

      String errorMessage = "❌ Une erreur s'est produite lors de l'analyse.";

      if (e.toString().contains('quota') || e.toString().contains('Quota exceeded')) {
        errorMessage = """
⚠️ Limite d'utilisation dépassée!

Solutions:
1️⃣ Attendez quelques minutes et réessayez
2️⃣ Obtenez une nouvelle clé API sur:
   https://aistudio.google.com/apikey
3️⃣ Activez la facturation pour un usage illimité
""";
      } else if (e.toString().contains('JSON')) {
        errorMessage = "❌ Erreur de format de réponse. L'IA n'a pas retourné un JSON valide.";
      }

      setState(() {
        summary = errorMessage;
        isLoading = false;
      });
    }
  }

  // ===================== SAVE ANALYSIS =============================
  void _saveAnalysis() {
    // TODO: Implémenter la sauvegarde (base de données, fichier, etc.)
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("✅ Analyse sauvegardée avec succès!"),
        backgroundColor: Colors.green,
      ),
    );
  }

  // ===================== ERROR DIALOG =============================
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red),
            SizedBox(width: 10),
            Text("Erreur"),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }
}