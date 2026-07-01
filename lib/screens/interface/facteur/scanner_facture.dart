import 'package:flutter/material.dart';
import 'dart:async';

class ScannerFacture extends StatefulWidget {
  const ScannerFacture({super.key});

  @override
  State<ScannerFacture> createState() => _ScannerFactureState();
}

class _ScannerFactureState extends State<ScannerFacture> with SingleTickerProviderStateMixin {
  // Controllers
  final TextEditingController _invoiceNumberController = TextEditingController();
  final TextEditingController _clientNameController = TextEditingController();
  final TextEditingController _totalAmountController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  // Animation Controllers
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // État de l'application
  bool _isScanning = false;
  bool _isProcessing = false;
  double _scanProgress = 0.0;
  String _aiStatus = "En attente...";
  List<String> _aiSuggestions = [];
  Map<String, dynamic>? _extractedData;

  // Données AI (simulations avancées)
  int _confidenceScore = 0;
  String _detectedLanguage = "";
  List<Map<String, dynamic>> _detectedItems = [];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _invoiceNumberController.dispose();
    _clientNameController.dispose();
    _totalAmountController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  // 🤖 Simulation de scan OCR avec IA avancée
  Future<void> _pickAndProcessFile() async {
    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
      _aiStatus = "🔍 Analyse du document en cours...";
      _aiSuggestions.clear();
    });

    // Simulation d'étapes de traitement IA
    final steps = [
      "📄 Détection du document...",
      "🔎 Extraction du texte (OCR)...",
      "🧠 Analyse par IA (Deep Learning)...",
      "🏷️ Identification des champs...",
      "✅ Validation des données...",
    ];

    for (int i = 0; i < steps.length; i++) {
      await Future.delayed(const Duration(milliseconds: 800));
      setState(() {
        _scanProgress = (i + 1) / steps.length;
        _aiStatus = steps[i];
      });
    }

    // Simulation de données extraites
    await Future.delayed(const Duration(milliseconds: 500));

    setState(() {
      _isScanning = false;
      _isProcessing = true;
      _confidenceScore = 94;
      _detectedLanguage = "Français";

      // Données simulées extraites
      _extractedData = {
        'invoiceNumber': 'INV-2025-${DateTime.now().millisecondsSinceEpoch % 10000}',
        'clientName': 'Entreprise ABC Sarl',
        'totalAmount': '1,250.00',
        'date': '2025-11-27',
        'items': [
          {'description': 'Service Consulting', 'quantity': 3, 'price': 350.00},
          {'description': 'Maintenance Système', 'quantity': 1, 'price': 200.00},
        ],
      };

      _detectedItems = _extractedData!['items'] as List<Map<String, dynamic>>;

      // Remplissage automatique des champs
      _invoiceNumberController.text = _extractedData!['invoiceNumber'];
      _clientNameController.text = _extractedData!['clientName'];
      _totalAmountController.text = _extractedData!['totalAmount'];
      _dateController.text = _extractedData!['date'];

      // Suggestions IA
      _aiSuggestions = [
        "✨ Facture détectée avec un taux de confiance de 94%",
        "🎯 ${_detectedItems.length} articles identifiés automatiquement",
        "💡 Format de facture standard détecté",
        "⚠️ Vérifiez les montants avant validation",
      ];

      _aiStatus = "✅ Scan terminé avec succès!";
    });

    // Animation de succès
    _animationController.reset();
    _animationController.forward();
  }

  // 🎨 Construction de l'interface principale
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: _buildAppBar(),
      body: Row(
        children: [
          // Panneau gauche - Contrôles IA
          Expanded(
            flex: 2,
            child: _buildLeftPanel(),
          ),
          // Panneau droit - Aperçu et résultats
          Expanded(
            flex: 3,
            child: _buildRightPanel(),
          ),
        ],
      ),
    );
  }

  // AppBar avec design moderne
  AppBar _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.indigo.shade700,
      title: Row(
        children: [
          Icon(Icons.auto_awesome, color: Colors.amber.shade300),
          const SizedBox(width: 10),
          const Text(
            'Scanner Intelligent de Factures',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.help_outline),
          onPressed: () => _showHelpDialog(),
          tooltip: 'Aide',
        ),
      ],
    );
  }

  // Panneau gauche - Zone de scan et contrôles
  Widget _buildLeftPanel() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Carte de scan principale
            _buildScanCard(),
            const SizedBox(height: 20),

            // Statut IA
            _buildAIStatusCard(),
            const SizedBox(height: 20),

            // Suggestions IA
            if (_aiSuggestions.isNotEmpty) _buildAISuggestionsCard(),
          ],
        ),
      ),
    );
  }

  // Carte de scan avec animation
  Widget _buildScanCard() {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.indigo.shade50,
              Colors.blue.shade50,
            ],
          ),
        ),
        child: Column(
          children: [
            // Icône animée
            TweenAnimationBuilder(
              duration: const Duration(seconds: 2),
              tween: Tween<double>(begin: 0, end: 1),
              builder: (context, double value, child) {
                return Transform.scale(
                  scale: 0.8 + (value * 0.2),
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          Colors.indigo.shade400,
                          Colors.blue.shade600,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.indigo.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Icon(
                      _isScanning ? Icons.document_scanner : Icons.upload_file,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            Text(
              _isScanning ? 'Scan en cours...' : 'Prêt à scanner',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.indigo.shade900,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'Glissez votre fichier ou cliquez pour parcourir',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 30),

            // Barre de progression
            if (_isScanning) ...[
              LinearProgressIndicator(
                value: _scanProgress,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.indigo.shade600),
                minHeight: 8,
              ),
              const SizedBox(height: 10),
              Text(
                '${(_scanProgress * 100).toInt()}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo.shade700,
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Bouton de scan
            ElevatedButton.icon(
              onPressed: _isScanning ? null : _pickAndProcessFile,
              icon: Icon(_isScanning ? Icons.hourglass_empty : Icons.document_scanner),
              label: Text(
                _isScanning ? 'Traitement en cours...' : 'Scanner la Facture (OCR)',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 5,
              ),
            ),

            const SizedBox(height: 15),

            // Formats supportés
            Wrap(
              spacing: 8,
              children: [
                _buildFormatChip('PDF'),
                _buildFormatChip('JPG'),
                _buildFormatChip('PNG'),
                _buildFormatChip('TIFF'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormatChip(String format) {
    return Chip(
      label: Text(format, style: const TextStyle(fontSize: 11)),
      backgroundColor: Colors.indigo.shade100,
      padding: const EdgeInsets.all(4),
    );
  }

  // Carte de statut IA
  Widget _buildAIStatusCard() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.psychology, color: Colors.purple.shade600, size: 28),
                  const SizedBox(width: 10),
                  const Text(
                    'Statut de l\'IA',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const Divider(height: 20),
              Text(
                _aiStatus,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade700,
                  height: 1.4,
                ),
              ),

              if (_confidenceScore > 0) ...[
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Taux de confiance:', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      '$_confidenceScore%',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _confidenceScore > 85 ? Colors.green : Colors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: _confidenceScore / 100,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _confidenceScore > 85 ? Colors.green : Colors.orange,
                  ),
                  minHeight: 6,
                ),
              ],

              if (_detectedLanguage.isNotEmpty) ...[
                const SizedBox(height: 15),
                Row(
                  children: [
                    Icon(Icons.language, size: 20, color: Colors.blue.shade600),
                    const SizedBox(width: 8),
                    Text('Langue détectée: $_detectedLanguage'),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Carte de suggestions IA
  Widget _buildAISuggestionsCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.amber.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb, color: Colors.amber.shade700, size: 28),
                const SizedBox(width: 10),
                const Text(
                  'Suggestions IA',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 20),
            ..._aiSuggestions.map((suggestion) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(fontSize: 18)),
                  Expanded(
                    child: Text(
                      suggestion,
                      style: const TextStyle(fontSize: 14, height: 1.4),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  // Panneau droit - Formulaire et résultats
  Widget _buildRightPanel() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Données extraites',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                if (_isProcessing)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, size: 18, color: Colors.green.shade700),
                        const SizedBox(width: 6),
                        Text(
                          'Données extraites',
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 20),

            // Formulaire
            _buildFormCard(),

            const SizedBox(height: 20),

            // Articles détectés
            if (_detectedItems.isNotEmpty) _buildDetectedItemsCard(),

            const SizedBox(height: 30),

            // Boutons d'action
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  // Carte du formulaire
  Widget _buildFormCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTextField(
              controller: _invoiceNumberController,
              label: 'Numéro de Facture',
              icon: Icons.numbers,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _clientNameController,
              label: 'Nom du Client',
              icon: Icons.person,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _dateController,
              label: 'Date',
              icon: Icons.calendar_today,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _totalAmountController,
              label: 'Montant Total (\$)',
              icon: Icons.attach_money,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.indigo.shade600),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.indigo.shade600, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }

  // Carte des articles détectés
  Widget _buildDetectedItemsCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.inventory_2, color: Colors.green.shade600, size: 24),
                const SizedBox(width: 10),
                const Text(
                  'Articles détectés',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 20),
            ..._detectedItems.asMap().entries.map((entry) {
              final item = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['description'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            'Qté: ${item['quantity']}',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '\$${item['price'].toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // Boutons d'action
  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _isProcessing ? _saveInvoice : null,
            icon: const Icon(Icons.save),
            label: const Text('Enregistrer', style: TextStyle(fontSize: 16)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _resetForm,
            icon: const Icon(Icons.refresh),
            label: const Text('Réinitialiser', style: TextStyle(fontSize: 16)),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.grey.shade700,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              side: BorderSide(color: Colors.grey.shade400),
            ),
          ),
        ),
      ],
    );
  }

  // Fonctions d'action
  void _saveInvoice() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 10),
            const Text('Facture enregistrée avec succès!'),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    Navigator.pop(context, _extractedData);
  }

  void _resetForm() {
    setState(() {
      _invoiceNumberController.clear();
      _clientNameController.clear();
      _totalAmountController.clear();
      _dateController.clear();
      _isProcessing = false;
      _confidenceScore = 0;
      _detectedLanguage = "";
      _aiSuggestions.clear();
      _detectedItems.clear();
      _aiStatus = "En attente...";
    });
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.help_outline, color: Colors.indigo),
            SizedBox(width: 10),
            Text('Guide d\'utilisation'),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('1. Cliquez sur "Scanner la Facture"'),
              SizedBox(height: 8),
              Text('2. L\'IA analyse automatiquement le document'),
              SizedBox(height: 8),
              Text('3. Vérifiez les données extraites'),
              SizedBox(height: 8),
              Text('4. Modifiez si nécessaire'),
              SizedBox(height: 8),
              Text('5. Enregistrez la facture'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Compris'),
          ),
        ],
      ),
    );
  }
}