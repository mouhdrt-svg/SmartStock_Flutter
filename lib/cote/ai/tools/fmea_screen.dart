import 'package:flutter/material.dart';
import 'dart:async';

class FMEAScreen extends StatefulWidget {
  const FMEAScreen({super.key});

  static const routeName = '/ai/fmea';

  @override
  State<FMEAScreen> createState() => _FMEAScreenState();
}

class _FMEAScreenState extends State<FMEAScreen> {
  final _formKey = GlobalKey<FormState>();

  // Contrôleurs de formulaire
  final _failureModeController = TextEditingController();
  final _failureCauseController = TextEditingController();
  final _failureEffectController = TextEditingController();
  final _existingControlsController = TextEditingController();

  // Valeurs de formulaire
  int _severity = 5;
  int _occurrence = 3;
  int _detection = 9;
  String _processStep = 'Production';
  final Set<String> _selectedKPIs = {};

  // Résultats d'analyse
  bool _isLoading = false;
  Map<String, dynamic>? _analysisResults;

  final List<String> _kpiOptions = [
    'Délai (Lead Time)',
    'Précision du stock',
    'Qualité du produit',
    'TRE (OEE)',
    'Satisfaction client'
  ];

  final List<String> _processSteps = [
    'Entrepôt',
    'Chaîne d’approvisionnement',
    'Approvisionnement',
    'Production',
    'Qualité',
    'Distribution'
  ];

  @override
  void dispose() {
    _failureModeController.dispose();
    _failureCauseController.dispose();
    _failureEffectController.dispose();
    _existingControlsController.dispose();
    super.dispose();
  }

  int _calculateRPN() {
    return _severity * _occurrence * _detection;
  }

  Map<String, dynamic> _getRPNLevel(int rpn) {
    if (rpn >= 100) {
      return {
        'label': 'CRITIQUE',
        'color': Colors.red,
        'bgColor': Colors.red.shade100
      };
    } else if (rpn >= 80) {
      return {
        'label': 'ÉLEVÉ',
        'color': Colors.orange,
        'bgColor': Colors.orange.shade100
      };
    } else if (rpn >= 40) {
      return {
        'label': 'MOYEN',
        'color': Colors.yellow.shade700,
        'bgColor': Colors.yellow.shade100
      };
    }
    return {
      'label': 'FAIBLE',
      'color': Colors.green,
      'bgColor': Colors.green.shade100
    };
  }

  Future<void> _generateAnalysis() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Simulation de l'appel API
    await Future.delayed(const Duration(milliseconds: 1500));

    final rpn = _calculateRPN();
    final level = _getRPNLevel(rpn);
    final kpisText = _selectedKPIs.isNotEmpty ? _selectedKPIs.join(', ') : 'plusieurs indicateurs';

    setState(() {
      _analysisResults = {
        'rpn': rpn,
        'level': level,
        'interpretation': 'Le mode de défaillance "${_failureModeController.text}" (détérioration/dommage du produit) causé par "${_failureCauseController.text}" (dysfonctionnement/panne) conduit à "${_failureEffectController.text}" (problèmes techniques). Bien que la gravité actuelle (G=$_severity) indique un impact modéré, le score de détection élevé (D=$_detection) suggère que ce problème est rarement intercepté avant d\'atteindre les processus en aval ou les clients, ce qui exacerbe considérablement son impact sur $kpisText. La fréquence d\'occurrence (O=$_occurrence) est relativement faible, mais la combinaison d\'une gravité modérée et d\'une très faible capacité de détection se traduit par un IPR élevé de $rpn, indiquant un domaine d\'amélioration critique, notamment en ce qui concerne les capacités de détection pour prévenir la propagation des problèmes techniques.',
        'preventiveActions': [
          {
            'title': 'Mettre en place un programme de maintenance préventive proactive',
            'description': 'Développer et mettre en œuvre un calendrier de maintenance préventive robuste pour tous les équipements de production critiques. Cela comprend des inspections régulières, la lubrification, le remplacement des pièces selon les recommandations du fabricant et les heures de fonctionnement, et des vérifications de performance.',
            'priority': 'Élevée',
            'department': 'Service de Maintenance',
            'cost': 'Moyen'
          },
          {
            'title': 'Formation des opérateurs sur l\'entretien des équipements',
            'description': 'Fournir une formation complète à tous les opérateurs de production sur le fonctionnement correct des équipements, les vérifications de routine et l\'identification précoce des signes d\'usure ou de panne imminente.',
            'priority': 'Moyenne',
            'department': 'Service de Production / RH',
            'cost': 'Faible'
          },
          {
            'title': 'Assurance qualité des fournisseurs pour les pièces critiques',
            'description': 'Établir un programme robuste d\'assurance qualité des fournisseurs pour les composants d\'équipement critiques. Cela inclut des audits de fournisseurs, l\'inspection des matériaux entrants (IQC) et le suivi des performances.',
            'priority': 'Moyenne',
            'department': 'Achats / Assurance Qualité',
            'cost': 'Moyen'
          }
        ],
        'detectiveActions': [
          {
            'title': 'Points de contrôle qualité automatisés (Inspection en ligne)',
            'description': 'Installer des capteurs automatisés et des systèmes de vision aux étapes critiques du processus de production pour détecter immédiatement après leur création les défauts de produit ou les déviations indiquant un dysfonctionnement de l\'équipement.',
            'priority': 'Élevée',
            'department': 'Production / Ingénierie',
            'cost': 'Élevé'
          },
          {
            'title': 'Mise en œuvre du contrôle statistique des processus (SPC)',
            'description': 'Mettre en œuvre le Contrôle Statistique des Processus (SPC) pour les paramètres clés du processus. Utiliser des cartes de contrôle pour surveiller la stabilité du processus et identifier les tendances ou les conditions hors de contrôle.',
            'priority': 'Élevée',
            'department': 'Assurance Qualité / Production',
            'cost': 'Moyen'
          }
        ],
        'correctiveActions': [
          {
            'title': 'Protocole dédié de ségrégation des défauts',
            'description': 'Établir un protocole clair et immédiat pour la ségrégation de tout lot défectueux ou affecté détecté. Cela comprend des zones de quarantaine dédiées, un étiquetage clair et un processus pour prévenir toute utilisation ou expédition accidentelle.',
            'priority': 'Élevée',
            'department': 'Production / Contrôle Qualité',
            'cost': 'Faible'
          },
          {
            'title': 'Cadre d\'Analyse des Causes Racines (ACR)',
            'description': 'Mettre en œuvre un cadre structuré d\'Analyse des Causes Racines (par exemple, 5 Pourquoi, Diagramme en arête de poisson) pour enquêter de manière approfondie sur chaque cas de dysfonctionnement entraînant des dommages au produit.',
            'priority': 'Élevée',
            'department': 'Assurance Qualité / Ingénierie',
            'cost': 'Faible'
          }
        ],
        'projectedRPN': 24,
        'reduction': 82
      };
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Analyse AMDEC – FMEA', style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Carte d'entête
              _buildHeaderCard(),
              const SizedBox(height: 16),

              // Formulaire de saisie
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildFailureDefinitionCard(),
                    const SizedBox(height: 16),
                    _buildRiskScoringCard(),
                    const SizedBox(height: 16),
                    _buildControlsContextCard(),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Bouton Générer
              _buildGenerateButton(),

              const SizedBox(height: 24),

              // Résultats
              if (_analysisResults != null) ...[
                _buildRPNCard(),
                const SizedBox(height: 16),
                _buildInterpretationCard(),
                const SizedBox(height: 16),
                _buildRecommendationsCard(),
                const SizedBox(height: 16),
                _buildRiskReductionCard(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            const Text('🧪⚠️', style: TextStyle(fontSize: 40)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Analyse AMDEC – FMEA',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Analyse automatique des défaillances, causes, effets et criticité IPR via IA',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.help_outline),
              onPressed: () {
                _showGuideDialog();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFailureDefinitionCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Définition de la Défaillance',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Définissez le mode de défaillance, la cause et l\'effet',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),

            _buildTextField(
              controller: _failureModeController,
              label: 'Mode de Défaillance *',
              hint: 'Détérioration du produit',
            ),
            const SizedBox(height: 16),

            _buildTextField(
              controller: _failureCauseController,
              label: 'Cause de la Défaillance *',
              hint: 'Dysfonctionnement de l\'équipement',
            ),
            const SizedBox(height: 16),

            _buildTextField(
              controller: _failureEffectController,
              label: 'Effet de la Défaillance *',
              hint: 'Problèmes techniques / Défauts qualité',
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskScoringCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notation du Risque',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Évaluez la gravité, la fréquence d\'occurrence et la détection',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),

            _buildDropdownWithTooltip(
              label: 'Gravité (G) *',
              value: _severity,
              tooltip: 'G = Degré d\'importance de l\'impact de la défaillance sur le client ou la performance.',
              onChanged: (val) => setState(() => _severity = val!),
            ),
            const SizedBox(height: 16),

            _buildDropdownWithTooltip(
              label: 'Occurrence (O) *',
              value: _occurrence,
              tooltip: 'O = Fréquence attendue d\'apparition de la défaillance.',
              onChanged: (val) => setState(() => _occurrence = val!),
            ),
            const SizedBox(height: 16),

            _buildDropdownWithTooltip(
              label: 'Détection (D) *',
              value: _detection,
              tooltip: 'D = Capacité du système à détecter cette défaillance avant qu\'elle ne se produise ou n\'atteigne le client (Score élevé = mauvaise détection).',
              onChanged: (val) => setState(() => _detection = val!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlsContextCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Contrôles & Contexte',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Informations supplémentaires pour améliorer l\'analyse par l\'IA',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _existingControlsController,
                    label: 'Contrôles Existants',
                    hint: 'Ex: Inspection visuelle après production',
                    maxLines: 3,
                    required: false,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Étape du Processus',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _processStep,
                            isExpanded: true,
                            items: _processSteps.map((step) {
                              return DropdownMenuItem(value: step, child: Text(step));
                            }).toList(),
                            onChanged: (val) => setState(() => _processStep = val!),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            const Text(
              'Indicateurs Clés Impactés (KPIs)',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _kpiOptions.map((kpi) {
                final isSelected = _selectedKPIs.contains(kpi);
                return FilterChip(
                  label: Text(kpi),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedKPIs.add(kpi);
                      } else {
                        _selectedKPIs.remove(kpi);
                      }
                    });
                  },
                  selectedColor: Colors.blue.shade600,
                  checkmarkColor: Colors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenerateButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : _generateAnalysis,
        icon: _isLoading
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
        )
            : const Text('🤖', style: TextStyle(fontSize: 20)),
        label: Text(
          _isLoading ? 'Analyse en cours...' : 'Générer l\'Analyse AMDEC',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue.shade600,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Widget _buildRPNCard() {
    final rpn = _analysisResults!['rpn'] as int;
    final level = _analysisResults!['level'] as Map<String, dynamic>;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Indice de Priorité du Risque (IPR)',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: level['color'],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    level['label'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'IPR = $rpn',
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
            ),
            Text(
              '(G: $_severity × O: $_occurrence × D: $_detection)',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInterpretationCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Interprétation par l\'IA',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              _analysisResults!['interpretation'],
              style: TextStyle(color: Colors.grey.shade700, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationsCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Actions Recommandées par l\'IA',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            _buildActionSection(
              title: 'Actions Préventives',
              icon: Icons.check_circle,
              iconColor: Colors.purple,
              actions: _analysisResults!['preventiveActions'],
            ),
            const SizedBox(height: 20),

            _buildActionSection(
              title: 'Actions de Détection',
              icon: Icons.search,
              iconColor: Colors.blue,
              actions: _analysisResults!['detectiveActions'],
            ),
            const SizedBox(height: 20),

            _buildActionSection(
              title: 'Actions Correctives',
              icon: Icons.build,
              iconColor: Colors.orange,
              actions: _analysisResults!['correctiveActions'],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionSection({
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<dynamic> actions,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: iconColor),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...actions.map((action) => _buildActionCard(action)).toList(),
      ],
    );
  }

  Widget _buildActionCard(Map<String, dynamic> action) {
    Color priorityColor;
    Color priorityBgColor;

    switch (action['priority']) {
      case 'Élevée':
        priorityColor = Colors.red.shade700;
        priorityBgColor = Colors.red.shade100;
        break;
      case 'Moyenne':
        priorityColor = Colors.blue.shade700;
        priorityBgColor = Colors.blue.shade100;
        break;
      default:
        priorityColor = Colors.green.shade700;
        priorityBgColor = Colors.green.shade100;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  action['title'],
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: priorityBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  action['priority'],
                  style: TextStyle(
                    color: priorityColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            action['description'],
            style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.person, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 4),
              Text(
                action['department'],
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
              const SizedBox(width: 16),
              Icon(Icons.attach_money, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 4),
              Text(
                'Coût: ${action['cost']}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRiskReductionCard() {
    final currentRPN = _analysisResults!['rpn'] as int;
    final projectedRPN = _analysisResults!['projectedRPN'] as int;
    final reduction = _analysisResults!['reduction'] as int;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Potentiel de Réduction du Risque',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(
                      'IPR Actuel',
                      style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$currentRPN',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    const Icon(Icons.arrow_forward, size: 32),
                    const SizedBox(height: 8),
                    Text(
                      '$reduction% de réduction',
                      style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      'IPR Projeté',
                      style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$projectedRPN',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    bool required = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
            children: required
                ? [
              const TextSpan(
                text: ' *',
                style: TextStyle(color: Colors.red),
              ),
            ]
                : [],
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.blue.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.blue, width: 2),
            ),
          ),
          validator: required
              ? (value) {
            if (value == null || value.isEmpty) {
              return 'Ce champ est obligatoire';
            }
            return null;
          }
              : null,
        ),
      ],
    );
  }

  Widget _buildDropdownWithTooltip({
    required String label,
    required int value,
    required String tooltip,
    required void Function(int?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            RichText(
              text: TextSpan(
                text: label,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
                children: const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: Colors.red),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Tooltip(
              message: tooltip,
              child: Icon(Icons.help_outline, size: 16, color: Colors.grey.shade600),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: value,
              isExpanded: true,
              items: List.generate(10, (i) => i + 1).map((num) {
                return DropdownMenuItem(value: num, child: Text('$num -'));
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  void _showGuideDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Guide AMDEC'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '1. Remplissez le Mode de Défaillance, la Cause et l\'Effet',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('Décrivez ce qui peut échouer, pourquoi cela échoue, et ce qui se passe lorsque cela échoue.'),
              SizedBox(height: 16),
              Text(
                '2. Évaluez la Gravité, l\'Occurrence et la Détection (1-10)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('Des chiffres plus élevés = un risque plus grand (sauf pour la détection où un score élevé = mauvaise détection).'),
              SizedBox(height: 16),
              Text(
                '3. Ajoutez du Contexte (optionnel)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('Incluez les contrôles existants, l\'étape du processus et les KPI impactés pour une meilleure analyse par l\'IA.'),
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