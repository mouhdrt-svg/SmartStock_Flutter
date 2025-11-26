import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class InventoryApiService {
  final String authToken;

  // ⚠️ Ceci doit être remplacé par l'adresse réelle de votre serveur !
  static const String _baseUrl = 'https://your-smartstock-backend.com/api/inventory';

  InventoryApiService({required this.authToken});

  /// Fonction pour envoyer les données d'inventaire et effectuer une analyse d'anomalie via HTTP POST
  Future<Map<String, dynamic>> submitInventoryForAnomalyCheck({
    required String sku,
    required int actualQuantity,
  }) async {
    // Spécifier le chemin de l'API pour ajouter un nouvel article et effectuer la vérification
    final url = Uri.parse('$_baseUrl/check-anomaly');

    // Contenu des données à envoyer dans le corps de la requête (Body)
    final Map<String, dynamic> requestBody = {
      'sku': sku,
      'actual_quantity': actualQuantity,
    };

    // Les Headers (en-têtes de requête) qui incluent le Jeton d'Auth
    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $authToken', // Envoi du jeton
    };

    try {
      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(requestBody), // Conversion du corps en chaîne JSON
      );

      final responseBody = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Si le serveur retourne les champs 'anomaly_detected' et 'error_type'
        // Nous supposerons que le serveur envoie directement les données de vérification
        return {
          'success': true,
          'message': 'Données envoyées avec succès.',
          'statusCode': response.statusCode,
          'data': responseBody,
        };
      } else if (response.statusCode == 401) {
        return {
          'success': false,
          'message': 'Échec de l\'authentification. Jeton non valide ou expiré.',
          'statusCode': response.statusCode,
          'error': 'Non autorisé',
        };
      } else {
        return {
          'success': false,
          'message': 'Échec de la communication avec le serveur.',
          'statusCode': response.statusCode,
          'error': responseBody['message'] ?? 'Erreur serveur inconnue',
        };
      }
    } catch (e) {
      // Erreur réseau
      return {
        'success': false,
        'message': 'Erreur réseau ou serveur inaccessible.',
        'statusCode': 503,
        'error': e.toString(),
      };
    }
  }
}