import 'package:flutter/material.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Couleurs Adoptées
    const Color darkBackgroundColor = Color(0xFF0A192F);
    const Color cardColor = Color(0xFF172A45);
    const Color accentColor = Color(0xFF00ADB5); // Couleur d'accentuation pour l'Onboarding (Cyan/Teal)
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
          "Intégration et Orientation des Nouveaux Employés (Onboarding)",
          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre Principal
            const Text(
              "Suivi et Gestion du Processus d'Intégration",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 5),
            Text(
              "Une liste de contrôle pour assurer une transition en douceur vers des employés productifs.",
              style: TextStyle(fontSize: 15, color: secondaryTextColor),
            ),
            const SizedBox(height: 30),

            // 1. Tableau de Statistiques des Nouveaux Employés (KPIs)
            IntrinsicHeight( // 💡 Solution pour éviter l'Overflow en Row
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch, // S'assurer que les cartes prennent la même hauteur
                children: [
                  _buildStatCard("En cours d'Intégration", "7", "Moins de 30 jours dans l'entreprise", Icons.pending_actions_rounded, accentColor),
                  const SizedBox(width: 25),
                  _buildStatCard("Fin de Période d'Essai Proche", "4", "Dans les deux prochaines semaines", Icons.alarm_on_rounded, Colors.orange),
                  const SizedBox(width: 25),
                  _buildStatCard("Satisfaction Moyenne Onboarding", "4.5/5", "D'après les sondages du mois dernier", Icons.sentiment_satisfied_alt_rounded, Colors.green),
                ],
              ),
            ),
            const SizedBox(height: 50),

            // 2. Liste de Contrôle des Tâches d'Intégration (Checklist Workflow)
            const Text(
              "Les Quatre Étapes Principales de l'Intégration",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 20),

            _buildOnboardingChecklist(cardColor, accentColor, secondaryTextColor),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // Fonctions d'aide à la construction des éléments
  // --------------------------------------------------

  // Carte de Statistiques (KPIs)
  Widget _buildStatCard(String title, String value, String subtitle, IconData icon, Color iconColor) {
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
          mainAxisAlignment: MainAxisAlignment.spaceBetween, // Utiliser MainAxisAlignment.spaceBetween
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 28),
                ),
              ],
            ),
            // Utilisation de SizedBox(height: 15) pour l'espacement
            const SizedBox(height: 15),
            Text(
              value,
              style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.grey.shade900),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: iconColor.withOpacity(0.8), fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  // Construction de la liste des étapes interactives
  Widget _buildOnboardingChecklist(Color cardColor, Color accentColor, Color secondaryTextColor) {
    // Représentation des quatre étapes sous forme de tâches
    final List<Map<String, dynamic>> stages = [
      {
        "title": "1. Tâches Administratives et Préparatoires (Avant J-1)",
        "tasks": [
          "Préparation du dossier électronique (SIRH) [Complété]",
          "Création et activation des comptes (IT)",
          "Préparation du poste de travail et des équipements",
          "Envoi de notifications aux départements concernés (IT/Finance)",
          "Préparation du kit de bienvenue et des documents d'orientation",
        ],
        "progress": 3 / 5, // Exemple: 3 tâches sur 5 complétées
      },
      {
        "title": "2. Orientation et Présentation de l'Entreprise (Jour J / Jour 1)",
        "tasks": [
          "Accueil officiel par le responsable RH",
          "Visite guidée des locaux de l'entreprise",
          "Présentation des règles et de la culture organisationnelle",
          "Examen et signature des documents contractuels et des avantages",
        ],
        "progress": 4 / 4, // Exemple: Complété
      },
      {
        "title": "3. Intégration dans l'Équipe (Les premières semaines)",
        "tasks": [
          "Nomination du 'Partenaire' (Buddy/Mentor)",
          "Établissement du plan de 90 jours et des objectifs initiaux",
          "Planification des réunions de suivi régulières",
          "Présentation officielle à l'équipe et au manager direct",
        ],
        "progress": 2 / 4,
      },
      {
        "title": "4. Suivi et Évaluation (Post-Intégration)",
        "tasks": [
          "Envoi du questionnaire de satisfaction après la première semaine",
          "Planification de l'évaluation de la période d'essai",
          "Liaison du dossier de l'employé au plan de formation et de développement",
        ],
        "progress": 0 / 3,
      },
    ];

    return Column(
      children: stages.map((stage) {
        return _buildStageCard(
          stage['title'] as String,
          stage['tasks'] as List<String>,
          stage['progress'] as double,
          cardColor,
          accentColor,
          secondaryTextColor,
        );
      }).toList(),
    );
  }

  // Construction de la carte d'étape d'intégration (Phase Card)
  Widget _buildStageCard(String title, List<String> tasks, double progress, Color cardColor, Color accentColor, Color secondaryTextColor) {
    int completedTasks = (progress * tasks.length).round();

    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre et Progression
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                Text(
                  "${completedTasks}/${tasks.length} tâches complétées",
                  style: TextStyle(fontSize: 14, color: accentColor, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Barre de Progression
            LinearProgressIndicator(
              value: progress,
              backgroundColor: secondaryTextColor.withOpacity(0.3),
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 20),

            // Liste des Tâches Détaillées
            ...tasks.map((task) {
              final bool isCompleted = tasks.indexOf(task) < completedTasks;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: Row(
                  children: [
                    Icon(
                      isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                      color: isCompleted ? Colors.green.shade400 : secondaryTextColor,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        task,
                        style: TextStyle(
                            color: isCompleted ? Colors.white70 : Colors.white,
                            fontSize: 15,
                            decoration: isCompleted ? TextDecoration.lineThrough : null,
                            decorationColor: Colors.white54
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 10),
            Center(
              child: TextButton.icon(
                onPressed: () {},
                icon: Icon(Icons.edit_note_rounded, color: accentColor),
                label: Text("Mettre à jour le statut d'intégration", style: TextStyle(color: accentColor, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}