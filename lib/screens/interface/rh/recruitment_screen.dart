import 'package:flutter/material.dart';
// يجب عليك تغيير هذا المسار ليتطابق مع مكان ملف شاشة تحليل CV في مشروعك
import 'package:drm_ai/screens/interface/rh/analyze_cv.dart';

class RecruitmentScreen extends StatelessWidget {
  const RecruitmentScreen({super.key});

  // يجب تعريف هذه الدوال المساعدة خارج الكلاس أو داخل كلاس يمتد من StatefulWidget
  // ولكن لغرض الكود الكامل والمعدل، سنفترض أنها موجودة هنا.
  // **ملاحظة: هذا الكود هو `StatelessWidget` ولا يسمح بتعريف الدوال المساعدة (helper methods) داخله مباشرة إذا لم تكن ثابتة (static).
  // لكن للحفاظ على السياق، سنتركها كما هي ونفترض أنها جزء من الكلاس.**

  @override
  Widget build(BuildContext context) {
    // Couleurs Adoptées
    const Color darkBackgroundColor = Color(0xFF0A192F); // Fond sombre
    const Color cardColor = Color(0xFF172A45); // Couleur des cartes d'étapes
    const Color accentColor = Color(0xFF20B2AA); // Couleur d'accentuation (Teal)
    const Color secondaryTextColor = Color(0xFF8899A6);

    return Scaffold(
      backgroundColor: darkBackgroundColor,

      appBar: AppBar(
        backgroundColor: darkBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          "Recrutement et Sélection",
          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
        ),
        actions: [

          // 1. الزر الجديد: Analyser CV (AI)
          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: ElevatedButton.icon(
              onPressed: () {
                // الانتقال إلى شاشة تحليل CV
                Navigator.of(context).push(
                  MaterialPageRoute(
                    // يجب أن يكون اسم الكلاس AnalyzeCvScreen في ملف analyse_cv.dart
                    builder: (context) => const AnalyzeCvScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.psychology_outlined, color: Colors.white),
              label: const Text("Analyser CV (AI)", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5C6BC0), // لون مميز للذكاء الاصطناعي (مثل الأزرق الفاتح)
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              ),
            ),
          ),

          // 2. الزر القديم: Ajouter un nouveau poste
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: ElevatedButton.icon(
              onPressed: () {
                // Logique pour "Création et publication des offres d’emploi"
              },
              icon: const Icon(Icons.add_circle_outline_rounded, color: Colors.white),
              label: const Text("Ajouter un nouveau poste", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              ),
            ),
          )
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre Principal
            const Text(
              "Indicateurs et Performance du Processus de Recrutement",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 25),

            // 1. Statistiques Clés (KPIs)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatCard("Total Demandes Reçues", "1,250", "Depuis le début de l'année", Icons.inbox_rounded, Colors.teal, darkBackgroundColor),
                const SizedBox(width: 25),
                _buildStatCard("Temps Moyen d'Embauche", "28 jours", "Objectif : 20 jours", Icons.timer_outlined, Colors.purple, darkBackgroundColor),
                const SizedBox(width: 25),
                _buildStatCard("Postes Vacants Actifs", "8", "3 en Ventes, 5 en Logistique", Icons.work_history_rounded, Colors.orange, darkBackgroundColor),
                const SizedBox(width: 25),
                _buildStatCard("Coût par Embauche", "1200 DA", "Par nouvel employé", Icons.attach_money_rounded, Colors.green, darkBackgroundColor),
              ],
            ),
            const SizedBox(height: 50),

            // 2. Étapes du Processus de Recrutement (Pipeline)
            const Text(
              "Suivi des Étapes du Recrutement (Pipeline)",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 25),

            _buildRecruitmentPipeline(cardColor, secondaryTextColor),

            const SizedBox(height: 50),

            // 3. Rapport Rapide (Reporting and Alerts)
            _buildAlertCard("Revue des candidatures incomplètes", "15 candidatures nécessitent une évaluation initiale et 3 offres sont en attente d'approbation du manager.", Icons.person_search_rounded, Colors.red.shade400, cardColor),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // Fonctions دالة _buildStatCard (يجب أن تكون موجودة في الكلاس أو خارجه)
  // --------------------------------------------------

  Widget _buildStatCard(String title, String value, String subtitle, IconData icon, Color iconColor, Color bgColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: Colors.white, // Carte blanche
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.w600)),
                Icon(icon, color: iconColor, size: 30),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              value,
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.grey.shade900),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: iconColor.withOpacity(0.8), fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // دالة _buildRecruitmentPipeline
  // --------------------------------------------------

  Widget _buildRecruitmentPipeline(Color cardColor, Color secondaryTextColor) {
    final List<Map<String, dynamic>> pipelineStages = [
      {"name": "Analyse des Besoins", "count": 8, "icon": Icons.analytics_rounded, "color": Colors.blue}, // 1. Analyse des besoins
      {"name": "Publication des Offres", "count": 5, "icon": Icons.public_rounded, "color": Colors.teal}, // 2. Publication
      {"name": "Gestion des Candidatures", "count": 125, "icon": Icons.archive_rounded, "color": Colors.amber}, // 3. Candidatures
      {"name": "Tri & Évaluation", "count": 45, "icon": Icons.filter_alt_rounded, "color": Colors.deepOrange}, // 4. Tri & évaluation
      {"name": "Entretiens & Tests", "count": 22, "icon": Icons.groups_rounded, "color": Colors.pink}, // 5. Entretiens
      {"name": "Sélection et Décision", "count": 3, "icon": Icons.check_circle_rounded, "color": Colors.green}, // 6. Décision
      {"name": "Pré-Intégration", "count": 1, "icon": Icons.login_rounded, "color": Colors.purple}, // 7. Intégration
      {"name": "Rapports", "count": 0, "icon": Icons.assessment_rounded, "color": Colors.cyan}, // 8. Reporting
    ];

    return Wrap(
      spacing: 20, // Espace horizontal
      runSpacing: 20, // Espace vertical
      children: pipelineStages.map((stage) {
        return SizedBox(
          width: 300, // Largeur fixe pour chaque carte
          child: _buildStageCard(
            stage['name'] as String,
            stage['count'] as int,
            stage['icon'] as IconData,
            stage['color'] as Color,
            cardColor,
            secondaryTextColor,
          ),
        );
      }).toList(),
    );
  }

  // --------------------------------------------------
  // دالة _buildStageCard
  // --------------------------------------------------

  Widget _buildStageCard(String title, int count, IconData icon, Color color, Color cardColor, Color secondaryTextColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
              ),
              Icon(icon, color: color, size: 28),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            count.toString(),
            style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 5),
          Text(
            (count == 125) ? "Candidatures en cours de révision" : (count > 0 ? "Actions nécessitant votre attention" : "Aucun élément"),
            style: TextStyle(fontSize: 13, color: secondaryTextColor),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // دالة _buildAlertCard
  // --------------------------------------------------

  Widget _buildAlertCard(String title, String subtitle, IconData icon, Color color, Color cardColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color, width: 2),
          boxShadow: [BoxShadow(color: color.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))]
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.blueGrey.shade300, fontSize: 13),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
                backgroundColor: color,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
            ),
            child: const Text("Accéder", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}