import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Main Screen
class LeadTimeAnalyzerScreen extends StatefulWidget {
  const LeadTimeAnalyzerScreen({super.key});

  static const routeName = '/ai/lead_time';

  @override
  State<LeadTimeAnalyzerScreen> createState() => _LeadTimeAnalyzerScreenState();
}

class _LeadTimeAnalyzerScreenState extends State<LeadTimeAnalyzerScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for input fields
  final TextEditingController _orderController = TextEditingController();
  final TextEditingController _deliveryController = TextEditingController();
  final TextEditingController _inspectionController = TextEditingController();
  final TextEditingController _storageController = TextEditingController();

  bool _isLoading = false;
  bool _showResults = false;
  Map<String, dynamic>? _analysisResults;

  @override
  void dispose() {
    _orderController.dispose();
    _deliveryController.dispose();
    _inspectionController.dispose();
    _storageController.dispose();
    super.dispose();
  }

  Future<void> _analyzeLeadTime() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _showResults = false;
    });

    try {
      final orderDays = double.parse(_orderController.text);
      final deliveryDays = double.parse(_deliveryController.text);
      final inspectionDays = double.parse(_inspectionController.text);
      final storageDays = double.parse(_storageController.text);

      final totalLeadTime = orderDays + deliveryDays + inspectionDays + storageDays;

      // Call Gemini API
      final response = await _callGeminiAPI(
          orderDays,
          deliveryDays,
          inspectionDays,
          storageDays,
          totalLeadTime
      );

      setState(() {
        _analysisResults = {
          'orderDays': orderDays,
          'deliveryDays': deliveryDays,
          'inspectionDays': inspectionDays,
          'storageDays': storageDays,
          'totalLeadTime': totalLeadTime,
          'aiAnalysis': response,
        };
        _showResults = true;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur d\'analyse : $e')),
      );
    }
  }

  Future<Map<String, dynamic>> _callGeminiAPI(
      double order, double delivery, double inspection, double storage, double total
      ) async {
    const apiKey = 'AIzaSyAcFL39K6OZ1ARcNnFrnHeNgG29JZ0daH0';
    const apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash-exp:generateContent?key=$apiKey';

    final prompt = '''
Vous êtes un expert analyste en chaîne d'approvisionnement. Analysez les délais du cycle d'approvisionnement suivants :

Phase de commande : $order jour(s)
Phase de livraison : $delivery jour(s)
Phase d'inspection : $inspection jour(s)
Phase de stockage : $storage jour(s)
Délai total d'exécution : $total jour(s)

Fournissez une analyse complète au format JSON comprenant :
1. Identification de la phase la plus lente (goulot d'étranglement)
2. Évaluation de la performance (excellent/good/medium/poor)
3. Durée moyenne par phase
4. Trois recommandations pour améliorer la performance
5. Prévision future du délai après amélioration

All text responses (insights, recommendations) must be in FRENCH.
La réponse doit être en JSON uniquement avec les clés suivantes :
{
  "bottleneck": "Nom de la phase",
  "bottleneckReason": "Raison du ralentissement",
  "performance": "excellent/good/medium/poor",
  "averagePerStage": 6.0,
  "recommendations": ["Recommandation 1", "Recommandation 2", "Recommandation 3"],
  "forecast": "Prévision future",
  "improvementPercentage": 15
}
''';

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [{
            'parts': [{'text': prompt}]
          }],
          'generationConfig': {
            'temperature': 0.7,
            'topK': 40,
            'topP': 0.95,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates'][0]['content']['parts'][0]['text'];

        // Extract JSON from response
        final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(text);
        if (jsonMatch != null) {
          return jsonDecode(jsonMatch.group(0)!);
        }
      }

      throw Exception('Échec de la récupération de la réponse de l\'IA');
    } catch (e) {
      return _getDefaultAnalysis(order, delivery, inspection, storage, total);
    }
  }

  Map<String, dynamic> _getDefaultAnalysis(
      double order, double delivery, double inspection, double storage, double total
      ) {
    final stages = {
      'Commande': order,
      'Livraison': delivery,
      'Inspection': inspection,
      'Stockage': storage,
    };

    final bottleneck = stages.entries.reduce((a, b) => a.value > b.value ? a : b);
    final average = total / 4;

    String performance = 'good';
    if (total <= 10) performance = 'excellent';
    else if (total <= 20) performance = 'good';
    else if (total <= 30) performance = 'medium';
    else performance = 'poor';

    return {
      'bottleneck': 'Phase ${bottleneck.key}',
      'bottleneckReason': 'Prend trop de temps (${bottleneck.value.toStringAsFixed(1)} jour(s))',
      'performance': performance,
      'averagePerStage': average,
      'recommendations': [
        'Améliorer les opérations de la phase ${bottleneck.key} pour réduire le délai',
        'Utiliser un système de commande automatisé pour accélérer les validations',
        'Optimiser les procédures d\'inspection ou adopter des techniques de contrôle rapide',
      ],
      'forecast': 'En améliorant la phase ${bottleneck.key}, le délai d\'exécution pourrait être réduit à environ ${(total * 0.85).toStringAsFixed(1)} jour(s)',
      'improvementPercentage': 15,
    };
  }

  void _resetForm() {
    setState(() {
      _orderController.clear();
      _deliveryController.clear();
      _inspectionController.clear();
      _storageController.clear();
      _showResults = false;
      _analysisResults = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Lead Time Analyzer',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Analyseur du délai d\'exécution de la chaîne d\'approvisionnement',
                style: TextStyle(fontSize: 12)),
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.trending_up, color: Colors.blue),
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (!_showResults) _buildInputSection(),
            if (_showResults && _analysisResults != null)
              _buildResultsSection(_analysisResults!),
          ],
        ),
      ),
    );
  }

  Widget _buildInputSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: const [
                Icon(Icons.bar_chart, color: Colors.blue, size: 28),
                SizedBox(width: 8),
                Text(
                  'Analyse du cycle d\'approvisionnement',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 24),

            _buildStageCard(
              title: 'Phase de commande',
              subtitle: 'Délai entre la soumission et la validation de la commande',
              icon: Icons.inventory_2_outlined,
              iconColor: Colors.blue,
              controller: _orderController,
            ),
            const SizedBox(height: 16),

            _buildStageCard(
              title: 'Phase de livraison',
              subtitle: 'Délai entre l\'expédition et la réception',
              icon: Icons.local_shipping_outlined,
              iconColor: Colors.orange,
              controller: _deliveryController,
            ),
            const SizedBox(height: 16),

            _buildStageCard(
              title: 'Phase d\'inspection',
              subtitle: 'Temps consacré au contrôle qualité',
              icon: Icons.search,
              iconColor: Colors.green,
              controller: _inspectionController,
            ),
            const SizedBox(height: 16),

            _buildStageCard(
              title: 'Phase de stockage',
              subtitle: 'Délai jusqu\'au rangement définitif du produit',
              icon: Icons.warehouse_outlined,
              iconColor: Colors.purple,
              controller: _storageController,
            ),

            const SizedBox(height: 24),

            Row(
              children: const [
                Icon(Icons.access_time, size: 18, color: Colors.grey),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '* Veuillez saisir le délai en jours pour chaque phase du cycle d\'approvisionnement',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _analyzeLeadTime,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  'Analyser le délai d\'exécution',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStageCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required TextEditingController controller,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold
                        )),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    hintText: '0',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Requis';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Nombre invalide';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              const Text('jour(s)', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultsSection(Map<String, dynamic> results) {
    final total = results['totalLeadTime'] as double;
    final average = results['aiAnalysis']['averagePerStage'] as double;
    final performance = results['aiAnalysis']['performance'] as String;
    final bottleneck = results['aiAnalysis']['bottleneck'] as String;

    return Column(
      children: [
        // Header with button
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Résultats de l\'analyse',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              OutlinedButton.icon(
                onPressed: _resetForm,
                icon: const Icon(Icons.refresh),
                label: const Text('Nouvelle analyse'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Summary Cards
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  title: 'Moyenne par phase',
                  value: '${average.toStringAsFixed(1)} j',
                  icon: Icons.trending_up,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  title: 'Phase la plus lente',
                  value: bottleneck,
                  subtitle: 'Nécessite une amélioration urgente',
                  icon: Icons.warning_amber,
                  color: Colors.red,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  title: 'Délai total d\'exécution',
                  value: '${total.toStringAsFixed(1)} j',
                  badge: _getPerformanceBadge(performance),
                  icon: Icons.access_time,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
        ),

        // Stage Analysis Chart
        _buildStageChart(results),

        // Recommendations
        _buildRecommendations(results['aiAnalysis']['recommendations'] as List),

        // Forecast
        _buildForecast(results['aiAnalysis']),

        const SizedBox(height: 20),

        // Footer
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey[100],
          child: const Text(
            'Lead Time Analyzer 2025 © - Optimisation de l\'efficacité de la chaîne d\'approvisionnement',
            style: TextStyle(color: Colors.grey, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    String? subtitle,
    String? badge,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: color, width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Icon(icon, color: color, size: 28),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold
                ),
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
            ),
          ],
        ],
      ),
    );
  }

  String _getPerformanceBadge(String performance) {
    switch (performance) {
      case 'excellent': return 'Excellent';
      case 'good':      return 'Bon';
      case 'medium':    return 'Moyen';
      case 'poor':      return 'Faible';
      default:          return 'Bon';
    }
  }

  Widget _buildStageChart(Map<String, dynamic> results) {
    final stages = [
      {'name': 'Commande',   'value': results['orderDays'],      'color': Colors.orange},
      {'name': 'Livraison',  'value': results['deliveryDays'],   'color': Colors.green},
      {'name': 'Inspection', 'value': results['inspectionDays'], 'color': Colors.red},
      {'name': 'Stockage',   'value': results['storageDays'],    'color': Colors.grey},
    ];

    final maxValue = stages.map((s) => s['value'] as double).reduce((a, b) => a > b ? a : b);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Analyse des phases',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: stages.map((stage) {
                final value = stage['value'] as double;
                final height = (value / maxValue) * 180;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: height,
                          decoration: BoxDecoration(
                            color: stage['color'] as Color,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          stage['name'] as String,
                          style: const TextStyle(fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Jours',
            style: TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendations(List recommendations) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: const [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 8),
              Text(
                'Recommandations et solutions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...recommendations.asMap().entries.map((entry) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.blue,
                    child: Text(
                      '${entry.key + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildForecast(Map<String, dynamic> aiAnalysis) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: const [
              Icon(Icons.trending_down, color: Colors.blue),
              SizedBox(width: 8),
              Text(
                'Prévisions futures',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            aiAnalysis['forecast'],
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }
}