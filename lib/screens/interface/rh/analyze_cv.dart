// lib/screens/analyse_cv.dart

import 'package:flutter/material.dart';
import 'dart:math'; // Pour ajouter des nombres aléatoires dans les données simulées

// ------------------------------------------------------------------
// Modèle de données simulées (Mock Data Model)
// ------------------------------------------------------------------
class CvAnalysisResult {
  final String candidateName;
  final double matchingScore; // 0.0 to 1.0
  final String extractedExperience;
  final List<String> extractedSkills;
  final List<String> missingRequirements; // Nouvelle fonctionnalité: Exigences manquantes

  CvAnalysisResult({
    required this.candidateName,
    required this.matchingScore,
    required this.extractedExperience,
    required this.extractedSkills,
    this.missingRequirements = const [],
  });
}

// ------------------------------------------------------------------
// Écran Principal (Recruitment Analysis Screen)
// ------------------------------------------------------------------
class AnalyzeCvScreen extends StatefulWidget {
  const AnalyzeCvScreen({super.key});

  @override
  State<AnalyzeCvScreen> createState() => _AnalyzeCvScreenState();
}

class _AnalyzeCvScreenState extends State<AnalyzeCvScreen> with SingleTickerProviderStateMixin {
  String? _pickedFileName;
  CvAnalysisResult? _analysisResult;
  bool _isLoading = false;
  double _uploadProgress = 0.0; // État pour la barre de progression du téléchargement

  // 🎨 Couleurs utilisées dans l'interface
  final Color primaryColor = const Color(0xFF202C39); // Couleur de fond sombre
  final Color cardColor = const Color(0xFF172A45);   // Couleur des cartes
  final Color accentColor = const Color(0xFF4CAF50);  // Couleur verte distinctive (Succès)
  final Color failColor = const Color(0xFFE57373);   // Couleur d'échec/Manque

  // Contrôleur de texte pour la description du poste
  final TextEditingController _jobDescriptionController = TextEditingController(
    text: "Responsable logistique avec 3 ans d'expérience en WMS et gestion des stocks. Doit avoir des connaissances en Flutter.",
  );

  @override
  void dispose() {
    _jobDescriptionController.dispose();
    super.dispose();
  }

  // Simulation du processus de sélection du fichier CV
  void _pickCVFile() async {
    if (_jobDescriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez d'abord entrer la description du poste pour la comparaison.", textAlign: TextAlign.right)),
      );
      return;
    }

    // Simulation du processus de téléchargement
    setState(() {
      _pickedFileName = "CV_Ahmed_Benali_${Random().nextInt(100)}.pdf";
      _analysisResult = null;
      _uploadProgress = 0.0;
    });

    // Simulation de la barre de progression du téléchargement
    for (int i = 0; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 100));
      setState(() {
        _uploadProgress = i / 10;
      });
    }

    _analyzeCV();
  }

  // Simulation de l'analyse du CV par l'IA
  void _analyzeCV() async {
    if (_pickedFileName == null) return;

    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(seconds: 4)); // Simulation d'un traitement plus long

    setState(() {
      _isLoading = false;
      _analysisResult = CvAnalysisResult(
        candidateName: "Ahmed Benali",
        extractedExperience: "3 ans en tant que 'Responsable des opérations' dans le secteur de la logistique, avec expertise en gestion des fournisseurs et systèmes ERP. Axé sur l'amélioration de l'efficacité de la chaîne d'approvisionnement de 15%.",
        extractedSkills: ['Gestion des stocks (WMS)', 'Flutter/Dart', 'Analyse de données', 'Systèmes ERP', 'Gestion de projet'],
        matchingScore: 0.78, // 78% de correspondance
        missingRequirements: ["Expérience directe en direction d'équipe logistique", "N'a mentionné aucun projet Flutter réel"],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Champ de saisie de la description du poste
            _buildJobDescriptionInput(),
            const SizedBox(height: 25),

            // 2. Bouton de téléchargement du fichier avec barre de progression
            _buildUploadButton(),
            const SizedBox(height: 30),

            // 3. Affichage de l'état de chargement/analyse
            if (_isLoading) _buildLoadingIndicator(),

            // 4. Affichage des résultats d'analyse détaillés
            if (_analysisResult != null && !_isLoading)
              _buildAnalysisResultTabs(_analysisResult!),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // Composants de l'interface
  // ------------------------------------------------------------------

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: primaryColor,
      elevation: 0,
      title: const Text(
        "AI CV Analyst 🤖", // Le nom de l'application reste en anglais (ou peut être traduit si vous préférez)
        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w600),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.settings, color: Colors.white70),
          onPressed: () {
            // TODO: Ouvrir les paramètres de l'IA (ex: modèle d'IA utilisé)
          },
        ),
        const SizedBox(width: 10),
      ],
    );
  }

  Widget _buildJobDescriptionInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Définir la Description du Poste (Job Description)",
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _jobDescriptionController,
          maxLines: 4,
          style: const TextStyle(color: Colors.white),
          textAlign: TextAlign.right,
          decoration: InputDecoration(
            hintText: "Entrez la description du poste pour la comparaison (Requis)",
            hintStyle: const TextStyle(color: Colors.white54),
            filled: true,
            fillColor: cardColor,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: accentColor, width: 2)),
            prefixIcon: const Icon(Icons.description, color: Colors.white54),
          ),
        ),
      ],
    );
  }

  Widget _buildUploadButton() {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: _pickCVFile,
          icon: Icon(
              _pickedFileName != null ? Icons.file_present_rounded : Icons.cloud_upload_outlined,
              color: Colors.white
          ),
          label: Text(
            _pickedFileName ?? 'Cliquez ici pour télécharger le CV (PDF/DOCX)',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _pickedFileName != null ? Colors.blueAccent : accentColor,
            minimumSize: const Size(double.infinity, 60),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 8,
          ),
        ),
        if (_pickedFileName != null && _uploadProgress < 1.0 && !_isLoading)
          Padding(
            padding: const EdgeInsets.only(top: 10.0),
            child: LinearProgressIndicator(
              value: _uploadProgress,
              backgroundColor: cardColor,
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),
      ],
    );
  }

  Widget _buildLoadingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const CircularProgressIndicator(color: Colors.blueGrey),
          const SizedBox(width: 20),
          Expanded(
            child: Text(
              'Analyse en cours : $_pickedFileName ... Le traitement par l\'IA peut prendre quelques secondes.',
              style: const TextStyle(color: Colors.white70, fontSize: 15),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // Widget d'affichage des résultats mis à jour (avec TabBar)
  // ------------------------------------------------------------------

  Widget _buildAnalysisResultTabs(CvAnalysisResult result) {
    return DefaultTabController(
      length: 3, // Correspondance, Compétences, Expérience/Manque
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Résultats de l'Analyse du CV",
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: TabBar(
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: accentColor.withOpacity(0.5),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white54,
              tabs: const [
                Tab(icon: Icon(Icons.star, size: 20), text: 'Match'), // Correspondance
                Tab(icon: Icon(Icons.psychology, size: 20), text: 'Compétences'),
                Tab(icon: Icon(Icons.report_problem, size: 20), text: 'Manque'), // Exigences manquantes
              ],
            ),
          ),
          const SizedBox(height: 15),

          Container(
            height: 400, // Hauteur fixe pour l'affichage du contenu dans le TabBarView
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(15),
            ),
            child: TabBarView(
              children: [
                // 1. Écran de Correspondance (Match)
                _buildMatchingTab(result),

                // 2. Écran des Compétences
                _buildSkillsTab(result),

                // 3. Écran des Exigences Manquantes
                _buildMissingTab(result),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Écran de Correspondance
  Widget _buildMatchingTab(CvAnalysisResult result) {
    return Padding(
      padding: const EdgeInsets.all(25.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                  'Candidat: ${result.candidateName}',
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)
              ),
              _buildCircularScore(result.matchingScore), // Indicateur de correspondance circulaire
            ],
          ),
          const Divider(color: Colors.white24, height: 30),

          _buildInfoSection(
              'Expérience Extraite',
              result.extractedExperience,
              Icons.work_history
          ),
          const SizedBox(height: 20),

          Text(
            'Date d\'Analyse: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
            style: const TextStyle(color: Colors.white70, fontSize: 13, fontStyle: FontStyle.italic),
            textAlign: TextAlign.right,
          ),
        ],
      ),
    );
  }

  // Écran des Compétences
  Widget _buildSkillsTab(CvAnalysisResult result) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSkillsSection('Compétences Clés Extraites', result.extractedSkills, Icons.verified),
          const SizedBox(height: 20),
          const Text(
            'Catégorisation des Compétences:',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          // Ajout de widget pour expliquer la catégorisation des compétences
          _buildSkillCategoryRow(Icons.check_circle_outline, 'Correspondent à la description', accentColor),
          _buildSkillCategoryRow(Icons.star_border, 'Compétences supplémentaires', Colors.blueGrey),
        ],
      ),
    );
  }

  // Écran des Exigences Manquantes
  Widget _buildMissingTab(CvAnalysisResult result) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Exigences Manquantes du Poste (Points faibles):',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          result.missingRequirements.isEmpty
              ? Center(
            child: Text('Aucune exigence manquante majeure trouvée.', style: TextStyle(color: accentColor)),
          )
              : ListView.builder(
            shrinkWrap: true,
            itemCount: result.missingRequirements.length,
            itemBuilder: (context, index) {
              return ListTile(
                leading: Icon(Icons.highlight_off, color: failColor),
                title: Text(
                  result.missingRequirements[index],
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.right,
                ),
              );
            },
          ),
          const Divider(color: Colors.white24, height: 20),
          const Text(
            'Attention: Le CV doit être révisé manuellement pour s\'assurer de l\'exactitude de cette analyse.',
            style: TextStyle(color: Colors.redAccent, fontSize: 13, fontStyle: FontStyle.italic),
            textAlign: TextAlign.right,
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // Widgets Communs
  // ------------------------------------------------------------------

  Widget _buildCircularScore(double score) {
    final int percentage = (score * 100).toInt();
    // Détermination de la couleur de la barre de progression en fonction du score
    Color scoreColor = score >= 0.8 ? accentColor : (score >= 0.5 ? Colors.orange : failColor);

    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: score),
            duration: const Duration(seconds: 1),
            builder: (context, value, child) {
              return CircularProgressIndicator(
                value: value,
                strokeWidth: 8,
                backgroundColor: Colors.white12,
                valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
              );
            },
          ),
          Text(
            '$percentage%',
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, String content, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.blueGrey, size: 20),
            const SizedBox(width: 10),
            Text(title, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF0F1E31), // Couleur légèrement plus foncée pour le fond
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(content, style: const TextStyle(color: Colors.white, fontSize: 14)),
        ),
      ],
    );
  }

  Widget _buildSkillsSection(String title, List<String> skills, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.blueGrey, size: 20),
            const SizedBox(width: 10),
            Text(title, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: skills.map((skill) => Chip(
            label: Text(skill, style: const TextStyle(color: Colors.white, fontSize: 12)),
            backgroundColor: const Color(0xFF0F1E31),
            avatar: Icon(Icons.check, size: 18, color: accentColor), // Ajout d'une icône de vérification
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: accentColor.withOpacity(0.5)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 0),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildSkillCategoryRow(IconData icon, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Text(text, style: TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}