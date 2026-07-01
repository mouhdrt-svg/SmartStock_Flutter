// lib/screens/security/two_factor_auth_screen.dart

import 'package:flutter/material.dart';

class TwoFactorAuthScreen extends StatelessWidget {
  const TwoFactorAuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF5F51A8);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gérer l\'authentification à deux facteurs (2FA)'),
        backgroundColor: primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // قسم الشرح والوصف
            const Text(
              'Ajoutez une couche de sécurité supplémentaire à votre compte SMARTSTOCK.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 20),

            // حالة 2FA الحالية (افتراضياً: غير مفعل)
            _buildStatusCard(primaryColor, isActive: false),
            const SizedBox(height: 30),

            // طرق الإعداد
            Text(
              'Méthodes d\'authentification',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const Divider(color: Colors.grey),
            const SizedBox(height: 10),

            // 1. تطبيق المصادقة (الموصى به)
            _buildAuthOptionCard(
              icon: Icons.app_settings_alt_outlined,
              title: 'Application d\'authentification (Recommandé)',
              subtitle: 'Utilisez Google Authenticator ou Authy pour obtenir des codes.',
              onTap: () {
                // TODO: التنقل إلى شاشة إعداد تطبيق المصادقة (عرض رمز QR)
                _showSetupDialog(context, primaryColor, 'Application d\'authentification');
              },
            ),
            const SizedBox(height: 15),

            // 2. الرسائل النصية
            _buildAuthOptionCard(
              icon: Icons.sms_outlined,
              title: 'Code par SMS',
              subtitle: 'Recevez un code de vérification sur votre numéro de téléphone.',
              onTap: () {
                // TODO: التنقل إلى شاشة إعداد رقم الهاتف للرسائل النصية
                _showSetupDialog(context, primaryColor, 'Code par SMS');
              },
            ),
            const SizedBox(height: 30),

            // قسم رموز الاسترداد
            Text(
              'Codes de récupération',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const Divider(color: Colors.grey),
            const SizedBox(height: 10),

            _buildRecoveryCodeTile(
              icon: Icons.sync_lock_outlined,
              title: 'Afficher les codes de récupération',
              subtitle: 'Utilisez-les si vous perdez l\'accès à votre téléphone.',
              onTap: () {
                // TODO: عرض قائمة برموز الاسترداد
              },
            ),
          ],
        ),
      ),
    );
  }

  // --- دوال مساعدة للبناء ---

  Widget _buildStatusCard(Color color, {required bool isActive}) {
    return Card(
      color: isActive ? Colors.green.shade50 : Colors.red.shade50,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: isActive ? Colors.green.shade400 : Colors.red.shade400, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Row(
          children: [
            Icon(
              isActive ? Icons.verified_user : Icons.cancel_outlined,
              color: isActive ? Colors.green.shade700 : Colors.red.shade700,
              size: 30,
            ),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isActive ? '2FA est ACTIVÉE' : '2FA est DÉSACTIVÉE',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isActive ? Colors.green.shade900 : Colors.red.shade900,
                  ),
                ),
                Text(
                  isActive ? 'Votre compte est bien protégé.' : 'Veuillez activer 2FA pour plus de sécurité.',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthOptionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF5F51A8)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  Widget _buildRecoveryCodeTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.orange.shade700),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right, size: 24),
      onTap: onTap,
    );
  }

  // مثال مبسط لمربع حوار (Dialog)
  void _showSetupDialog(BuildContext context, Color color, String method) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Démarrer la configuration de $method'),
          content: Text('Ici, vous allez intégrer la logique de configuration réelle, par exemple en affichant un code QR pour $method.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Fermer'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}