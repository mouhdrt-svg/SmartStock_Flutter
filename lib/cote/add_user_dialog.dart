import 'package:flutter/material.dart';
// يجب التأكد من تثبيت هذه الحزم في pubspec.yaml
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ========================================================================
// 🧑‍💻 Fenêtre modale (Dialog) pour ajouter un nouvel utilisateur 🧑‍💻
// ========================================================================
class AddUserDialog extends StatefulWidget {
  const AddUserDialog({super.key});

  @override
  State<AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<AddUserDialog> {
  // Clé du formulaire pour la validation des champs
  final _formKey = GlobalKey<FormState>();

  // Contrôleurs pour les champs de saisie de texte
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Variables pour stocker l'état
  String? _selectedRole;
  // 🇫🇷 Traduction des rôles
  final List<String> _roles = ['Directeur Général', 'Responsable Commercial', 'Gestionnaire de Stock', 'Comptable'];

  // État des interrupteurs de permissions
  bool _canAccessInventory = true;
  bool _canManageUsers = false;
  bool _canGenerateReports = true;
  bool _canIssuePurchaseInvoices = false;

  // Fonction pour gérer l'ajout de l'utilisateur
  void _handleAddUser() async {
    if (_formKey.currentState!.validate()) {

      final String email = _emailController.text.trim();
      final String password = _passwordController.text;
      final String name = _nameController.text;
      final String role = _selectedRole!;

      // 🇫🇷 Message de chargement
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ajout de l\'utilisateur en cours...')),
      );

      try {
        // 🛑 Enregistrement dans Firebase Authentication 🛑
        final UserCredential userCredential =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        final String userId = userCredential.user!.uid;

        // 🛑 Sauvegarde des données supplémentaires dans Firestore 🛑
        await FirebaseFirestore.instance.collection('users').doc(userId).set({
          'name': name,
          'email': email,
          'role': role,
          'isActive': true,
          'permissions': {
            'accessInventory': _canAccessInventory,
            'manageUsers': _canManageUsers,
            'generateReports': _canGenerateReports,
            'issuePurchaseInvoices': _canIssuePurchaseInvoices,
          },
          'createdAt': FieldValue.serverTimestamp(),
        });

        // Succès et fermeture
        if (mounted) {
          Navigator.of(context).pop();
          // 🇫🇷 Message de succès
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ L\'utilisateur $name a été ajouté avec succès ! Il peut se connecter maintenant.'),
              backgroundColor: Colors.green,
            ),
          );
        }

      } on FirebaseAuthException catch (e) {
        String errorMessage;
        // 🇫🇷 Traduction des messages d'erreur de Firebase
        if (e.code == 'weak-password') {
          errorMessage = 'Le mot de passe est trop faible.';
        } else if (e.code == 'email-already-in-use') {
          errorMessage = 'Cet email est déjà utilisé.';
        } else {
          errorMessage = 'Une erreur s\'est produite lors de l\'inscription: ${e.message}';
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              // 🇫🇷 Message d'échec
              content: Text('❌ Échec de l\'inscription: $errorMessage'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              // 🇫🇷 Erreur inattendue
              content: Text('❌ Erreur inattendue: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  // Tâche de nettoyage
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ========================================================================
  // Fonctions d'aide (Helper Methods)
  // ========================================================================

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      textAlign: TextAlign.right,
      keyboardType: keyboardType,
      obscureText: isPassword,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.black54),
        prefixIcon: Icon(icon, color: const Color(0xFF0D1B2A)),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
      validator: (value) {
        // 🇫🇷 Messages de validation
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer le champ $label';
        }
        if (label == "Adresse Email" && !value.contains('@')) {
          return 'Format d\'email incorrect';
        }
        return null;
      },
    );
  }

  Widget _buildDropdownField({required String label, required IconData icon, required List<String> items}) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.black54),
        prefixIcon: Icon(icon, color: const Color(0xFF0D1B2A)),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
      ),
      isExpanded: true,
      // 🇫🇷 Texte d'indication
      hint: const Text("Choisir un poste"),
      value: _selectedRole,
      items: items.map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value, textAlign: TextAlign.right),
        );
      }).toList(),
      onChanged: (String? newValue) {
        setState(() {
          _selectedRole = newValue;
        });
      },
      validator: (value) {
        // 🇫🇷 Message de validation
        if (value == null) {
          return 'Veuillez sélectionner un poste';
        }
        return null;
      },
    );
  }

  Widget _buildPermissionSwitch({required String title, required String subtitle, required bool currentValue, required Function(bool) onToggle}) {
    // La direction du texte doit rester RTL pour l'alignement des textes français dans un contexte RTL global
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SwitchListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        value: currentValue,
        onChanged: onToggle,
        activeColor: Colors.green.shade600,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }

  // ========================================================================
  // Fonction de Construction (Build Method)
  // ========================================================================

  @override
  Widget build(BuildContext context) {
    // 🇫🇷 Titre de la boîte de dialogue
    return AlertDialog(
      title: const Text("Ajouter un nouvel utilisateur et ses permissions", textAlign: TextAlign.right),
      content: SizedBox(
        width: 700,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Champs de données utilisateur (Côté droit)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildTextField(
                              controller: _nameController,
                              // 🇫🇷 Nom du champ
                              label: "Nom Complet",
                              icon: Icons.person_outline
                          ),
                          const SizedBox(height: 15),
                          _buildTextField(
                            controller: _emailController,
                            // 🇫🇷 Nom du champ
                            label: "Adresse Email",
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 15),
                          _buildTextField(
                            controller: _passwordController,
                            // 🇫🇷 Nom du champ
                            label: "Mot de Passe Temporaire",
                            icon: Icons.lock_outline,
                            isPassword: true,
                          ),
                          const SizedBox(height: 15),
                          _buildDropdownField(
                            // 🇫🇷 Nom du champ
                              label: "Poste / Département",
                              icon: Icons.work_outline,
                              items: _roles
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    // 2. Champs de permissions (Côté gauche)
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.blueGrey.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // 🇫🇷 Titre de section
                            const Text("Définir les Permissions:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const Divider(height: 10, color: Colors.blueGrey),
                            _buildPermissionSwitch(
                              // 🇫🇷 Titre و Subtitle
                              title: "Accès Complet à l'Inventaire",
                              subtitle: "Visualiser et modifier n'importe quelle quantité.",
                              currentValue: _canAccessInventory,
                              onToggle: (newValue) {
                                setState(() {
                                  _canAccessInventory = newValue;
                                });
                              },
                            ),
                            _buildPermissionSwitch(
                              // 🇫🇷 Titre و Subtitle
                              title: "Gestion des Utilisateurs",
                              subtitle: "Ajouter et supprimer des utilisateurs.",
                              currentValue: _canManageUsers,
                              onToggle: (newValue) {
                                setState(() {
                                  _canManageUsers = newValue;
                                });
                              },
                            ),
                            _buildPermissionSwitch(
                              // 🇫🇷 Titre و Subtitle
                              title: "Génération de Rapports Financiers",
                              subtitle: "Accès aux profits et pertes.",
                              currentValue: _canGenerateReports,
                              onToggle: (newValue) {
                                setState(() {
                                  _canGenerateReports = newValue;
                                });
                              },
                            ),
                            _buildPermissionSwitch(
                              // 🇫🇷 Titre و Subtitle
                              title: "Émission de Factures d'Achat",
                              subtitle: "Enregistrer les paiements aux fournisseurs.",
                              currentValue: _canIssuePurchaseInvoices,
                              onToggle: (newValue) {
                                setState(() {
                                  _canIssuePurchaseInvoices = newValue;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          // 🇫🇷 زر الإلغاء
          child: const Text("Annuler", style: TextStyle(color: Colors.red)),
        ),
        ElevatedButton.icon(
          onPressed: _handleAddUser,
          icon: const Icon(Icons.person_add, size: 20),
          // 🇫🇷 زر التأكيد
          label: const Text("Ajouter l'Utilisateur"),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4CAF50),
            foregroundColor: Colors.white,
          ),
        ),
      ].reversed.toList(),
    );
  }
}