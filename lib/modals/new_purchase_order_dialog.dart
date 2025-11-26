import 'package:flutter/material.dart';

// ========================================================================
// 🛑 Fenêtre modale (Dialog) pour ajouter une nouvelle commande d'achat 🛑
// ========================================================================
class NewPurchaseOrderDialog extends StatelessWidget {
  const NewPurchaseOrderDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      // 🇫🇷 Titre traduit
      title: const Text("Ajouter une nouvelle commande d'achat", textAlign: TextAlign.left),
      content: SizedBox(
        width: 600, // Définition d'une largeur appropriée pour la boîte de dialogue
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, // Alignement à gauche pour le français
            children: [
              // Champ Fournisseur
              _buildTextField(label: "Nom du Fournisseur", icon: Icons.storefront_outlined),
              const SizedBox(height: 15),
              // Champ Responsable de la commande
              _buildTextField(label: "Responsable de la commande", icon: Icons.person_outline),
              const SizedBox(height: 15),
              // Champ Valeur estimée
              _buildTextField(label: "Valeur totale estimée (DA)", icon: Icons.attach_money, isNumeric: true),
              const SizedBox(height: 15),
              // Champ Date de livraison prévue
              _buildTextField(label: "Date de livraison prévue", icon: Icons.calendar_today_outlined),
              const SizedBox(height: 20),
              // Champ Description de la commande
              _buildTextField(label: "Description détaillée de la commande (Matériaux, quantités...)", icon: Icons.description_outlined, maxLines: 3),
            ],
          ),
        ),
      ),
      actions: [
        // 🇫🇷 Bouton Annuler (à gauche dans l'ordre LTR standard)
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Annuler", style: TextStyle(color: Colors.red)),
        ),
        // 🇫🇷 Bouton Sauvegarder (à droite dans l'ordre LTR standard)
        ElevatedButton.icon(
          onPressed: () {
            // Logique d'enregistrement de la nouvelle commande d'achat
            // Ceci doit être remplacé par la connexion à la base de données
            Navigator.of(context).pop();
          },
          icon: const Icon(Icons.save, size: 20),
          label: const Text("Enregistrer et Soumettre pour Approbation"),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4CAF50),
            foregroundColor: Colors.white,
          ),
        ),
      ], // L'ordre par défaut est conservé (pas de .reversed.toList())
    );
  }

  // Fonction d'aide pour construire les champs de texte
  Widget _buildTextField({required String label, required IconData icon, int maxLines = 1, bool isNumeric = false}) {
    return TextField(
      textAlign: TextAlign.left, // 🇫🇷 Alignement à gauche pour le français
      maxLines: maxLines,
      keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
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
    );
  }
}