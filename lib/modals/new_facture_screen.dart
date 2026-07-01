// File: new_facture_screen.dart
import 'package:flutter/material.dart';

class NewFactureScreen extends StatelessWidget {
  const NewFactureScreen({super.key, required String startMode});

  @override
  Widget build(BuildContext context) {
    // Utiliser Scaffold pour fournir la structure d'écran de base (AppBar, body)
    return Scaffold(
      appBar: AppBar(
        // Bouton de retour intégré à l'AppBar
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A202C)),
          onPressed: () {
            // Utiliser Navigator.pop pour revenir à l'écran précédent (FacturesScreen)
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Créer une Nouvelle Facture 🧾',
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A202C)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      backgroundColor: const Color(0xFFF5F7FA), // couleur de fond claire
      body: Center(
        child: Container(
          width: 600, // Définition de la largeur du formulaire sur les grands écrans
          padding: const EdgeInsets.all(30),
          margin: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 5,
                blurRadius: 7,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Détails du Client et des Produits',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF8B4513)),
                ),
                const Divider(height: 30),

                // Champ Nom du Client
                const Padding(
                  padding: EdgeInsets.only(bottom: 15.0),
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Nom du Client',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                ),

                // Champ Date de la Facture
                const Padding(
                  padding: EdgeInsets.only(bottom: 15.0),
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Date de la Facture',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    readOnly: true, // Pour empêcher la saisie manuelle, un sélecteur de date peut être utilisé
                  ),
                ),

                const SizedBox(height: 20),
                const Text(
                  'Liste des Produits/Services',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Divider(height: 15),

                // Bouton Ajouter un Article (Exemple)
                Center(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Logique d'ajout d'une nouvelle ligne de produit
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Ligne de produit ajoutée (simulée)'))
                      );
                    },
                    icon: const Icon(Icons.add_box_outlined, color: Color(0xFF8B4513)),
                    label: const Text('Ajouter un produit/service'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: const Color(0xFF8B4513),
                      backgroundColor: const Color(0xFFF5EFE6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Bouton Enregistrer la Facture
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Logique d'enregistrement de la facture
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('✅ Facture enregistrée avec succès !'))
                      );
                    },
                    icon: const Icon(Icons.save, color: Colors.white),
                    label: const Text(
                      'Enregistrer et Envoyer la Facture',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B4513),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}