import 'package:flutter/material.dart';

// Converti en StatefulWidget pour gérer correctement l'état du basculeur
class SecuritySettingsScreen extends StatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  State<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<SecuritySettingsScreen> {
  // Couleurs et constantes
  static const Color _primaryColor = Color(0xFF4CAF50); // Vert primaire
  static const Color _darkBgColor = Color(0xFFF4F7F9);
  static const Color _iconColor = Color(0xFF1A202C);

  // États des basculeurs
  bool _loginAlerts = true;
  bool _allowAnalytics = false;
  bool _blockPromotions = true;

  @override
  Widget build(BuildContext context) {
    // Détermination de la largeur de l'écran pour adapter le childAspectRatio
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      // L'AppBar a été retirée
      backgroundColor: _darkBgColor,
      body: SingleChildScrollView(
        // Remplacement du padding horizontal pour s'adapter au design LTR
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Alignement à gauche pour LTR
          children: [
            // Titre de l'écran
            const Text(
              "Sécurité et Confidentialité", // الأمان والخصوصية
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: _iconColor,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Gérez l'accès, la vérification et l'activité des sessions.", // إدارة الوصول، التحقق، ومراجعة نشاط الجلسات.
              style: TextStyle(fontSize: 15, color: Colors.grey),
            ),
            const Divider(height: 30, thickness: 1, color: Colors.grey),

            // 1. Actions de sécurité principales
            const Text(
              "Actions de Sécurité Rapides", // إجراءات أمنية سريعة
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _iconColor),
            ),
            const SizedBox(height: 15),
            // Passage de la largeur de l'écran pour ajuster la taille des cartes
            _buildSecurityActions(screenWidth),
            const SizedBox(height: 30),

            // 2. Contrôle de la confidentialité et des alertes
            const Text(
              "Paramètres de Confidentialité et Données", // إعدادات الخصوصية والبيانات
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _iconColor),
            ),
            const SizedBox(height: 15),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    _buildToggleTile(
                      title: "Alertes de Connexion", // تنبيهات تسجيل الدخول
                      subtitle: "Envoyer une notification immédiate lors de la connexion depuis un nouvel appareil.", // إرسال إشعار فوري عند تسجيل الدخول من جهاز جديد.
                      icon: Icons.notifications_active_outlined,
                      primaryColor: _primaryColor,
                      value: _loginAlerts,
                      onChanged: (newValue) => setState(() => _loginAlerts = newValue),
                    ),
                    const Divider(height: 0),
                    _buildToggleTile(
                      title: "Autoriser les Données Analytiques", // السماح بالبيانات الإحصائية
                      subtitle: "Partager des données d'utilisation anonymes pour améliorer l'application.", // مشاركة بيانات استخدام مجهولة لتحسين التطبيق.
                      icon: Icons.analytics_outlined,
                      primaryColor: _primaryColor,
                      value: _allowAnalytics,
                      onChanged: (newValue) => setState(() => _allowAnalytics = newValue),
                    ),
                    const Divider(height: 0),
                    _buildToggleTile(
                      title: "Bloquer les Promotions", // حظر الإعلانات والعروض الترويجية
                      subtitle: "Arrêter de recevoir des messages promotionnels par e-mail.", // إيقاف استلام الرسائل الترويجية على البريد الإلكتروني.
                      icon: Icons.email_outlined,
                      primaryColor: _primaryColor,
                      value: _blockPromotions,
                      onChanged: (newValue) => setState(() => _blockPromotions = newValue),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            // 3. Gestion de compte
            const Text(
              "Zone Critique du Compte", // المنطقة الحرجة للحساب
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _iconColor),
            ),
            const SizedBox(height: 15),
            _buildCriticalActions(),
          ],
        ),
      ),
    );
  }

  // --- Fonctions de construction auxiliaires ---

  Widget _buildSecurityActions(double screenWidth) {
    // Détermination de l'aspect ratio
    double aspectRatio = screenWidth < 600 ? 1.0 : 1.5;

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3, // Afficher 3 cartes par ligne
      childAspectRatio: aspectRatio,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      children: [
        // 1. Changer le mot de passe
        _buildActionCard(
          icon: Icons.lock_reset_outlined,
          title: "Changer le Mot de Passe", // تغيير كلمة المرور
          subtitle: "Mettez à jour votre mot de passe régulièrement.", // تحديث كلمة المرور الخاصة بك بشكل دوري.
          color: Colors.blue.shade700,
          onPressed: () {
            // Exécuter l'ouverture de la fenêtre de changement de mot de passe
          },
        ),

        // 2. Authentification à deux facteurs (2FA)
        _buildActionCard(
          icon: Icons.verified_user_outlined,
          title: "Authentification à Deux Facteurs", // المصادقة الثنائية
          subtitle: "Activez une couche de protection supplémentaire pour votre compte.", // تفعيل طبقة حماية إضافية لحسابك.
          color: _primaryColor,
          onPressed: () {
            // Exécuter l'ouverture de la fenêtre de configuration 2FA
          },
        ),

        // 3. Revoir les sessions actives
        _buildActionCard(
          icon: Icons.monitor_outlined,
          title: "Sessions Actives", // الجلسات النشطة
          subtitle: "Vérifiez tous les appareils connectés à votre compte.", // مراجعة جميع الأجهزة التي سجلت دخولها لحسابك.
          color: Colors.orange.shade700,
          onPressed: () {
            // Exécuter l'affichage des sessions actives
          },
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, // Changement pour LTR
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Icône
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              // Textes
              Column(
                crossAxisAlignment: CrossAxisAlignment.start, // Changement pour LTR
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: _iconColor),
                    textAlign: TextAlign.left, // Changement pour LTR
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                    textAlign: TextAlign.left, // Changement pour LTR
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggleTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color primaryColor,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    // Utilisation directe de la variable d'état dans le StatefulWidget
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Icône
          Icon(icon, color: primaryColor, size: 24),

          // Les Textes
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 15.0), // Changement de right à left
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, // Changement pour LTR
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: _iconColor),
                    textAlign: TextAlign.left, // Changement pour LTR
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                    textAlign: TextAlign.left, // Changement pour LTR
                  ),
                ],
              ),
            ),
          ),

          // Basculeur (Switch)
          Switch(
            value: value,
            onChanged: onChanged, // Utilisation du callback passé
            activeColor: primaryColor,
          ),
        ].reversed.toList(), // ** Inverse l'ordre pour placer le Switch à droite (comme le style RTL original) **
      ),
    );
  }

  Widget _buildCriticalActions() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: Colors.redAccent, width: 0.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Changement pour LTR
          children: [
            // Déconnexion de toutes les sessions
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.orange), // Changement de trailing à leading
              title: const Text(
                "Déconnexion de Tous les Appareils", // تسجيل الخروج من كل الأجهزة
                textAlign: TextAlign.left, // Changement pour LTR
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text(
                "Pour une sécurité accrue, mettez fin à toutes les sessions actives, sauf celle-ci.", // لإجراء أمني إضافي، قم بإنهاء جميع الجلسات النشطة باستثناء هذه الجلسة.
                textAlign: TextAlign.left, // Changement pour LTR
              ),
              onTap: () {
                // Exécuter l'action de déconnexion de masse
              },
            ),
            const Divider(),
            // Suppression de compte
            ListTile(
              leading: const Icon(Icons.delete_forever_outlined, color: Colors.redAccent), // Changement de trailing à leading
              title: const Text(
                "Supprimer le Compte Définitivement", // حذف الحساب بشكل دائم
                textAlign: TextAlign.left, // Changement لـ LTR
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent),
              ),
              subtitle: const Text(
                "Cette action est irréversible. Toutes vos données et journaux seront supprimés.", // هذا الإجراء غير قابل للإلغاء. سيتم حذف جميع بياناتك وسجلاتك.
                textAlign: TextAlign.left, // Changement لـ LTR
              ),
              onTap: () {
                // Exécuter l'action de suppression de compte
              },
            ),
          ],
        ),
      ),
    );
  }
}