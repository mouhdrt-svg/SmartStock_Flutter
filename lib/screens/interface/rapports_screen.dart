import 'package:flutter/material.dart';

// ========================================================================
//  📊  Page 4: Rapports et Statistiques Avancées (Rapports Screen)
// ========================================================================
class RapportsScreen extends StatelessWidget {
  const RapportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          "Rapports et Statistiques Avancées",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0D1B2A), // Couleur de la barre foncée
        elevation: 0,
        // 🔙 Bouton de retour au tableau de bord
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 30),

            // 1. Rapports de Performance Clés
            _buildSectionTitle("📈 Rapports de Performance Clés"),
            const SizedBox(height: 15),
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _ReportCard(
                  title: "Synthèse des Ventes Mensuelles",
                  description: "Performance des ventes, tendances, et produits les plus vendus.",
                  icon: Icons.bar_chart_rounded,
                  color: Color(0xFF4CAF50), // Vert
                )),
                SizedBox(width: 20),
                Expanded(child: _ReportCard(
                  title: "Analyse des Stocks Critiques",
                  description: "Liste des articles proches du seuil de réapprovisionnement et leur coût.",
                  icon: Icons.inventory_2_outlined,
                  color: Color(0xFF1E88E5), // Bleu
                )),
                SizedBox(width: 20),
                Expanded(child: _ReportCard(
                  title: "Budget des Profits et Pertes",
                  description: "Rapport détaillé des revenus et des dépenses sur la période.",
                  icon: Icons.account_balance_wallet_outlined,
                  color: Color(0xFFE53935), // Rouge
                )),
              ],
            ),

            const SizedBox(height: 40),

            // 2. Outils d'Interaction et de Mesure (Notes et Questionnaires)
            _buildSectionTitle("📝 Outils d'Interaction et de Mesure"),
            const SizedBox(height: 15),
            _buildInteractiveTools(),

            const SizedBox(height: 40),

            // 3. Rapports de Relations Commerciales
            _buildSectionTitle("🤝 Rapports de Relations Commerciales"),
            const SizedBox(height: 15),
            _buildCommercialReports(),
          ],
        ),
      ),
    );
  }

  // Construction de l'en-tête principal
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Centre de Statistiques et d'Analyse",
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 4),
        const Text(
          "Gestion et Génération de Rapports Avancés",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ],
    );
  }

  // Fonction pour construire le titre d'une section
  Widget _buildSectionTitle(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 10.0),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0D1B2A)),
      ),
    );
  }

  // Construction de la section des outils interactifs (Notes et Questionnaires)
  Widget _buildInteractiveTools() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Carte des Notes
        Expanded(
          flex: 2,
          child: _FeatureBox(
            title: "Notes Administratives Rapides",
            subtitle: "Enregistrer et partager des notes et des tâches urgentes.",
            icon: Icons.note_add_outlined,
            color: const Color(0xFFF9A825), // Orange
            actionText: "Ouvrir le Bloc-Notes",
            onPressed: () {},
          ),
        ),
        const SizedBox(width: 20),
        // Outils de Questionnaires (Questions)
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Outils de Création de Questionnaires (Feedback Tools)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _QuestionnaireButton(
                    label: "Sondage Employés",
                    icon: Icons.people_outline,
                    color: Colors.deepPurple,
                    onPressed: () {},
                  )),
                  const SizedBox(width: 10),
                  Expanded(child: _QuestionnaireButton(
                    label: "Sondage Clients",
                    icon: Icons.handshake_outlined,
                    color: Colors.teal,
                    onPressed: () {},
                  )),
                  const SizedBox(width: 10),
                  Expanded(child: _QuestionnaireButton(
                    label: "Évaluation Fournisseurs",
                    icon: Icons.local_shipping_outlined,
                    color: Colors.indigo,
                    onPressed: () {},
                  )),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Construction de la section des rapports commerciaux
  Widget _buildCommercialReports() {
    return const Row(
      children: [
        Expanded(child: _ReportCard(
          title: "Rapports de Fidélité Client",
          description: "Taux de rétention des clients et performance des 10 meilleurs clients.",
          icon: Icons.loyalty_outlined,
          color: Colors.pink,
        )),
        SizedBox(width: 20),
        Expanded(child: _ReportCard(
          title: "Rapports de Performance Fournisseurs",
          description: "Taux de livraison à temps et comparaison des prix des fournisseurs.",
          icon: Icons.assignment_turned_in_outlined,
          color: Colors.brown,
        )),
        SizedBox(width: 20),
        Expanded(child: SizedBox()), // Pour remplir l'espace
      ],
    );
  }
}

// ========================================================================
// 🛑 Composants d'Aide (Widgets) 🛑
// ========================================================================

// 1. Carte de rapport principale
class _ReportCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  const _ReportCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // Alignement LTR
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween, // Alignement LTR
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.15),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  textAlign: TextAlign.left, // Alignement LTR
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
            textAlign: TextAlign.left, // Alignement LTR
          ),
          const SizedBox(height: 15),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.download_outlined, size: 18),
              label: const Text("Générer le Rapport"),
              style: TextButton.styleFrom(
                foregroundColor: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 2. Carte de fonctionnalité interactive (pour les Notes)
class _FeatureBox extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String actionText;
  final VoidCallback onPressed;

  const _FeatureBox({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.actionText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // Alignement LTR
        children: [
          Icon(icon, color: color, size: 36),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            textAlign: TextAlign.left, // Alignement LTR
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
            textAlign: TextAlign.left, // Alignement LTR
          ),
          const SizedBox(height: 15),
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.launch, size: 18),
              label: Text(actionText),
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 3. Bouton de Questionnaire
class _QuestionnaireButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _QuestionnaireButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label, overflow: TextOverflow.ellipsis),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.1),
        foregroundColor: color,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: color.withOpacity(0.5)),
        ),
      ),
    );
  }
}