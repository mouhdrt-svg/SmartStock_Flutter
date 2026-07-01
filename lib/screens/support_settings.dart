import 'package:flutter/material.dart';

class SupportSettingsScreen extends StatelessWidget {
  const SupportSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF4CAF50); // Vert primaire
    const Color darkBgColor = Color(0xFFF4F7F9);
    const Color iconColor = Color(0xFF1A202C);

    // Obtenir la largeur de l'écran pour adapter la GridView
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      // L'AppBar a été supprimée
      backgroundColor: darkBgColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30), // Augmentation du padding supérieur
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Alignement à gauche pour LTR
          children: [
            // Titre principal
            const Text(
              "Support et Assistance", // الدعم والمساعدة
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: iconColor,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Trouvez des réponses, contactez notre équipe de support et résolvez les problèmes.", // العثور على الإجابات، التواصل مع فريق الدعم، واستكشاف المشاكل.
              style: TextStyle(fontSize: 15, color: Colors.grey),
            ),
            const Divider(height: 30, thickness: 1, color: Colors.grey),

            // 1. Barre de recherche et Base de connaissances (Quick Search)
            _buildSearchBar(primaryColor, iconColor),
            const SizedBox(height: 30),

            // 2. Options de support rapide (Support Channels)
            const Text(
              "Options de Contact et Support", // خيارات التواصل والدعم
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: iconColor),
            ),
            const SizedBox(height: 15),
            _buildSupportChannels(primaryColor, screenWidth), // Passage de la largeur de l'écran
            const SizedBox(height: 30),

            // 3. Ressources supplémentaires et informations système (Resources)
            const Text(
              "Ressources d'Information Supplémentaires", // مصادر معلومات إضافية
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: iconColor),
            ),
            const SizedBox(height: 15),
            _buildResourcesList(primaryColor),
          ],
        ),
      ),
    );
  }

  // --- Fonctions de construction auxiliaires ---

  Widget _buildSearchBar(Color primaryColor, Color iconColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        textAlign: TextAlign.left, // Changement pour LTR
        decoration: InputDecoration(
          hintText: "Recherchez des réponses dans la base de connaissances...", // ابحث عن إجابات في قاعدة المعرفة...
          hintStyle: TextStyle(color: Colors.grey.shade500),
          border: InputBorder.none,
          prefixIcon: Icon(Icons.search, color: primaryColor), // Utilisation de prefixIcon لـ LTR
          suffixIcon: null, // تعطيل الـ suffixIcon
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _buildSupportChannels(Color primaryColor, double screenWidth) {
    // Détermination de l'aspect ratio
    double aspectRatio = screenWidth < 600 ? 1.0 : 1.8;

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      childAspectRatio: aspectRatio,
      children: [
        // 1. Nouveau ticket de support
        _buildChannelCard(
          icon: Icons.support_agent_outlined,
          title: "Ouvrir un ticket", // فتح تذكرة دعم
          subtitle: "Pour les problèmes techniques complexes.", // للمشاكل التقنية المعقدة.
          color: primaryColor,
          onPressed: () {},
        ),
        // 2. Chat en direct
        _buildChannelCard(
          icon: Icons.chat_outlined,
          title: "Chat en direct", // محادثة فورية
          subtitle: "Pour des réponses rapides pendant les heures de bureau.", // للإجابات السريعة خلال ساعات العمل.
          color: Colors.blue.shade700,
          onPressed: () {},
        ),
        // 3. Appel téléphonique
        _buildChannelCard(
          icon: Icons.phone_outlined,
          title: "Nous appeler", // الاتصال بنا
          subtitle: "Service disponible 24/7 pour les urgences.", // تتوفر الخدمة 24/7 للحالات الطارئة.
          color: Colors.orange.shade700,
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildChannelCard({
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
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A202C)),
                textAlign: TextAlign.left, // Changement pour LTR
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                textAlign: TextAlign.left, // Changement لـ LTR
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResourcesList(Color primaryColor) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          _buildResourceTile(
            icon: Icons.article_outlined,
            title: "Documentation Utilisateur Complète (PDF)", // وثائق المستخدم الكاملة (PDF)
            subtitle: "Guide détaillé pour toutes les fonctionnalités de SmartStock.", // دليل تفصيلي لجميع ميزات SmartStock.
            primaryColor: primaryColor,
            onTap: () {},
          ),
          const Divider(height: 0, indent: 20, endIndent: 20),
          _buildResourceTile(
            icon: Icons.update_outlined,
            title: "Historique des Mises à Jour et Versions", // سجل التحديثات والإصدارات
            subtitle: "Consultez les dernières fonctionnalités et améliorations ajoutées.", // اطلع على آخر الميزات والتحسينات المضافة.
            primaryColor: primaryColor,
            onTap: () {},
          ),
          const Divider(height: 0, indent: 20, endIndent: 20),
          _buildResourceTile(
            icon: Icons.info_outline,
            title: "Informations Système et Licence", // معلومات النظام والترخيص
            subtitle: "Détails de la version de l'application et conditions d'utilisation.", // تفاصيل إصدار التطبيق وشروط الاستخدام.
            primaryColor: primaryColor,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildResourceTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color primaryColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: primaryColor), // استخدام leading بدلاً من trailing لـ LTR
      title: Text(
        title,
        textAlign: TextAlign.left, // Changement لـ LTR
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        subtitle,
        textAlign: TextAlign.left, // Changement لـ LTR
        style: TextStyle(color: Colors.grey.shade600),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey), // استخدام trailing بدلاً من leading لـ LTR
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
    );
  }
}