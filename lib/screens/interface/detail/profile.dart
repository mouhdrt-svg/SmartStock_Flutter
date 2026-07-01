// lib/screens/detail/profile.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:drm_ai/screens/interface/detail/profile/two_factor_auth_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String userEmail = "";
  String userName = "";
  String userRole = "";
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  void _loadCurrentUser() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() {
        userEmail = user.email ?? "Pas d'e-mail";
        userName = user.displayName ?? "Nom non défini";
        userRole = "Rôle non défini";
      });
    }
  }

  // ✅ دالة showDialog لتعديل الاسم والدور
  void _showEditDialog(BuildContext context) {
    final TextEditingController nameController =
    TextEditingController(text: userName);
    final TextEditingController roleController =
    TextEditingController(text: userRole);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Modifier les données'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: roleController,
                decoration: const InputDecoration(
                  labelText: 'Rôle',
                  prefixIcon: Icon(Icons.work_outline),
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            // زر إلغاء
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Annuler',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            // زر حفظ
            ElevatedButton(
              onPressed: () {
                setState(() {
                  userName = nameController.text.trim();
                  userRole = roleController.text.trim();
                });
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5F51A8),
                foregroundColor: Colors.white,
              ),
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );
  }

  // --- دوال مساعدة للبناء ---

  Widget _buildProfileHeader({
    required String name,
    required String role,
    required String email,
    required Color primaryColor,
    required VoidCallback onEditTap, // ✅ callback جديد
  }) {
    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: primaryColor.withOpacity(0.1),
          child: Icon(Icons.person, size: 40, color: primaryColor),
        ),
        const SizedBox(height: 10),
        Text(
          name,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        Text(
          role,
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
        Text(
          email,
          style: TextStyle(fontSize: 14, color: Colors.grey[400]),
        ),
        const SizedBox(height: 10),
        ElevatedButton.icon(
          onPressed: onEditTap, // ✅ مربوط الآن
          icon: const Icon(Icons.edit, size: 18),
          label: const Text('Modifier les données'),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildProfileListTile({
    required IconData icon,
    required String title,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF5F51A8)),
      title: Text(title),
      trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  // --- البناء الرئيسي ---

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF5F51A8);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil de l\'employé'),
        backgroundColor: primaryColor,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // 1. Header ديناميكي
          _buildProfileHeader(
            name: userName,
            role: userRole,
            email: userEmail,
            primaryColor: primaryColor,
            onEditTap: () => _showEditDialog(context), // ✅ مربوط
          ),
          const SizedBox(height: 20),

          // 2. الأمان والحساب
          _buildSectionTitle(context, '🔒 Sécurité et Compte', primaryColor),
          Card(
            elevation: 2,
            child: Column(
              children: [
                _buildProfileListTile(
                  icon: Icons.lock_outline,
                  title: 'Changer le mot de passe',
                  onTap: () {},
                ),
                _buildProfileListTile(
                  icon: Icons.vpn_key_rounded,
                  title: 'Gérer l\'authentification à deux facteurs (2FA)',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const TwoFactorAuthScreen(),
                      ),
                    );
                  },
                ),
                _buildProfileListTile(
                  icon: Icons.history,
                  title: 'Historique de connexion',
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 3. إعدادات التطبيق
          _buildSectionTitle(context, '⚙️ Paramètres de l\'application', primaryColor),
          Card(
            elevation: 2,
            child: Column(
              children: [
                _buildProfileListTile(
                  icon: Icons.language,
                  title: 'Langue de l\'interface',
                  trailing: const Text('Français'),
                  onTap: () {},
                ),
                SwitchListTile(
                  title: const Text('Mode Sombre'),
                  secondary: const Icon(Icons.dark_mode_outlined, color: primaryColor),
                  value: _isDarkMode,
                  onChanged: (bool value) {
                    setState(() => _isDarkMode = value);
                  },
                ),
                _buildProfileListTile(
                  icon: Icons.notifications_none,
                  title: 'Paramètres des notifications',
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),

          // زر تسجيل الخروج
          TextButton.icon(
            icon: const Icon(Icons.logout, color: Colors.red),
            label: const Text(
              'Déconnexion',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
    );
  }
}