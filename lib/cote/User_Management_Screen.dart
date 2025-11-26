import 'package:flutter/material.dart';
// 🛑 Importation de la nouvelle fenêtre modale
import '../cote/add_user_dialog.dart'; // Assurez-vous que le chemin est correct
// 🆕 Importation de Firebase Firestore
import 'package:cloud_firestore/cloud_firestore.dart';

// ========================================================================
// 🧑‍💼  Page 5: Gestion des Utilisateurs et des Permissions
// ========================================================================
class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {

  // Fonction pour ouvrir la boîte de dialogue d'ajout d'utilisateur
  void _openAddUserDialog() {
    showDialog(
      context: context,
      builder: (context) => const AddUserDialog(),
    );
  }

  // Fonction pour mettre à jour l'état d'activité (isActive) dans Firestore
  void _toggleUserActiveStatus(String userId, bool newStatus) {
    FirebaseFirestore.instance.collection('users').doc(userId).update({
      'isActive': newStatus,
    }).catchError((error) {
      // ⚠️ Traduction de la Snackbar en cas d'erreur
      ScaffoldMessenger.of(context).showSnackBar(
        // 🇫🇷 Traduction
        SnackBar(content: Text('Échec de la mise à jour du statut de l\'utilisateur: $error', textAlign: TextAlign.left)),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        // 🇫🇷 Traduction du titre
        title: const Text(
          "Gestion des Utilisateurs et Permissions",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0D1B2A),
        elevation: 0,
        leading: null,
        automaticallyImplyLeading: false,
        actions: const [
          // Bouton d'ajout retiré de l'AppBar
        ],
      ),

      // ✅ Utilisation de Column avec StreamBuilder
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: _buildHeader(context), // Contient le titre et le bouton d'ajout
          ),

          const SizedBox(height: 10),

          // 🚀 StreamBuilder pour lire les utilisateurs de Firebase 🚀
          Expanded( // Doit être dans Expanded ou avoir une hauteur définie
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('users').orderBy('name', descending: false).snapshots(),

              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  // 🇫🇷 Traduction
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  // 🇫🇷 Traduction
                  return Center(child: Text('Erreur lors de la récupération des données: ${snapshot.error}'));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  // 🇫🇷 Traduction
                  return const Center(child: Text('Aucun utilisateur n\'est ajouté pour le moment.'));
                }

                final users = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final userData = users[index].data() as Map<String, dynamic>;
                    final userId = users[index].id;

                    return _buildUserCard(
                      // 🇫🇷 Traduction des textes par défaut
                      name: userData['name'] ?? 'Nom Inconnu',
                      email: userData['email'] ?? 'Email Inconnu',
                      role: userData['role'] ?? 'Employé',
                      isActive: userData['isActive'] ?? true,
                      userId: userId, // Passage de l'ID du document pour la mise à jour
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Construction de l'en-tête et du bouton
  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // 🇫🇷 Traduction du titre
        const Text(
          "Gestion des Utilisateurs et Permissions",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        _buildAddUserButton(context),
      ],
    );
  }

  // Fonction de construction du bouton d'ajout d'utilisateur
  Widget _buildAddUserButton(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: _openAddUserDialog,
      icon: const Icon(Icons.person_add_alt_1, size: 20),
      // 🇫🇷 Traduction du bouton
      label: const Text("Ajouter un nouvel utilisateur"),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green.shade600,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // Construction de la carte utilisateur
  Widget _buildUserCard({
    required String name,
    required String email,
    required String role,
    required bool isActive,
    required String userId,
  }) {
    // La direction du texte est inversée pour l'affichage des détails (Nom/Email)
    return Directionality(
      textDirection: TextDirection.ltr, // Utilisé temporairement pour le layout interne
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
          border: Border.all(color: isActive ? Colors.green.shade200 : Colors.red.shade200, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Côté Gauche (Nom et Détails)
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.grey.shade200,
                  child: const Icon(Icons.person, size: 30, color: Colors.grey),
                ),
                const SizedBox(width: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(email, style: TextStyle(color: Colors.grey.shade600)),
                  ],
                ),
              ],
            ),

            // Côté Droit (Rôle, Statut et Actions) - Repasse en RTL pour les textes
            Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                children: [
                  // Rôle et Statut
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        role,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isActive ? Colors.green.shade600 : Colors.red.shade600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isActive ? Colors.green.shade50 : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        // 🇫🇷 Traduction de "نشط" و "موقوف"
                        child: Text(
                          isActive ? "Actif" : "Inactif",
                          style: TextStyle(
                            color: isActive ? Colors.green.shade700 : Colors.red.shade700,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 20),

                  // Actions (Bouton Options et Interrupteur)
                  Row(
                    children: [
                      // Bouton Options (pour Modifier les Permissions ou Supprimer)
                      IconButton(
                        icon: const Icon(Icons.menu_rounded, color: Colors.blueGrey),
                        onPressed: () {
                          // Logique showMenu ici
                        },
                      ),
                      const SizedBox(width: 10),

                      // Interrupteur pour changer le statut d'activité
                      Switch(
                        value: isActive,
                        onChanged: (bool newValue) {
                          _toggleUserActiveStatus(userId, newValue); // Appel de la fonction de mise à jour
                        },
                        activeColor: Colors.green,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}