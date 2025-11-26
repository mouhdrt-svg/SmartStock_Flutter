import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:file_picker/file_picker.dart'; // ستحتاج لإضافة حزمة file_picker

// ⚠️ مفتاح API لنموذج Gemini (يرجى استبداله بمفتاحك الحقيقي)
const String GEMINI_API_KEY = "AIzaSyDneNT-u1l3Ltt-gQKAmWwx9KZxHSOFYrA";

// تعريف هيكل بيانات المنتج
class InventoryItem {
  String product;
  double annualConsumptionValue;
  List<double> monthlyDemand; // 12 شهرًا

  InventoryItem({
    required this.product,
    required this.annualConsumptionValue,
    this.monthlyDemand = const [],
  });

  // لتحويل بيانات المنتج إلى سطر CSV
  String toCsvString() {
    String demandString = monthlyDemand.join(';'); // نستخدم فاصلة منقوطة داخل حقل الطلب
    return '$product, $annualConsumptionValue, "$demandString"';
  }
}

// تعريف هيكل نتائج التحليل
class ClassificationResult {
  Map<String, int> abcSummary;
  Map<String, int> xyzSummary;
  List<Map<String, dynamic>> tableResults;
  String strategicInsights;
  String generalRecommendations;

  ClassificationResult({
    required this.abcSummary,
    required this.xyzSummary,
    required this.tableResults,
    required this.strategicInsights,
    required this.generalRecommendations,
  });
}


class StockClassifierScreen extends StatefulWidget {
  const StockClassifierScreen({super.key});

  static const routeName = '/ai/stock_classifier';

  @override
  State<StockClassifierScreen> createState() => _StockClassifierScreenState();
}

class _StockClassifierScreenState extends State<StockClassifierScreen> {
  // ------------------------- Variables & Controllers -------------------------
  List<InventoryItem> _inventoryData = [];
  bool _isLoading = false;
  String _analysisError = "";
  ClassificationResult? _analysisResult;
  GenerativeModel? _geminiModel;

  @override
  void initState() {
    super.initState();
    // ✅ تهيئة النموذج Gemini 2.5 Flash
    if (GEMINI_API_KEY.isNotEmpty) {
      try {
        _geminiModel = GenerativeModel(model: 'gemini-2.5-flash', apiKey: GEMINI_API_KEY);
        // إضافة بيانات تجريبية افتراضية للمساعدة في الاختبار
        _inventoryData = [
          InventoryItem(product: 'P-A101', annualConsumptionValue: 120000, monthlyDemand: [100, 110, 105, 100, 110, 105, 100, 110, 105, 100, 110, 105]),
          InventoryItem(product: 'P-B205', annualConsumptionValue: 45000, monthlyDemand: [50, 80, 40, 90, 50, 80, 40, 90, 50, 80, 40, 90]),
          InventoryItem(product: 'P-C799', annualConsumptionValue: 8000, monthlyDemand: [5, 15, 2, 8, 20, 1, 10, 3, 7, 12, 5, 18]),
        ];
      } catch (e) {
        debugPrint("Error initializing Gemini Model: $e");
      }
    }
  }

  // ------------------------- AI LOGIC (Classification) -------------------------

  Future<void> _generateAnalysis() async {
    if (_inventoryData.isEmpty) {
      _showSnackBar("الرجاء إدخال بيانات المنتجات أولاً.");
      return;
    }

    setState(() {
      _isLoading = true;
      _analysisError = "";
      _analysisResult = null;
    });

    if (_geminiModel == null) {
      setState(() {
        _analysisError = "🛑 خطأ في الإعداد: نموذج Gemini غير مُهيَّأ.";
        _isLoading = false;
      });
      return;
    }

    // بناء بيانات CSV للـ Prompt
    final String csvData = [
      "product,annual_consumption_value,monthly_demand_list(12_months)",
      ..._inventoryData.map((item) => item.toCsvString()),
    ].join('\n');


    // قالب الـ Prompt لطلب الـ JSON
    final prompt = """
      You are an expert in inventory management and classification.
      Perform ABC and XYZ classification for the provided inventory items based on the data below.

      ABC Rules: A (Top 70% of value), B (Next 20%), C (Last 10%).
      XYZ Rules: X (CV < 10%), Y (10% <= CV <= 25%), Z (CV > 25%).
      
      Inventory Data (CSV):
      ${csvData}

      Return the entire result structured EXCLUSIVELY in a single JSON object.
      All text responses (insights, recommendations) must be in ARABIC.
      
      JSON Structure Required:
      {
        "abcSummary": {"A": 0, "B": 0, "C": 0}, 
        "xyzSummary": {"X": 0, "Y": 0, "Z": 0},
        "tableResults": [
          {
            "product": "P-A101",
            "abc": "A",
            "xyz": "X",
            "demandVariability": "Low",
            "annualValue": 120000,
            "recommendations": "Tight control, weekly monitoring, High Safety Stock."
          }
        ],
        "strategicInsights": "وصف تحليلي للوضع العام للمخزون.",
        "generalRecommendations": "توصيات استراتيجية عامة لتحسين إدارة المخزون."
      }
    """;

    try {
      final response = await _geminiModel!.generateContent([Content.text(prompt)]);
      final responseJsonText = response.text;

      if (responseJsonText == null || responseJsonText.isEmpty) {
        throw Exception("لم يتم استلام رد من الذكاء الاصطناعي.");
      }

      // تحليل الرد (Parsing)
      final jsonString = responseJsonText
          .replaceAll('```json', '').replaceAll('```', '').replaceAll('json', '').trim();
      final Map<String, dynamic> rawResult = json.decode(jsonString);

      // تحديث الواجهة
      setState(() {
        _analysisResult = ClassificationResult(
          abcSummary: Map<String, int>.from(rawResult['abcSummary'] ?? {}),
          xyzSummary: Map<String, int>.from(rawResult['xyzSummary'] ?? {}),
          tableResults: List<Map<String, dynamic>>.from(rawResult['tableResults'] ?? []),
          strategicInsights: rawResult['strategicInsights'] ?? 'لا يوجد رؤى متاحة.',
          generalRecommendations: rawResult['generalRecommendations'] ?? 'لا يوجد توصيات عامة.',
        );
        _isLoading = false;
      });

    } catch (e) {
      debugPrint("Gemini API Error: $e");
      setState(() {
        _analysisError = "❌ حدث خطأ في التحليل. الخطأ: $e";
        _isLoading = false;
      });
    }
  }

  // ------------------------- UI Utility Functions -------------------------

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, textAlign: TextAlign.right)),
    );
  }

  // ------------------------- Modal & Manual Input -------------------------

  Future<void> _addManualItem() async {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController valueController = TextEditingController();
    final TextEditingController demandController = TextEditingController(); // لإدخال 12 رقم مفصول بفاصلة

    final result = await showDialog<InventoryItem>(
      context: context,
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('إضافة منتج يدوياً'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'اسم المنتج (P001)'),
                  ),
                  TextField(
                    controller: valueController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'القيمة السنوية للاستهلاك (DAT)'),
                  ),
                  TextField(
                    controller: demandController,
                    keyboardType: TextInputType.text,
                    decoration: const InputDecoration(
                      labelText: 'بيانات الطلب (12 شهرًا)',
                      hintText: 'مثال: 100, 110, 95, 105, 120, ... (أدخل 12 رقم)',
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: const Text('إلغاء'),
                onPressed: () => Navigator.of(context).pop(),
              ),
              ElevatedButton(
                child: const Text('إضافة'),
                onPressed: () {
                  final name = nameController.text.trim();
                  final value = double.tryParse(valueController.text.trim());
                  final demandParts = demandController.text.split(',').map((s) => double.tryParse(s.trim())).whereType<double>().toList();

                  if (name.isNotEmpty && value != null && value > 0 && demandParts.length == 12) {
                    Navigator.of(context).pop(InventoryItem(
                      product: name,
                      annualConsumptionValue: value,
                      monthlyDemand: demandParts,
                    ));
                  } else {
                    _showSnackBar("الرجاء إدخال بيانات صحيحة وكاملة (اسم، قيمة، 12 قيمة طلب).");
                  }
                },
              ),
            ],
          ),
        );
      },
    );

    if (result != null) {
      setState(() {
        _inventoryData.add(result);
      });
    }
  }

  // ------------------------- WIDGETS (الواجهة) ----------------------------

  @override
  Widget build(BuildContext context) {
    // تحديد الاتجاه من اليمين لليسار (RTL)
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F4F6), // خلفية فاتحة
        appBar: AppBar(
          title: const Text(
            "أداة تصنيف المخزون ABC/XYZ",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: const Color(0xFF1D4ED8), // لون أزرق لـ SmartStock
          foregroundColor: Colors.white,
          // 💡 إضافة زر الرجوع
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          elevation: 1,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🟦 القسم 1 - إدخال البيانات
              _buildDataInputCard(),

              const SizedBox(height: 16),

              // زر التحليل
              _buildGenerateButton(),

              const SizedBox(height: 25),

              // عرض خطأ التحليل (إذا وجد)
              if (_analysisError.isNotEmpty) ...[
                Text(_analysisError, style: const TextStyle(color: Colors.red, fontSize: 14)),
                const SizedBox(height: 16),
              ],

              // عرض شريط التحميل
              if (_isLoading) _buildLoadingIndicator(),

              // 🟩 القسم 2 - ملخص نتائج الذكاء الاصطناعي
              if (_analysisResult != null && !_isLoading) ...[
                _buildSummaryCards(_analysisResult!),
                const SizedBox(height: 25),
                _buildTableResults(_analysisResult!),
                const SizedBox(height: 25),
                _buildStrategicInsights(_analysisResult!),
                const SizedBox(height: 25),
                _buildGeneralRecommendations(_analysisResult!),
              ]
            ],
          ),
        ),
      ),
    );
  }

  // Widget: إدخال البيانات
  Widget _buildDataInputCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "🟦 إدخال بيانات المخزون (Data Input)",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
            ),
            const Divider(height: 20),

            // خيار الرفع CSV (ملاحظة: يحتاج إلى تنفيذ وظيفة FilePicker)
            _buildActionChip(
              "✔️ رفع ملف CSV", Icons.upload_file,
                  () => _showSnackBar("وظيفة رفع CSV تحتاج إلى تهيئة FilePicker."),
            ),
            const SizedBox(height: 10),

            // خيار الإدخال اليدوي
            _buildActionChip(
              "➕ إضافة منتج يدوياً", Icons.add, _addManualItem,
              color: Colors.green,
            ),

            const SizedBox(height: 15),

            // عرض البيانات المدخلة
            const Text("المنتجات المدخلة حالياً:", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4B5563))),
            _inventoryData.isEmpty
                ? const Text("لا توجد منتجات مدخلة بعد.", style: TextStyle(color: Colors.red))
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _inventoryData.length,
              itemBuilder: (context, index) {
                final item = _inventoryData[index];
                return ListTile(
                  title: Text(item.product),
                  subtitle: Text("القيمة: ${item.annualConsumptionValue} | الطلب: ${item.monthlyDemand.length} شهر"),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      setState(() => _inventoryData.removeAt(index));
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Widget: زر التحليل
  Widget _buildGenerateButton() {
    return ElevatedButton.icon(
      onPressed: _isLoading ? null : _generateAnalysis,
      icon: _isLoading
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : const Icon(Icons.analytics_outlined),
      label: Text(_isLoading ? "جاري تحليل ABC/XYZ..." : "🤖 تحليل ABC/XYZ"),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF1D4ED8),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        minimumSize: const Size(double.infinity, 55),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 6,
      ),
    );
  }

  // Widget: مؤشر التحميل
  Widget _buildLoadingIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(width: 15),
          Text("الذكاء الاصطناعي يُصنّف المخزون...", style: TextStyle(color: Color(0xFF1D4ED8))),
        ],
      ),
    );
  }

  // Widget: بطاقات الملخص
  Widget _buildSummaryCards(ClassificationResult result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "🔶 ملخص التصنيف (Classification Summary)",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildSummaryCard(
              'ABC',
              'A: ${result.abcSummary['A'] ?? 0} | B: ${result.abcSummary['B'] ?? 0} | C: ${result.abcSummary['C'] ?? 0}',
              Colors.red.shade700,
            ),
            _buildSummaryCard(
              'XYZ',
              'X: ${result.xyzSummary['X'] ?? 0} | Y: ${result.xyzSummary['Y'] ?? 0} | Z: ${result.xyzSummary['Z'] ?? 0}',
              Colors.orange.shade700,
            ),
          ],
        ),
      ],
    );
  }

  // Widget: بطاقة ملخص فردية
  Widget _buildSummaryCard(String title, String subtitle, Color color) {
    return Expanded(
      child: Card(
        color: color.withOpacity(0.08),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 5),
              Text(subtitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  // Widget: جدول النتائج
  Widget _buildTableResults(ClassificationResult result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "📜 جدول النتائج التفصيلي (Table of Results)",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 18,
            dataRowHeight: 60,
            columns: const [
              DataColumn(label: Text('المنتج', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('ABC', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('XYZ', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('القيمة السنوية', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('التوصيات', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: result.tableResults.map((item) {
              return DataRow(cells: [
                DataCell(Text(item['product'].toString())),
                DataCell(_buildClassChip(item['abc'].toString(), _getAbcColor(item['abc'].toString()))),
                DataCell(_buildClassChip(item['xyz'].toString(), _getXyzColor(item['xyz'].toString()))),
                DataCell(Text("${item['annualValue'].toStringAsFixed(0)} DA")),
                DataCell(
                  Container(
                    constraints: const BoxConstraints(maxWidth: 200),
                    child: Text(item['recommendations'].toString(), softWrap: true, style: const TextStyle(fontSize: 12)),
                  ),
                ),
              ]);
            }).toList(),
          ),
        ),
      ],
    );
  }

  // Helper: بناء شريحة التصنيف
  Widget _buildClassChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 0.5),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  // Helper: ألوان فئات ABC
  Color _getAbcColor(String classification) {
    switch (classification) {
      case 'A': return Colors.red;
      case 'B': return Colors.amber.shade700;
      case 'C': return Colors.green.shade600;
      default: return Colors.grey;
    }
  }

  // Helper: ألوان فئات XYZ
  Color _getXyzColor(String classification) {
    switch (classification) {
      case 'X': return Colors.blue.shade700;
      case 'Y': return Colors.purple.shade600;
      case 'Z': return Colors.orange.shade700;
      default: return Colors.grey;
    }
  }

  // Widget: الرؤى الاستراتيجية
  Widget _buildStrategicInsights(ClassificationResult result) {
    return _buildResultCard(
      title: "🧠 رؤى الذكاء الاصطناعي (AI Visual Insights)",
      content: result.strategicInsights,
      icon: Icons.lightbulb_outline,
      color: Colors.blue.shade700,
    );
  }

  // Widget: التوصيات العامة
  Widget _buildGeneralRecommendations(ClassificationResult result) {
    return _buildResultCard(
      title: "✅ التوصيات العامة والتحسين (General Recommendations)",
      content: result.generalRecommendations,
      icon: Icons.checklist,
      color: Colors.green.shade700,
    );
  }

  // Widget: بناء البطاقة العامة للنتائج
  Widget _buildResultCard({required String title, required String content, required IconData icon, required Color color}) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
                  ),
                ),
              ],
            ),
            const Divider(height: 15),
            Text(
              content,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  // Widget: بناء شريحة الإجراءات
  Widget _buildActionChip(String title, IconData icon, VoidCallback onPressed, {Color color = Colors.blue}) {
    return ActionChip(
      avatar: Icon(icon, color: Colors.white, size: 18),
      label: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      backgroundColor: color,
      onPressed: onPressed,
      elevation: 2,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}