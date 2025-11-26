import 'package:flutter/material.dart';

// 🇫🇷 Ceci est la fenêtre modale (Dialog) qui apparaît lors du clic sur le bouton Ajouter
class AddNewClientDialog extends StatefulWidget {
  const AddNewClientDialog({super.key});

  @override
  State<AddNewClientDialog> createState() => _AddNewClientDialogState();
}

class _AddNewClientDialogState extends State<AddNewClientDialog> {
  // Clé pour la validation du formulaire
  final _formKey = GlobalKey<FormState>();

  // Variables pour stocker les données du formulaire
  String _clientName = '';
  String _clientPhone = '';
  String _clientEmail = '';
  String _clientAddress = '';
  // 🇫🇷 Valeur par défaut
  String _clientType = 'Individuel';

  // Liste des types de clients
  final List<String> _clientTypes = ['Individuel', 'Entreprise', 'VIP'];

  // Fonction pour sauvegarder les données (pour la démonstration, nous allons seulement imprimer)
  void _saveClientData() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      // **********************************************
      // 🇫🇷 Ici sera implémentée la logique d'ajout du client à la base de données (Firestore)
      // **********************************************

      print('New Client Data:');
      print('Name: $_clientName');
      print('Phone: $_clientPhone');
      print('Email: $_clientEmail');
      print('Address: $_clientAddress');
      print('Type: $_clientType');

      // Fermer la fenêtre modale après la sauvegarde
      Navigator.of(context).pop();
    }
  }

  // Fonction pour construire les champs de saisie
  Widget _buildInputField({
    required String label,
    required IconData icon,
    required FormFieldSetter<String> onSaved,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: TextFormField(
        keyboardType: keyboardType,
        textAlign: TextAlign.right, // Maintenir l'alignement RTL si nécessaire
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Color(0xFF1A202C)),
          prefixIcon: Icon(icon, color: const Color(0xFF4CAF50)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            // 🇫🇷 Message d'erreur
            return 'Ce champ est requis';
          }
          return null;
        },
        onSaved: onSaved,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF4CAF50);
    const Color darkColor = Color(0xFF1A202C);

    // Utilisation d'AlertDialog pour une interface modale élégante et large
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      contentPadding: const EdgeInsets.all(30),
      title: const Center(
        child: Text(
          // 🇫🇷 Titre
          'Ajouter un Nouveau Client',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: darkColor,
          ),
        ),
      ),
      content: SizedBox(
        width: 600, // Définition d'une largeur fixe pour le formulaire
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Divider(height: 30),

                // 🇫🇷 Champ du nom du client
                _buildInputField(
                  label: 'Nom complet ou Nom de l\'Entreprise',
                  icon: Icons.person_outline,
                  onSaved: (value) => _clientName = value!,
                ),

                // 🇫🇷 Champ du téléphone
                _buildInputField(
                  label: 'Numéro de Téléphone',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  onSaved: (value) => _clientPhone = value!,
                ),

                // 🇫🇷 Champ de l'email (Optionnel mais utile)
                _buildInputField(
                  label: 'Adresse Email (Optionnel)',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  onSaved: (value) => _clientEmail = value!,
                ),

                // 🇫🇷 Champ de l'adresse
                _buildInputField(
                  label: 'Adresse Détaillée (Ville et Quartier)',
                  icon: Icons.location_city_outlined,
                  onSaved: (value) => _clientAddress = value!,
                ),

                // 🇫🇷 Liste déroulante pour le type de client
                Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: DropdownButtonFormField<String>(
                    value: _clientType,
                    decoration: InputDecoration(
                      // 🇫🇷 Label
                      labelText: 'Type de Client',
                      labelStyle: const TextStyle(color: darkColor),
                      prefixIcon: const Icon(Icons.category_outlined, color: primaryColor),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
                    ),
                    items: _clientTypes.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type, textAlign: TextAlign.right),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _clientType = value!;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // Boutons d'action
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // 🇫🇷 Bouton Annuler
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Annuler',
                        style: TextStyle(fontSize: 16, color: Colors.red),
                      ),
                    ),
                    const SizedBox(width: 15),
                    // 🇫🇷 Bouton Sauvegarder
                    ElevatedButton.icon(
                      onPressed: _saveClientData,
                      icon: const Icon(Icons.save_outlined, color: Colors.white),
                      label: const Text(
                        'Sauvegarder le Client',
                        style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}