// Écran d'interface utilisateur (UI) pour la saisie des données d'inventaire

import 'package:flutter/material.dart';
import 'inventory_api_service.dart'; // Chemin d'importation mis à jour

class InventoryScanScreen extends StatefulWidget {
  final String userAuthToken; // Jeton d'authentification utilisateur

  const InventoryScanScreen({super.key, required this.userAuthToken});

  @override
  State<InventoryScanScreen> createState() => _InventoryScanScreenState();
}

class _InventoryScanScreenState extends State<InventoryScanScreen> {
  final _skuController = TextEditingController();
  final _quantityController = TextEditingController();
  // L'authToken doit être obtenu à partir du widget
  late final InventoryApiService _apiService = InventoryApiService(
    authToken: widget.userAuthToken, // ✅ Passer le jeton
  );
  String _message = 'Veuillez saisir les données d\'inventaire';
  bool _isLoading = false;

  void _submitInventory() async {
    final sku = _skuController.text.trim();
    final quantityText = _quantityController.text.trim();
    final actualQuantity = int.tryParse(quantityText);

    if (sku.isEmpty || actualQuantity == null) {
      setState(() {
        _message = 'Veuillez entrer une référence produit (SKU) et une quantité valides.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = 'Vérification des anomalies en cours...';
    });

    try {
      // ✅ Correction de l'appel : utiliser le nouveau nom de fonction et transmettre uniquement les paramètres requis
      final result = await _apiService.submitInventoryForAnomalyCheck(
        sku: sku,
        actualQuantity: actualQuantity,
      );

      setState(() {
        _isLoading = false;

        if (result['success'] == true) {
          final data = result['data'];

          // Nous supposons que le serveur envoie les données suivantes dans le corps JSON :
          // {'anomaly_detected': true/false, 'error_type': 'Mismatch'/'None', ...}

          if (data['anomaly_detected'] == true) {
            // Anomalie détectée (la quantité physique ne correspond pas à la quantité enregistrée)
            _message = '🚨 Anomalie détectée! Type d\'erreur: ${data['error_type'] ?? 'Inconnu'}';
          } else {
            // Aucune anomalie (la quantité est conforme)
            _message = '✅ Inventaire réussi: la quantité correspond au solde enregistré.';
          }

          // Effacer les champs pour un nouvel inventaire
          _skuController.clear();
          _quantityController.clear();

        } else {
          // Échec de la connexion ou erreur logique du serveur (par ex. 401 ou 500)
          _message = '❌ Erreur (Code: ${result['statusCode']}): ${result['error']}';
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _message = '❌ Erreur inattendue: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Écran d\'Inventaire Intelligent', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Entrez les données d\'inventaire pour la vérification automatique',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _skuController,
              decoration: InputDecoration(
                labelText: 'Référence Produit (SKU)',
                prefixIcon: const Icon(Icons.qr_code_scanner),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Quantité physique trouvée',
                prefixIcon: const Icon(Icons.inventory),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 40),
            if (_isLoading)
              const Center(child: CircularProgressIndicator(color: Colors.teal))
            else
              ElevatedButton.icon(
                onPressed: _submitInventory,
                icon: const Icon(Icons.check_circle_outline, size: 28),
                label: const Text(
                  'Confirmer l\'Inventaire et la Vérification',
                  style: TextStyle(fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 5,
                ),
              ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(
                _message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: _message.startsWith('🚨') ? Colors.red.shade700 : (_message.startsWith('✅') ? Colors.green.shade700 : Colors.black87),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}