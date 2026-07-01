import 'package:flutter/material.dart';
import 'package:drm_ai/screens/interface/rh/training_screen.dart';
import '../../screens/interface/rh/personnel_administration_screen.dart'; // ⬅️ Importation ajoutée
import '../../screens/interface/rh/recruitment_screen.dart';
import '../../screens/interface/rh/onboarding_screen.dart';
import '../../screens/interface/rh/training_screen.dart';
// Définition de la liste des 9 sous-modules de l'unité RH
// Chaque section représente une unité cliquable
final List<Map<String, dynamic>> rhSubModules = [
  {
    "title_ar": "إدارة الموظفين",
    "title_fr": "Administration du personnel",
    "icon": Icons.assignment_ind_rounded,
    "color": Colors.indigo.shade400,
    "page": const PersonnelAdministrationScreen(), // ⬅️ Mise à jour ici
  },
  {
    "title_ar": "التوظيف والاختيار",
    "title_fr": "Recrutement & Sélection",
    "icon": Icons.person_add_alt_1_rounded,
    "color": Colors.teal.shade400,
    "page": const RecruitmentScreen(),
  },
  {
    "title_ar": "التدريب والتطوير",
    "title_fr": "Formation & Développement",
    "icon": Icons.school_rounded,
    "color": Colors.purple.shade400,
    "page": const OnboardingScreen(),
  },
  {
    "title_ar": "التقييم والأداء",
    "title_fr": "Évaluation & Performance",
    "icon": Icons.trending_up_rounded,
    "color": Colors.orange.shade400,
    "page": const TrainingScreen()
  },
  {
    "title_ar": "الرواتب والأجور",
    "title_fr": "Paie & Rémunération",
    "icon": Icons.payment_rounded,
    "color": Colors.green.shade400,
    "page": const Placeholder(child: Center(child: Text("Page de Paie"))),
  },
  {
    "title_ar": "الصحة والسلامة والرفاهية",
    "title_fr": "Santé, Sécurité & Bien-être",
    "icon": Icons.safety_divider_rounded,
    "color": Colors.cyan.shade400,
    "page": const Placeholder(child: Center(child: Text("Page de Sécurité"))),
  },
  {
    "title_ar": "العلاقات الاجتماعية والتواصل",
    "title_fr": "Relations sociales & Communication",
    "icon": Icons.forum_rounded,
    "color": Colors.red.shade400,
    "page": const Placeholder(child: Center(child: Text("Page des Relations"))),
  },
  {
    "title_ar": "إدارة المسار المهني",
    "title_fr": "Gestion de la carrière",
    "icon": Icons.work_history_rounded,
    "color": Colors.blueGrey.shade400,
    "page": const Placeholder(child: Center(child: Text("Page de Gestion de Carrière"))),
  },
  {
    "title_ar": "التقارير والمؤشرات (KPIs)",
    "title_fr": "Reporting & Indicateurs RH",
    "icon": Icons.bar_chart_rounded,
    "color": Colors.pink.shade400,
    "page": const Placeholder(child: Center(child: Text("Page de Rapports"))),
  },
];


class RhScreen extends StatelessWidget {
  const RhScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color rhBackgroundColor = Color(0xFF0A192F); // Fond sombre et professionnel
    const Color cardColor = Color(0xFF172A45); // Couleur des cartes
    const Color secondaryTextColor = Color(0xFF8899A6);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Module des Ressources Humaines (RH)", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        backgroundColor: rhBackgroundColor,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      backgroundColor: rhBackgroundColor,

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Tableau de Bord des Ressources Humaines",
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              "Accès rapide aux neuf sous-modules RH.",
              style: TextStyle(
                fontSize: 16,
                color: secondaryTextColor,
              ),
            ),
            const SizedBox(height: 40),

            // 1. Grille des sous-modules (Grid of 9 Sub-Modules)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, // 3 colonnes
                  crossAxisSpacing: 30, // Espacement plus grand entre les colonnes
                  mainAxisSpacing: 30, // Espacement plus grand entre les lignes
                  childAspectRatio: 2.2 / 1 // Cartes relativement larges
              ),
              itemCount: rhSubModules.length,
              itemBuilder: (context, index) {
                final module = rhSubModules[index];
                return _buildRhSubModuleCard(
                  context,
                  module['title_fr'] as String, // Utilisation de l'Anglais pour le titre principal
                  module['title_ar'] as String, // Utilisation de l'Arabe pour le titre secondaire
                  module['icon'] as IconData,
                  module['color'] as Color,
                  cardColor,
                  module['page'] as Widget,
                );
              },
            ),

            const SizedBox(height: 50),

            // 2. Carte d'Alertes (Critical Alerts)
            _buildContractAlertCard(cardColor, secondaryTextColor),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // Fonctions d'aide pour les cartes et le design
  // --------------------------------------------------

  Widget _buildRhSubModuleCard(
      BuildContext context,
      String titleFr, // Le titre principal (Français)
      String titleAr, // Le titre secondaire (Arabe)
      IconData icon,
      Color color,
      Color cardColor,
      Widget page,
      ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => page),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: color.withOpacity(0.3), width: 1),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))]
        ),
        child: Row(
          children: [
            // L'icône circulaire attrayante
            Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2)
                ),
                child: Icon(icon, size: 30, color: color)
            ),
            const SizedBox(width: 15),
            // Les titres (Français et Arabe)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    titleFr,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    titleAr,
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.blueGrey.shade300,
                        fontStyle: FontStyle.italic
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Color(0xFF8899A6)),
          ],
        ),
      ),
    );
  }


  Widget _buildContractAlertCard(Color cardColor, Color secondaryTextColor) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.red.shade700, width: 2),
          boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 8))]
      ),
      child: Row(
        children: [
          Icon(Icons.gavel_rounded, color: Colors.red.shade400, size: 35),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Actions RH Urgentes",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 5),
                Text(
                  "À examiner : 4 demandes de congé en attente, 3 employés terminant leur période d'essai, et 1 contrat arrivant à expiration.",
                  style: TextStyle(color: secondaryTextColor, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
            ),
            child: const Text("Examiner les Actions (8)", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}