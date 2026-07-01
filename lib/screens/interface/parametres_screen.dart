import 'package:flutter/material.dart';

class ParametersScreen extends StatelessWidget {
  const ParametersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color darkBackgroundColor = Color(0xFF1E2130); // Arrière-plan sombre principal
    const Color parametersPrimaryColor = Color(0xFFB0BEC5); // Couleur d'accentuation (gris-bleu clair)

    return Scaffold(
      backgroundColor: darkBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Alignement LTR
          children: [
            // --- Barre de titre et bouton Retour ---
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                  onPressed: () {
                    Navigator.pop(context); // Retour à l'écran précédent
                  },
                ),
                const SizedBox(width: 15),
                const Text(
                  "Paramètres du Système",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 5),
            const Text(
              "Configuration et ajustement des règles de gestion et de sécurité dans SmartStock",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 30),

            // 1. Paramètres Généraux
            _buildSettingsCategory(
              context,
              title: "⚙️ Paramètres Généraux du Système",
              color: parametersPrimaryColor,
              settings: [
                _SettingsItem(title: "Paramètres de l'Organisation", icon: Icons.business, color: parametersPrimaryColor),
                _SettingsItem(title: "Date, Heure et Langue", icon: Icons.language, color: parametersPrimaryColor),
                _SettingsItem(title: "Configuration des Notifications", icon: Icons.notifications_active, color: parametersPrimaryColor),
                _SettingsItem(title: "Gestion des Sauvegardes", icon: Icons.backup, color: parametersPrimaryColor),
              ],
            ),

            const SizedBox(height: 30),

            // 2. Sécurité et Permissions
            _buildSettingsCategory(
              context,
              title: "🛡️ Sécurité et Gestion des Utilisateurs",
              color: parametersPrimaryColor,
              settings: [
                _SettingsItem(title: "Gestion des Utilisateurs et des Rôles", icon: Icons.group, color: parametersPrimaryColor),
                _SettingsItem(title: "Permissions d'Accès", icon: Icons.lock_open, color: parametersPrimaryColor),
                _SettingsItem(title: "Paramètres de Connexion", icon: Icons.vpn_key, color: parametersPrimaryColor),
              ],
            ),

            const SizedBox(height: 30),

            // 3. Personnalisation et Apparence
            _buildSettingsCategory(
              context,
              title: "🎨 Personnalisation et Apparence",
              color: parametersPrimaryColor,
              settings: [
                _SettingsItem(title: "Gestion des Thèmes et Couleurs", icon: Icons.color_lens, color: parametersPrimaryColor),
                _SettingsItem(title: "Modification du Menu Principal", icon: Icons.menu, color: parametersPrimaryColor),
                _SettingsItem(title: "Gestion des Modèles (Factures/Rapports)", icon: Icons.description, color: parametersPrimaryColor),
              ],
            ),

            const SizedBox(height: 30),

            // 4. 🗂️ Paramètres des Modules Spécialisés
            _buildSettingsCategory(
              context,
              title: "Paramètres des Modules Spécialisés",
              color: parametersPrimaryColor,
              settings: [
                // Finance et Comptabilité (incluant Factures)
                _SettingsItem(title: "Paramètres Financiers, Comptabilité et Facturation", icon: Icons.account_balance, color: parametersPrimaryColor),
                // Inventaire
                _SettingsItem(title: "Paramètres de l'Inventaire (Stock)", icon: Icons.inventory_2, color: parametersPrimaryColor),
                // Ventes
                _SettingsItem(title: "Paramètres des Ventes", icon: Icons.shopping_cart, color: parametersPrimaryColor),
                // Achats
                _SettingsItem(title: "Paramètres des Achats", icon: Icons.local_mall, color: parametersPrimaryColor),
                // Maintenance
                _SettingsItem(title: "Paramètres de la Maintenance", icon: Icons.build, color: parametersPrimaryColor),
                // Service Après-Vente
                _SettingsItem(title: "Paramètres du Service Après-Vente (SAV)", icon: Icons.settings_applications, color: parametersPrimaryColor),
                // Litiges
                _SettingsItem(title: "Paramètres des Litiges", icon: Icons.gavel, color: parametersPrimaryColor),
                // Ressources Humaines
                _SettingsItem(title: "Paramètres des Ressources Humaines (RH)", icon: Icons.people_alt, color: parametersPrimaryColor),

                // Nouveaux Modules:
                _SettingsItem(title: "Gestion des Risques", icon: Icons.shield, color: parametersPrimaryColor),
                _SettingsItem(title: "Rapports et Analyses Stratégiques", icon: Icons.analytics, color: parametersPrimaryColor),
                _SettingsItem(title: "Qualité et Certifications", icon: Icons.check_circle, color: parametersPrimaryColor),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Construction de la Catégorie de Paramètres (Category Builder)
  // -------------------------------------------------------------------------

  Widget _buildSettingsCategory(
      BuildContext context, {
        required String title,
        required Color color,
        required List<Widget> settings,
      }) {
    const Color cardBackgroundColor = Color(0xFF282C3E);
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: cardBackgroundColor,
        borderRadius: BorderRadius.circular(15.0),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // Alignement LTR
        children: [
          Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 25),
          ...settings,
        ],
      ),
    );
  }
}

// -------------------------------------------------------------------------
// Classe d'aide pour les liens de Paramètres
// -------------------------------------------------------------------------

class _SettingsItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;

  const _SettingsItem({
    required this.title,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // TODO: Implémenter la navigation vers la sous-page de paramètres spécifique
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Navigation vers les paramètres: $title...')),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
        child: Row(
          children: [
            Icon(icon, color: Colors.white70),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color, size: 16),
          ],
        ),
      ),
    );
  }
}