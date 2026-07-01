import 'package:flutter/material.dart';
import 'dart:async';

// **ملاحظة:** تم تحويل الكلاس إلى StatefulWidget
class ScannerVenteScreen extends StatefulWidget {
  const ScannerVenteScreen({super.key});

  @override
  State<ScannerVenteScreen> createState() => _ScannerVenteScreenState();
}

class _ScannerVenteScreenState extends State<ScannerVenteScreen> with SingleTickerProviderStateMixin {
  // Controllers for extracted data
  final TextEditingController _orderNumberController = TextEditingController();
  final TextEditingController _supplierNameController = TextEditingController();
  final TextEditingController _totalAmountController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  // Animation Controllers
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Application State
  bool _isScanning = false;
  bool _isProcessing = false;
  double _scanProgress = 0.0;
  String _aiStatus = "En attente...";
  List<String> _aiSuggestions = [];
  Map<String, dynamic>? _extractedData;

  // AI Simulation Data (advanced)
  int _confidenceScore = 0;
  String _detectedLanguage = "";
  List<Map<String, dynamic>> _detectedItems = [];

  // 1. Initialization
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

  // 2. Disposal
  @override
  void dispose() {
    _animationController.dispose();
    _orderNumberController.dispose();
    _supplierNameController.dispose();
    _totalAmountController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  // 3. AI Scan Simulation Logic
  Future<void> _pickAndProcessFile() async {
    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
      _aiStatus = "🔍 Analyse du Bon de Commande en cours...";
      _aiSuggestions.clear();
    });

    // Simulation d'étapes de traitement IA
    final steps = [
      "📄 Détection du document...",
      "🔎 Extraction du texte (OCR)...",
      "🧠 Analyse par IA (Reconnaissance de Structure)...",
      "🏷️ Identification des champs: N° Commande, Fournisseur...",
      "✅ Validation des données...",
    ];

    for (int i = 0; i < steps.length; i++) {
      await Future.delayed(const Duration(milliseconds: 800));
      setState(() {
        _scanProgress = (i + 1) / steps.length;
        _aiStatus = steps[i];
      });
    }

    // Simulation de données extraites pour Bon de Commande
    await Future.delayed(const Duration(milliseconds: 500));

    setState(() {
      _isScanning = false;
      _isProcessing = true;
      _confidenceScore = 96;
      _detectedLanguage = "Français";

      _extractedData = {
        'orderNumber': 'BC-${DateTime.now().millisecondsSinceEpoch % 10000}-V',
        'supplierName': 'Société Alpha-Tech',
        'totalAmount': '5,800.00',
        'date': '2025-11-27',
        'items': [
          {'description': 'Clavier Mécanique RGB', 'quantity': 20, 'price': 150.00},
          {'description': 'Souris Sans Fil Pro', 'quantity': 15, 'price': 90.00},
        ],
      };

      _detectedItems = _extractedData!['items'] as List<Map<String, dynamic>>;

      // Automatic Field Filling
      _orderNumberController.text = _extractedData!['orderNumber'];
      _supplierNameController.text = _extractedData!['supplierName'];
      _totalAmountController.text = _extractedData!['totalAmount'];
      _dateController.text = _extractedData!['date'];

      // AI Suggestions
      _aiSuggestions = [
        "✨ Bon de Commande détecté avec un taux de confiance de 96%",
        "🎯 ${_detectedItems.length} articles identifiés dans l'inventaire",
        "💡 Le numéro de commande est unique dans la base de données",
        "⚠️ Vérifiez la conformité des prix unitaires",
      ];

      _aiStatus = "✅ Scan terminé avec succès! Prêt pour l'enregistrement.";
    });

    _animationController.reset();
    _animationController.forward();
  }

  // 4. Interface Construction
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: _buildAppBar(),
      body: Row(
        children: [
          // Left Panel - AI Controls
          Expanded(
            flex: 2,
            child: _buildLeftPanel(),
          ),
          // Right Panel - Preview and Results
          Expanded(
            flex: 3,
            child: _buildRightPanel(),
          ),
        ],
      ),
    );
  }

  // --- Widgets ---

  AppBar _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.teal.shade700, // Couleur Teal pour Ventes
      title: Row(
        children: [
          Icon(Icons.qr_code_scanner, color: Colors.amber.shade300),
          const SizedBox(width: 10),
          const Text(
            'Scanner Bon de Commande (AI)',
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

  Widget _buildLeftPanel() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildScanCard(),
            const SizedBox(height: 20),
            _buildAIStatusCard(),
            const SizedBox(height: 20),
            if (_aiSuggestions.isNotEmpty) _buildAISuggestionsCard(),
          ],
        ),
      ),
    );
  }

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
              Colors.teal.shade50, // Teal Gradient
              Colors.lightGreen.shade50,
            ],
          ),
        ),
        child: Column(
          children: [
            // Animated Icon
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
                          Colors.teal.shade400, // Teal colors
                          Colors.green.shade600,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.teal.withOpacity(0.3),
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
                color: Colors.teal.shade900,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'Glissez votre Bon de Commande ou cliquez pour parcourir',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 30),

            // Progress Bar
            if (_isScanning) ...[
              LinearProgressIndicator(
                value: _scanProgress,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.teal.shade600),
                minHeight: 8,
              ),
              const SizedBox(height: 10),
              Text(
                '${(_scanProgress * 100).toInt()}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.teal.shade700,
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Scan Button
            ElevatedButton.icon(
              onPressed: _isScanning ? null : _pickAndProcessFile,
              icon: Icon(_isScanning ? Icons.hourglass_empty : Icons.document_scanner),
              label: Text(
                _isScanning ? 'Traitement en cours...' : 'Scanner le Bon de Commande',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal.shade600, // Teal color
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 5,
              ),
            ),

            const SizedBox(height: 15),

            // Supported Formats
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
      backgroundColor: Colors.teal.shade100, // Teal color
      padding: const EdgeInsets.all(4),
    );
  }

  // AI Status Card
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
                        color: _confidenceScore > 90 ? Colors.green : Colors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: _confidenceScore / 100,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _confidenceScore > 90 ? Colors.green : Colors.orange,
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

  // AI Suggestions Card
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

  // Right Panel - Form and Results
  Widget _buildRightPanel() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Données extraites du Bon de Commande',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                if (_isProcessing)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, size: 18, color: Colors.teal.shade700),
                        const SizedBox(width: 6),
                        Text(
                          'Données extraites',
                          style: TextStyle(
                            color: Colors.teal.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 20),

            // Form
            _buildFormCard(),

            const SizedBox(height: 20),

            // Detected Items
            if (_detectedItems.isNotEmpty) _buildDetectedItemsCard(),

            const SizedBox(height: 30),

            // Action Buttons
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  // Form Card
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
              controller: _orderNumberController,
              label: 'Numéro de Bon de Commande',
              icon: Icons.receipt_long,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _supplierNameController,
              label: 'Nom du Fournisseur/Client',
              icon: Icons.business,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _dateController,
              label: 'Date de Commande',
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
        prefixIcon: Icon(icon, color: Colors.teal.shade600), // Teal color
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.teal.shade600, width: 2), // Teal color
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }

  // Detected Items Card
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
                Icon(Icons.inventory_2, color: Colors.teal.shade600, size: 24), // Teal color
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
                  color: Colors.teal.shade50, // Teal background
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.teal.shade200),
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
                        color: Colors.teal.shade700, // Teal color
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

  // Action Buttons
  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _isProcessing ? _saveOrder : null,
            icon: const Icon(Icons.save),
            label: const Text('Enregistrer la Commande', style: TextStyle(fontSize: 16)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal.shade600, // Teal color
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

  // Action Functions
  void _saveOrder() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 10),
            const Text('Bon de Commande enregistré avec succès!'),
          ],
        ),
        backgroundColor: Colors.teal,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    Navigator.pop(context, _extractedData);
  }

  void _resetForm() {
    setState(() {
      _orderNumberController.clear();
      _supplierNameController.clear();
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
        title: Row(
          children: [
            Icon(Icons.help_outline, color: Colors.teal.shade700),
            const SizedBox(width: 10),
            const Text('Guide d\'utilisation'),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('1. Cliquez sur "Scanner le Bon de Commande"'),
              SizedBox(height: 8),
              Text('2. L\'IA analyse automatiquement le document'),
              SizedBox(height: 8),
              Text('3. Vérifiez les données extraites (N° Commande, Articles...)'),
              SizedBox(height: 8),
              Text('4. Modifiez les champs nécessaires'),
              SizedBox(height: 8),
              Text('5. Enregistrez la commande dans le système'),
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