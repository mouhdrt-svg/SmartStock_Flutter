import 'package:flutter/material.dart';

class DataSystemSettingsScreen extends StatelessWidget {
  const DataSystemSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // التغيير هنا للحفاظ على محاذاة اللغات الغربية (LTR)
        children: [
          const Text("Gestion des Données et du Système", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1A202C))), // إدارة البيانات والنظام
          const SizedBox(height: 20),

          // --- Section Gestion des Données ---
          _buildSettingsSection(
            title: "Gestion des Données", // إدارة البيانات
            children: [
              _buildDataTile(
                icon: Icons.cloud_upload_outlined,
                title: "Sauvegarde Cloud", // النسخ الاحتياطي السحابي
                subtitle: "Dernière sauvegarde: 25-10-2024 10:30 AM", // آخر نسخة: 2024-10-25 10:30 صباحاً
                buttonText: "Lancer la sauvegarde", // تشغيل النسخ الآن
                color: Colors.blue.shade700,
                onPressed: () {},
              ),
              _buildDataTile(
                icon: Icons.restore_page_outlined,
                title: "Restaurer les Données", // استعادة البيانات
                subtitle: "Restaurer le système à partir d'une sauvegarde précédente.", // استعادة النظام من نسخة احتياطية سابقة.
                buttonText: "Démarrer la restauration", // بدء الاستعادة
                color: Colors.orange.shade700,
                onPressed: () {},
              ),
              _buildDataTile(
                icon: Icons.delete_forever_outlined,
                title: "Purger les anciens journaux", // تطهير السجلات القديمة
                subtitle: "Supprimer les journaux de plus de deux ans (recommandé).", // حذف السجلات التي مضى عليها أكثر من عامين (يوصى به).
                buttonText: "Supprimer les journaux", // حذف السجلات
                color: Colors.red.shade700,
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 30),

          // --- Section Système et Performance ---
          _buildSettingsSection(
            title: "Système et Performance", // النظام والأداء
            children: [
              _buildDataTile(
                icon: Icons.cached,
                title: "Vider le Cache", // مسح ذاكرة التخزين المؤقت
                subtitle: "Optimiser les performances en supprimant les fichiers temporaires.", // تحسين الأداء عن طريق إزالة الملفات المؤقتة.
                buttonText: "Vider le cache", // مسح الكاش
                color: Colors.teal.shade700,
                onPressed: () {},
              ),
              _buildDataTile(
                icon: Icons.update_outlined,
                title: "Vérifier les Mises à Jour", // التحقق من التحديثات
                subtitle: "Version actuelle: 1.2.5", // الإصدار الحالي: 1.2.5
                buttonText: "Rechercher une mise à jour", // بحث عن تحديث
                color: Colors.green.shade700,
                onPressed: () {},
              ),
              _buildDataTile(
                icon: Icons.info_outline,
                title: "À propos de SmartStock", // حول SmartStock
                subtitle: "Consulter les informations de licence et de propriété.", // اطلع على معلومات الترخيص وحقوق الملكية.
                buttonText: "Voir les détails", // عرض التفاصيل
                color: Colors.grey.shade700,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection({required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, // التغيير هنا للغة الفرنسية
      children: [
        Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
        const Divider(height: 10, color: Color(0xFF4CAF50)),
        ...children,
      ],
    );
  }

  Widget _buildDataTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String buttonText,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withOpacity(0.3), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Le côté gauche (Bouton) - كان يمثل الجزء الأيمن في العربي
            ElevatedButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.arrow_forward), // يمكن تغيير الأيقونة إلى Icons.arrow_back لتناسب LTR
              label: Text(buttonText),
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 3,
              ),
            ),
            // Le côté droit (Icône et Textes) - كان يمثل الجزء الأيسر في العربي
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start, // التغيير هنا للغة الفرنسية
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 30),
                  ),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start, // التغيير هنا للغة الفرنسية
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A202C)),
                        textAlign: TextAlign.left, // التغيير هنا للغة الفرنسية
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                        textAlign: TextAlign.left, // التغيير هنا للغة الفرنسية
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ].reversed.toList(), // ** عكس ترتيب العناصر في الـ Row لتبدأ من اليسار (LTR) **
        ),
      ),
    );
  }
}