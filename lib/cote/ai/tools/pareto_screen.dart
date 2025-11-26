import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

class ParetoScreen extends StatefulWidget {
  const ParetoScreen({super.key});

  static const routeName = '/ai/pareto';

  @override
  State<ParetoScreen> createState() => _ParetoScreenState();
}

class _ParetoScreenState extends State<ParetoScreen> {
  // Data Source
  String _dataSource = 'paste'; // upload, paste, database
  final _csvDataController = TextEditingController();

  // Settings
  String _metricType = 'Count';
  String _groupBy = 'Item';
  String _dbTable = 'Sales';
  int _topN = 10;

  // Analysis Results
  bool _isLoading = false;
  Map<String, dynamic>? _analysisResults;

  final List<String> _metricTypes = ['Count', 'Cost', 'Lost Units', 'Downtime'];
  final List<String> _groupByOptions = ['Item', 'Category', 'Supplier', 'Cause'];
  final List<String> _dbTables = [
    'Sales',
    'Returns',
    'Stockouts',
    'Supplier Delays',
    'Quality Issues'
  ];

  // بيانات CSV الافتراضية للتحليل
  // التنسيق: item,category,metric_value
  final String _defaultCsvData = '''Item,Category,Metric_Value
Item A,Electronics,300
Supplier X,Suppliers,180
Item B,Electronics,120
Item C,Packaging,80
Item D,Electronics,50
Item E,Packaging,30
Item F,Electronics,20
Item G,Packaging,20
Item H,Packaging,5
Item I,Other,5''';


  @override
  void initState() {
    super.initState();
    // لملء حقل اللصق الافتراضي عند بدء التشغيل
    _csvDataController.text = _defaultCsvData;
  }

  @override
  void dispose() {
    _csvDataController.dispose();
    super.dispose();
  }

  // ====================================================================
  // 💡 منطق تحليل باريتو الفعلي
  // ====================================================================

  Map<String, dynamic>? _performParetoAnalysis(
      String rawCsvData, String groupByField, String metricType) {
    if (rawCsvData.trim().isEmpty) return null;

    try {
      final lines = rawCsvData.trim().split('\n');
      if (lines.length <= 1) return null;

      // 1. تحليل الرؤوس وتحديد الفهارس
      final headers = lines.first.split(',').map((e) => e.trim().toLowerCase()).toList();

      // نبحث عن حقل المجموعة وحقل القيمة
      final groupByIndex = headers.indexOf(groupByField.toLowerCase());
      // نفترض أن حقل القيمة دائمًا موجود في العمود الذي يحمل القيمة "Metric_Value"
      final metricValueIndex = headers.indexOf('metric_value');

      if (groupByIndex == -1 || metricValueIndex == -1) {
        // يمكنك إظهار رسالة خطأ هنا
        print('Error: CSV headers must contain $groupByField and Metric_Value.');
        return null;
      }

      // 2. تجميع البيانات وحساب المجموع الكلي
      final Map<String, double> groupedData = {};
      final Map<String, String> itemCategories = {}; // لحفظ الفئة الأصلية
      double totalValue = 0.0;

      for (var i = 1; i < lines.length; i++) {
        final values = lines[i].split(',').map((e) => e.trim()).toList();

        if (values.length > metricValueIndex && values.length > groupByIndex) {
          final key = values[groupByIndex];
          // نفترض أن الفئة هي العمود الثاني (لتطابق النموذج)
          final category = values.length > 1 ? values[1] : 'N/A';
          final metricValue = double.tryParse(values[metricValueIndex]) ?? 0.0;

          groupedData[key] = (groupedData[key] ?? 0.0) + metricValue;
          itemCategories[key] = category;
          totalValue += metricValue;
        }
      }

      if (totalValue == 0.0) return null;

      // 3. التحويل إلى قائمة والفرز التنازلي
      List<Map<String, dynamic>> results = groupedData.entries.map((entry) {
        return {
          'item': entry.key,
          'category': itemCategories[entry.key] ?? 'N/A',
          'value': entry.value,
          'pct': (entry.value / totalValue) * 100,
          'cumPct': 0.0, // سيتم حسابها
        };
      }).toList();

      // الفرز تنازليًا حسب 'value'
      results.sort((a, b) => b['value'].compareTo(a['value']));

      // 4. حساب النسبة المئوية التراكمية وتحديد المرتبة
      double cumulativePercentage = 0.0;
      List<String> vitalFew = [];

      for (var i = 0; i < results.length; i++) {
        cumulativePercentage += results[i]['pct'] as double;
        results[i]['cumPct'] = cumulativePercentage;
        results[i]['rank'] = i + 1;

        // تحديد العناصر الحيوية (80/20)
        if (cumulativePercentage <= 80.001) { // نستخدم فاصلة عائمة لتغطية 80% تماماً
          vitalFew.add(results[i]['item']);
        }
      }

      // 5. إنشاء ملخص ونتائج محاكاة إضافية (AI Insights)

      final vitalFewCount = vitalFew.length;
      final totalCount = results.length;
      final cumulativeVitalPct = vitalFew.isNotEmpty ? results.firstWhere((e) => e['item'] == vitalFew.last)['cumPct'] : 0.0;
      final vitalFewPercentage = (vitalFewCount / totalCount * 100).toStringAsFixed(1);

      final summary =
          "كشف تحليل باريتو أن **$vitalFewCount** من العناصر (${vitalFewPercentage}% من الإجمالي) مسؤولة عن **${cumulativeVitalPct.toStringAsFixed(1)}%** من القيمة الإجمالية ($metricType). هذا يوجه تركيزك إلى القليل الحيوي.";

      // بيانات محاكاة للـ AI Insights
      final rootCauses = [
        {'item': 'Item A', 'cause': 'Demande imprévisible et délais de livraison longs du fournisseur principal', 'impact': 'High'},
        {'item': 'Supplier X', 'cause': 'Problèmes de qualité récurrents et capacité de production limitée', 'impact': 'High'},
        {'item': 'Item B', 'cause': 'Erreurs de prévision et manque de stock de sécurité', 'impact': 'Medium'}
      ].where((e) => vitalFew.contains(e['item'])).toList(); // تصفية الأسباب لتشمل العناصر الحيوية فقط

      final recommendations = [
        {'title': 'Négocier un contrat cadre avec le fournisseur', 'description': 'Établir un accord pour réduire les délais.', 'priority': 'High', 'impact': '30% réduction estimée'},
        {'title': 'Diversifier les fournisseurs', 'description': 'تأهيل موردين بديلين لتقليل الاعتمادية.', 'priority': 'High', 'impact': '25% réduction تقديرية'},
        {'title': 'Implémenter un contrôle qualité renforcé', 'description': 'إجراء تفتيش أسبوعي على العناصر الحيوية.', 'priority': 'Medium', 'impact': '15% réduction تقديرية'},
      ];

      final whatIfItem = vitalFew.isNotEmpty ? vitalFew.first : 'N/A';
      final whatIfReductionPct = 50;
      // تقدير لتأثير تخفيض Item A بنسبة 50%
      final totalReductionPct = vitalFew.isNotEmpty ? results.firstWhere((e) => e['item'] == whatIfItem)['pct'] * 0.5 : 0.0;


      return {
        'total': totalValue,
        'items': results, // القائمة الكاملة بعد التحليل
        'vitalFew': vitalFew,
        'summary': summary,
        'rootCauses': rootCauses,
        'recommendations': recommendations,
        'whatIf': {
          'item': whatIfItem,
          'reductionPct': whatIfReductionPct,
          'totalReductionPct': totalReductionPct,
        }
      };
    } catch (e) {
      print('An error occurred during Pareto analysis: $e');
      return null;
    }
  }


  // ====================================================================
  // 🔄 تحديث وظيفة _generateAnalysis
  // ====================================================================

  Future<void> _generateAnalysis() async {
    setState(() {
      _isLoading = true;
      _analysisResults = null; // مسح النتائج القديمة
    });

    // 1. تحديد البيانات الأولية حسب المصدر
    String rawData = '';

    if (_dataSource == 'paste') {
      rawData = _csvDataController.text;
    } else if (_dataSource == 'upload') {
      // محاكاة تحميل ملف CSV
      rawData = _defaultCsvData;
    } else if (_dataSource == 'database') {
      // محاكاة استعلام قاعدة بيانات
      print('جاري استعلام القاعدة $_dbTable...');
      rawData = _defaultCsvData; // استخدام نفس البيانات لغرض المحاكاة
    }

    // 2. محاكاة انتظار API
    await Future.delayed(const Duration(milliseconds: 1500));

    // 3. إجراء تحليل باريتو الفعلي
    final analysisResult = _performParetoAnalysis(rawData, _groupBy, _metricType);

    setState(() {
      _analysisResults = analysisResult;
      _isLoading = false;
    });
  }


  // ====================================================================
  // 🎨 بناء واجهة المستخدم (مع تحديثات طفيفة لعرض _topN)
  // ====================================================================

  @override
  Widget build(BuildContext context) {
    // ... (كود بناء الواجهة هنا) ...
    // لاحظ أن بقية كود الـ UI المنسوخ من قبل يعمل بشكل جيد،
    // التغييرات الرئيسية هي في _generateAnalysis و _performParetoAnalysis.

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'SmartStock Pareto Analyzer',
          style: TextStyle(color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Header Card
              _buildHeaderCard(),
              const SizedBox(height: 16),

              // Main Content
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 900) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 350,
                          child: _buildInputPanel(),
                        ),
                        const SizedBox(width: 16),
                        Expanded(child: _buildVisualizationPanel()),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        _buildInputPanel(),
                        const SizedBox(height: 16),
                        _buildVisualizationPanel(),
                      ],
                    );
                  }
                },
              ),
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
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.bar_chart, color: Colors.blue.shade600, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SmartStock Pareto Analyzer',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Outil d\'analyse 80/20 — Focus sur les problèmes les plus impactants',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputPanel() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Saisie des données',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Chargez ou collez vos données pour analyse',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 20),

            // Data Source Selection
            const Text(
              'Source de données',
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildDataSourceButton(
                    icon: Icons.upload_file,
                    label: 'CSV',
                    value: 'upload',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildDataSourceButton(
                    icon: Icons.text_snippet,
                    label: 'Coller',
                    value: 'paste',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildDataSourceButton(
                    icon: Icons.storage,
                    label: 'Base',
                    value: 'database',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Conditional Input
            if (_dataSource == 'upload') _buildUploadSection(),
            if (_dataSource == 'paste') _buildPasteSection(),
            if (_dataSource == 'database') _buildDatabaseSection(),

            const SizedBox(height: 20),

            // Settings
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Type de métrique',
                        style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _metricType,
                            isExpanded: true,
                            items: _metricTypes.map((type) {
                              return DropdownMenuItem(value: type, child: Text(type, style: const TextStyle(fontSize: 13)));
                            }).toList(),
                            onChanged: (val) => setState(() => _metricType = val!),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Grouper par',
                        style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _groupBy,
                            isExpanded: true,
                            items: _groupByOptions.map((option) {
                              return DropdownMenuItem(value: option, child: Text(option, style: const TextStyle(fontSize: 13)));
                            }).toList(),
                            onChanged: (val) => setState(() => _groupBy = val!),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            const Text(
              'Afficher Top N éléments',
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
            ),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: _topN.toString(),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              onChanged: (val) {
                final n = int.tryParse(val);
                if (n != null && n >= 5 && n <= 50) {
                  setState(() => _topN = n);
                }
              },
            ),

            const SizedBox(height: 24),

            // Generate Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _generateAnalysis,
                icon: _isLoading
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
                    : const Icon(Icons.bar_chart, size: 20),
                label: Text(
                  _isLoading ? 'Analyse en cours...' : 'Générer Pareto',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataSourceButton({
    required IconData icon,
    required String label,
    required String value,
  }) {
    final isSelected = _dataSource == value;
    return InkWell(
      onTap: () => setState(() => _dataSource = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? Colors.blue.shade500 : Colors.grey.shade300,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
          color: isSelected ? Colors.blue.shade50 : Colors.transparent,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected ? Colors.blue.shade700 : Colors.grey.shade600,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.blue.shade700 : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300, width: 2),
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey.shade50,
      ),
      child: Column(
        children: [
          Icon(Icons.cloud_upload, size: 40, color: Colors.grey.shade400),
          const SizedBox(height: 8),
          const Text(
            'Cliquez ou glissez un fichier',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            'Format: item, category, metric_value',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildPasteSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Format CSV',
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _csvDataController,
          maxLines: 6,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          decoration: InputDecoration(
            hintText: 'item,category,metric_value\nItem A,Electronics,120\nItem B,Electronics,45\nSupplier X,Suppliers,300',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Format requis: item, category, metric_value',
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildDatabaseSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choisir une table',
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _dbTable,
              isExpanded: true,
              items: _dbTables.map((table) {
                return DropdownMenuItem(value: table, child: Text(table, style: const TextStyle(fontSize: 13)));
              }).toList(),
              onChanged: (val) => setState(() => _dbTable = val!),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVisualizationPanel() {
    if (_analysisResults == null) {
      return Column(
        children: [
          Card(
            elevation: 2,
            child: Container(
              padding: const EdgeInsets.all(60),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.bar_chart, size: 40, color: Colors.grey.shade400),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Aucune donnée à afficher',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Chargez des données et lancez l\'analyse',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 2,
            child: Container(
              padding: const EdgeInsets.all(60),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome, size: 60, color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    const Text(
                      'Aucun insight IA disponible',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Lancez l\'analyse pour obtenir des insights intelligents',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    final items = _analysisResults!['items'] as List;

    return Column(
      children: [
        // Pareto Chart
        _buildParetoChart(items),
        const SizedBox(height: 16),

        // Pareto Table
        _buildParetoTable(items),
        const SizedBox(height: 16),

        // AI Insights
        _buildAIInsights(),
      ],
    );
  }

  Widget _buildParetoChart(List items) {
    // نحدد الحد الأقصى للقيمة لتحديد ارتفاع الأشرطة بشكل صحيح
    final maxVal = items.isNotEmpty ? items.first['value'] as double : 1.0;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Diagramme de Pareto',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.download, size: 16),
                  label: const Text('Exporter', style: TextStyle(fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade100,
                    foregroundColor: Colors.black87,
                    elevation: 0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Chart Area
            Container(
              height: 300,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.blue.shade50, Colors.white],
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade200),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Legend
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _buildLegendItem('Vital Few (≤80%)', Colors.blue.shade600),
                      const SizedBox(width: 16),
                      _buildLegendItem('Trivial Many', Colors.grey.shade400),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Bars
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      // نستخدم _topN هنا لعرض عدد العناصر التي اختارها المستخدم
                      children: items.take(_topN).map((item) {
                        final isVital = item['cumPct'] <= 80;
                        // نستخدم دالة clamp لتجنب قيم خارج النطاق (0-100)
                        final height = ((item['value'] as double) / maxVal * 100).clamp(0.0, 100.0);

                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  '${(item['cumPct'] as double).toStringAsFixed(0)}%',
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Expanded(
                                  // نستخدم flex بشكل صحيح
                                  flex: height.toInt().clamp(1, 100),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: isVital ? Colors.blue.shade600 : Colors.grey.shade400,
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                    ),
                                  ),
                                ),
                                if (height < 100) Spacer(flex: (100 - height).toInt()),
                                const SizedBox(height: 4),
                                Text(
                                  item['item'].toString().length > 8
                                      ? '${item['item'].toString().substring(0, 7)}...'
                                      : item['item'].toString(),
                                  style: const TextStyle(fontSize: 9),
                                  textAlign: TextAlign.center,
                                ),
                                Text(
                                  '${(item['value'] as double).toStringAsFixed(0)}', // تنسيق القيمة
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  Widget _buildParetoTable(List items) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tableau détaillé',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowHeight: 48,
                dataRowHeight: 56,
                columnSpacing: 24,
                headingRowColor: MaterialStateProperty.all(Colors.grey.shade50),
                columns: const [
                  DataColumn(label: Text('Rang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                  DataColumn(label: Text('Élément', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                  DataColumn(label: Text('Catégorie', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                  DataColumn(label: Text('Valeur', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), numeric: true),
                  DataColumn(label: Text('% Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), numeric: true),
                  DataColumn(label: Text('% Cumulé', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), numeric: true),
                  DataColumn(label: Text('Statut', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                ],
                rows: items.take(_topN).map((item) {
                  final isVital = item['cumPct'] <= 80;
                  return DataRow(
                    cells: [
                      DataCell(Text('${item['rank']}', style: const TextStyle(fontSize: 13))),
                      DataCell(Text(item['item'], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                      DataCell(Text(item['category'], style: TextStyle(fontSize: 13, color: Colors.grey.shade600))),
                      DataCell(Text('${(item['value'] as double).toStringAsFixed(0)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
                      DataCell(Text('${(item['pct'] as double).toStringAsFixed(1)}%', style: const TextStyle(fontSize: 13))),
                      DataCell(Text('${(item['cumPct'] as double).toStringAsFixed(1)}%', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isVital ? Colors.blue.shade100 : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isVital ? 'Vital' : 'Trivial',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isVital ? Colors.blue.shade700 : Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIInsights() {
    final summary = _analysisResults!['summary'] as String;
    final rootCauses = _analysisResults!['rootCauses'] as List;
    final recommendations = _analysisResults!['recommendations'] as List;
    final whatIf = _analysisResults!['whatIf'] as Map;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.purple.shade50, Colors.blue.shade50],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple.shade200),
      ),
      child: Card(
        elevation: 2,
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.purple.shade700, size: 24),
                  const SizedBox(width: 8),
                  const Text(
                    'AI Insights: Analyse et Recommandations',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ],
              ),
              const Divider(height: 20, color: Colors.purple),

              // Summary
              _buildInsightSection(
                title: 'Synthèse de l\'Analyse Pareto',
                icon: Icons.lightbulb_outline,
                content: Text(summary, style: const TextStyle(fontSize: 15, height: 1.5)),
              ),
              const SizedBox(height: 16),

              // Root Causes
              _buildInsightSection(
                title: 'Causes Fondamentales (Vital Few)',
                icon: Icons.bug_report_outlined,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: rootCauses.map((cause) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.arrow_right, size: 18, color: Colors.red.shade600),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '**${cause['item']}**: ${cause['cause']}',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  )).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // Recommendations
              _buildInsightSection(
                title: 'Recommandations Stratégiques',
                icon: Icons.check_circle_outline,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: recommendations.map((rec) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${rec['title']}',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.blue.shade700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${rec['description']}',
                            style: const TextStyle(fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildPill('Priorité: ${rec['priority']}', rec['priority'] == 'High' ? Colors.red.shade100 : Colors.orange.shade100),
                              _buildPill('Impact Est.: ${rec['impact']}', Colors.green.shade100),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // What-If Scenario
              _buildInsightSection(
                title: 'Scénario "What-If" Rapide',
                icon: Icons.trending_up,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Si nous réduisions le problème lié à **${whatIf['item']}** بنسبة **${whatIf['reductionPct']}%**، فسيؤدي ذلك إلى انخفاض إجمالي في المقياس بنسبة **${(whatIf['totalReductionPct'] as double).toStringAsFixed(2)}%**.',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInsightSection({required String title, required IconData icon, required Widget content}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: Colors.purple.shade600),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: content,
        ),
      ],
    );
  }

  Widget _buildPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade800,
        ),
      ),
    );
  }
}