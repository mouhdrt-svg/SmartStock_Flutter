import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

// Définition des couleurs (Rappel)
const Color kDarkBackground = Color(0xFF1E4646);
const Color kCardColor = Color(0xFF2B5353);
const Color kPrimaryAccent = Color(0xFF4CAF50); // Vert
const Color kTextWhite = Colors.white;
const Color kTextMuted = Colors.white70;

class CrmDashboardScreen extends StatelessWidget {
  const CrmDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDarkBackground,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Titre et bouton de retour
            _buildHeader(context),
            const SizedBox(height: 30),

            // 2. Métriques Principales (KPIs)
            _buildKpiRow(),
            const SizedBox(height: 30),

            // 3. Pipeline des Ventes et Tâches Urgentes (IntrinsicHeight pour l'égalité de hauteur)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch, // Important pour remplir la hauteur
                children: [
                  Expanded(flex: 3, child: _buildSalesPipelineCard()),
                  const SizedBox(width: 25),
                  Expanded(flex: 2, child: _buildDailyTasksCard()),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // 4. Prévisions Intelligentes et Interactions d'Équipe (IntrinsicHeight)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch, // Important pour remplir la hauteur
                children: [
                  Expanded(flex: 2, child: _buildAIPredictionsCard()),
                  const SizedBox(width: 25),
                  Expanded(flex: 1, child: _buildTeamPerformanceCard()),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // 5. Analyse des Revenus Mensuels et Meilleurs Clients (IntrinsicHeight)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch, // Important pour remplir la hauteur
                children: [
                  Expanded(flex: 2, child: _buildMonthlyRevenueCard()),
                  const SizedBox(width: 25),
                  Expanded(flex: 1, child: _buildTopClientsCard()),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // --- 1. Construction de l'en-tête, du bouton de retour et des actions ---
  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            // ⬅️ Bouton de retour
            IconButton(
              // Inverser l'icône de retour pour le contexte LTR/FR
              icon: const Icon(Icons.arrow_back, color: kTextWhite, size: 28),
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('⚠️ Pour revenir, cliquez sur "Tableau de Bord" dans le menu latéral.'))
                  );
                }
              },
            ),
            const SizedBox(width: 15),
            const Text(
              "Tableau de Bord - Gestion de la Relation Client",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: kTextWhite),
            ),
          ],
        ),
        Row(
          children: [
            _buildDateDisplay(),
            const SizedBox(width: 20),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add, color: kDarkBackground),
              label: const Text("Nouvelle Affaire", style: TextStyle(color: kDarkBackground, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryAccent,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // --- Affichage de la date actuelle (avec le design de l'image) ---
  Widget _buildDateDisplay() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: const Text(
        "Novembre 2025",
        style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }

  // --- 📈 Ligne des Métriques Principales (KPIs) ---
  Widget _buildKpiRow() {
    return Row(
      children: [
        _buildKpiCard("Revenus Totaux Estimés", "\$245,700", "+12.5% ce mois-ci", Icons.trending_up, Colors.cyan),
        const SizedBox(width: 20),
        _buildKpiCard("Taux de Clôture", "45%", "Supérieur à l'objectif", Icons.check_circle_outline, kPrimaryAccent),
        const SizedBox(width: 20),
        _buildKpiCard("Nouvelles Opportunités (30 jours)", "78", "+15 cette semaine", Icons.person_add_alt_1, Colors.orange),
      ],
    );
  }

  // --- 🃏 Construction d'une carte KPI individuelle ---
  Widget _buildKpiCard(String title, String value, String subtitle, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: kCardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Alignement LTR
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween, // Utiliser spaceBetween
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 10),
                Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
            const SizedBox(height: 15),
            Text(value, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: kTextWhite)),
            const SizedBox(height: 5),
            Text(subtitle, style: TextStyle(fontSize: 13, color: color.withOpacity(0.8))),
          ],
        ),
      ),
    );
  }

  // --- ⏏️ Pipeline des Ventes (Sales Pipeline Funnel) ---
  Widget _buildSalesPipelineCard() {
    return Container(
      padding: const EdgeInsets.all(25),
      // ⚠️ Suppression de la hauteur fixe et remplacement par Expanded
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Pipeline des Ventes (Pipeline Funnel)", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kTextWhite)),
          const SizedBox(height: 10),
          const Text("Montre la valeur des affaires à chaque étape", style: TextStyle(color: Colors.white60)),
          Expanded(
            child: Center(
              child: Text(
                "Graphique en Entonnoir (Funnel Chart)\n72% des affaires en phase de 'Qualification'",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white24, fontStyle: FontStyle.italic, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- 📅 Tâches et Rendez-vous du Jour (Daily Tasks) ---
  Widget _buildDailyTasksCard() {
    return Container(
      padding: const EdgeInsets.all(25),
      // ⚠️ Suppression de la hauteur fixe
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        // Utilisation de MainAxisSize.min pour éviter de s'étendre complètement si IntrinsicHeight fonctionne
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Tâches Urgentes d'Aujourd'hui", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kTextWhite)),
          const SizedBox(height: 20),
          _buildTaskItem("Appel de suivi avec Ali Said", "10:30 AM", Colors.red.shade400, Icons.phone_in_talk),
          _buildTaskItem("Envoyer devis à Société Rolf", "11:45 AM", Colors.blue.shade400, Icons.receipt),
          _buildTaskItem("Réunion avec le Directeur", "02:00 PM", kPrimaryAccent, Icons.groups),
          _buildTaskItem("Envoyer mailing (Laila M.)", "03:30 PM", Colors.orange.shade400, Icons.mail),
          _buildTaskItem("Mettre à jour données client (CRM-105)", "04:00 PM", Colors.purple.shade300, Icons.edit),
          _buildTaskItem("Préparer rapport de ventes", "05:00 PM", Colors.cyan.shade300, Icons.bar_chart),
          const Divider(color: Colors.white10, height: 30),
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.calendar_today_outlined, color: kTextMuted),
            label: const Text("Voir toutes les activités dans le calendrier", style: TextStyle(color: kTextMuted)),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskItem(String title, String time, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start, // Alignement LTR
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, // Alignement LTR
              children: [
                Text(title, style: const TextStyle(color: kTextWhite, fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 2),
                Text(time, style: TextStyle(color: color.withOpacity(0.8), fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 🤖 Nouvelle Section : Prévisions et Analyse Intelligente (AI) ---
  Widget _buildAIPredictionsCard() {
    return Container(
      padding: const EdgeInsets.all(25),
      // ⚠️ Suppression de la hauteur fixe
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.psychology_outlined, color: Colors.blueAccent, size: 24),
              const Text("Tableau des Prévisions Intelligentes (AI)", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kTextWhite)),
            ],
          ),
          const SizedBox(height: 20),
          _buildAIRecommendationItem("Risque de Perte Client (CRM-102)", "Probabilité 70%", Colors.redAccent, Icons.warning_amber_rounded),
          _buildAIRecommendationItem("Augmenter le Devis (Affaire Delta)", "De 5%", kPrimaryAccent, Icons.star),
          _buildAIRecommendationItem("Meilleur moment pour Contacter (Ahmed Z.)", "11:00 AM Heure Locale", Colors.cyan, Icons.schedule),
          _buildAIRecommendationItem("Prévision de Clôture pour cette semaine", "Trois affaires confirmées", Colors.amber, Icons.lock_open),
          _buildAIRecommendationItem("Produit le Plus Demandé (Q4)", "Produit 'X' à 35%", Colors.lightGreen, Icons.shopping_bag),
          const Divider(color: Colors.white10, height: 25),
          TextButton(
            onPressed: () {},
            child: const Text("Voir le Rapport Complet des Prévisions AI", style: TextStyle(color: Colors.blueAccent)),
          ),
        ],
      ),
    );
  }

  Widget _buildAIRecommendationItem(String title, String subtitle, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start, // Alignement LTR
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, // Alignement LTR
              children: [
                Text(title, style: const TextStyle(color: kTextWhite, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(color: color.withOpacity(0.8), fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 👤 Nouvelle Section : Performance des Interactions d'Équipe (Team Performance) ---
  Widget _buildTeamPerformanceCard() {
    return Container(
      padding: const EdgeInsets.all(25),
      // ⚠️ Suppression de la hauteur fixe
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Performance des Interactions d'Équipe", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kTextWhite)),
          const SizedBox(height: 15),
          _buildPerformanceMetric("Appels Planifiés", 55, Colors.cyan),
          _buildPerformanceMetric("E-mails Envoyés", 212, kPrimaryAccent),
          _buildPerformanceMetric("Affaires Clôturées (Cette Semaine)", 4, Colors.amber),
          _buildPerformanceMetric("Temps de Réponse Moyen", "2.5 heures", Colors.blueAccent),
          _buildPerformanceMetric("Visites sur Site", 8, Colors.orange),
          _buildPerformanceMetric("Total des Interactions", 320, Colors.pink),
          const Divider(color: Colors.white10, height: 25),
          TextButton(
            onPressed: () {},
            child: const Text("Comparer la performance des commerciaux", style: TextStyle(color: kTextMuted)),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceMetric(String title, dynamic value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: kTextMuted, fontSize: 15)),
          Text(value.toString(), style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }

  // --- 📊 Analyse des Revenus Mensuels (Sales Overview) ---
  Widget _buildMonthlyRevenueCard() {
    return Container(
      padding: const EdgeInsets.all(25),
      // ⚠️ Suppression de la hauteur fixe
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Évolution des Revenus Mensuels", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kTextWhite)),
          const SizedBox(height: 10),
          Expanded(
            child: Center(
              child: Text(
                "Graphique Linéaire (Line Chart) pour l'évolution des ventes\nFlChart devrait être utilisé ici",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white24, fontStyle: FontStyle.italic, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- ⭐ Meilleurs Clients (Top Clients) ---
  Widget _buildTopClientsCard() {
    return Container(
      padding: const EdgeInsets.all(25),
      // ⚠️ Suppression de la hauteur fixe
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Top 5 des Clients (par Revenu)", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kTextWhite)),
          const SizedBox(height: 15),
          _buildClientRank("1. Société Al Ofok", "\$85K", Colors.amber),
          _buildClientRank("2. Delta Services", "\$62K", Colors.white70),
          _buildClientRank("3. Groupe El Anouar", "\$44K", Colors.white70),
          _buildClientRank("4. Al-Rouad Industrielle", "\$35K", Colors.white70),
          _buildClientRank("5. Web Développement", "\$30K", Colors.white70),
          _buildClientRank("6. An-Nour Investissement", "\$25K", Colors.white70),
          _buildClientRank("7. Technologie Moderne", "\$20K", Colors.white70),
          _buildClientRank("8. Al-Faris Digital", "\$18K", Colors.white70),
          const Divider(color: Colors.white10, height: 25),
          TextButton(
            onPressed: () {},
            child: const Text("Voir la liste complète des clients", style: TextStyle(color: kPrimaryAccent)),
          ),
        ],
      ),
    );
  }

  Widget _buildClientRank(String name, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: const TextStyle(color: kTextMuted, fontSize: 15)),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
}