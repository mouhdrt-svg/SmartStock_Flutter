// lib/screens/cote/add_product_page.dart

import 'package:flutter/material.dart';

class AddProductPage extends StatelessWidget {
  const AddProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          // 🇫🇷 Titre de l'AppBar
          "Ajouter un Nouveau Produit",
          style: TextStyle(color: Color(0xFF1A202C), fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1A202C)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Container(
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🇫🇷 Titre de section
              const Text("Informations de Base sur le Produit", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A202C))),
              const Divider(height: 30),

              // 🇫🇷 Champs de texte
              _buildTextField("Nom du Produit", "Entrez le nom complet du produit..."),
              const SizedBox(height: 20),

              Row(
                children: [
                  // 🇫🇷 Champs de texte
                  Expanded(child: _buildTextField("Prix Unitaire (\$)", "Ex: 150.50", keyboardType: TextInputType.number)),
                  const SizedBox(width: 20),
                  // 🇫🇷 Champs de texte
                  Expanded(child: _buildTextField("Quantité Disponible", "Ex: 250", keyboardType: TextInputType.number)),
                ],
              ),
              const SizedBox(height: 20),

              // 🇫🇷 Titre de section
              const Text("Données d'Enregistrement", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A202C))),
              const Divider(height: 30),

              Row(
                children: [
                  // 🇫🇷 Champs de texte
                  Expanded(
                      child: _buildTextField(
                          "Employé Enregistreur",
                          "Ex: Ahmed Ali",
                          readOnly: true,
                          initialValue: "Employé Actuel (A)",
                          color: Colors.grey.shade100
                      )
                  ),
                  const SizedBox(width: 20),
                  // 🇫🇷 Champs de texte
                  Expanded(
                      child: _buildTextField(
                          "Service",
                          "Ex: Stock | Achats",
                          readOnly: true,
                          initialValue: "Département de Stock",
                          color: Colors.grey.shade100
                      )
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  // 🇫🇷 Champs de texte
                  Expanded(child: _buildTextField("Fournisseur (Supplier)", "Choisir le fournisseur")),
                  const SizedBox(width: 20),
                  // 🇫🇷 Champs de texte
                  Expanded(child: _buildTextField("Catégorie", "Choisir la catégorie")),
                ],
              ),
              const SizedBox(height: 20),

              // 🇫🇷 Champs de texte
              _buildTextField("Description et Détails du Produit", "Ajouter les détails du produit et les remarques importantes...", maxLines: 4),
              const SizedBox(height: 30),

              Center(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // 🇫🇷 Message Snackbar
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sauvegarde des données du produit en cours...')),
                    );
                  },
                  icon: const Icon(Icons.save, size: 20),
                  // 🇫🇷 Texte du bouton
                  label: const Text("Enregistrer le Produit", style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CAF50),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String hint, {int maxLines = 1, bool readOnly = false, String? initialValue, Color? color, TextInputType keyboardType = TextInputType.text}) {
    // La logique de construction de _buildTextField n'a pas de texte arabe à traduire.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        TextFormField(
          textAlign: TextAlign.right,
          initialValue: initialValue,
          readOnly: readOnly,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: color ?? Colors.grey.shade50,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF4CAF50), width: 2)),
          ),
        ),
      ],
    );
  }
}