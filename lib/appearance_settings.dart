import 'package:flutter/material.dart';

class AppearanceSettingsScreen extends StatefulWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  State<AppearanceSettingsScreen> createState() => _AppearanceSettingsScreenState();
}

class _AppearanceSettingsScreenState extends State<AppearanceSettingsScreen> {
  // État pour suivre si le mode sombre est activé
  bool _isDarkMode = false;
  // État pour stocker la langue actuelle de l'application
  String _currentLanguage = 'Français'; // تم تغيير القيمة الافتراضية للغة

  // Les couleurs utilisées sont inspirées de l'image fournie
  static const Color _primaryColor = Color(0xFF4CAF50); // Couleur verte primaire
  static const Color _backgroundColor = Color(0xFFF0F4F0); // Arrière-plan clair de l'écran

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        // Titre de l'écran
        title: const Text(
          'Paramètres de Langue et Apparence', // إعدادات اللغة والمظهر
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: _primaryColor,
        iconTheme: const IconThemeData(color: Colors.white), // Couleur des icônes dans l'AppBar
        elevation: 0, // Suppression de l'ombre de l'AppBar
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
        children: [
          // ----------------------------------
          // 1. Section Apparence (Thème)
          // ----------------------------------
          _buildSectionTitle('Apparence'), // المظهر
          Card(
            margin: const EdgeInsets.only(bottom: 10.0),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
            child: ListTile(
              leading: Icon(_isDarkMode ? Icons.dark_mode : Icons.light_mode, color: _primaryColor),
              title: const Text(
                'Mode Sombre (Dark Mode)', // الوضع الداكن (Dark Mode)
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(_isDarkMode ? 'Activé actuellement' : 'Désactivé actuellement'), // مفعل حالياً / معطل حالياً
              trailing: Switch(
                value: _isDarkMode,
                onChanged: (bool value) {
                  setState(() {
                    _isDarkMode = value;
                    // *Ajouter la logique de changement de thème réelle de l'application ici* // *إضافة منطق تغيير الثيم الفعلي للتطبيق هنا*
                  });
                },
                activeColor: _primaryColor,
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ----------------------------------
          // 2. Section Langue
          // ----------------------------------
          _buildSectionTitle('Langue'), // اللغة
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
            child: ListTile(
              leading: const Icon(Icons.language, color: _primaryColor),
              title: const Text(
                "Langue de l'application", // لغة التطبيق
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              subtitle: Text('Langue sélectionnée : $_currentLanguage'), // اللغة المختارة:
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              onTap: () {
                // Appel de la fonction pour sélectionner la langue
                _showLanguageSelectionDialog(context);
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget d'aide pour les titres de section
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1A202C),
        ),
      ),
    );
  }

  // Fonction pour afficher une boîte de dialogue (Dialog) de sélection de langue
  void _showLanguageSelectionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text("Choisir la langue de l'application"), // اختر لغة التطبيق
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _buildLanguageOption('العربية', 'ar'),
              _buildLanguageOption('English', 'en'),
              _buildLanguageOption('Français', 'fr'),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Annuler', style: TextStyle(color: _primaryColor)), // إلغاء
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // Widget d'aide pour l'option de langue dans la boîte de dialogue
  Widget _buildLanguageOption(String languageName, String languageCode) {
    return RadioListTile<String>(
      title: Text(languageName),
      value: languageName,
      groupValue: _currentLanguage,
      onChanged: (String? value) {
        if (value != null) {
          setState(() {
            _currentLanguage = value;
            // *Ajouter la logique de changement de langue de l'application ici* // *إضافة منطق تغيير لغة التطبيق هنا*
          });
          Navigator.of(context).pop(); // Fermer la boîte de dialogue
        }
      },
      activeColor: _primaryColor,
    );
  }
}