import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:convert';
import 'package:http/http.dart' as http;

// API Key provided by the user (NOTE: Should ideally be stored securely, not directly in code)
// المفتاح الذي قمت بتزويدنا به
const String apiKey = 'AIzaSyAcFL39K6OZ1ARcNnFrnHeNgG29JZ0daH0';
const String apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-preview-09-2025:generateContent';

// تعريف واجهة البيانات الناتجة عن تحليل الذكاء الاصطناعي
class AIAnalysisResult {
  final String performanceEvaluation;
  final String gapAnalysis;
  final List<String> rootCauses;
  final List<String> recommendations;
  final String forecasting;
  final String priorityLevel;

  AIAnalysisResult({
    required this.performanceEvaluation,
    required this.gapAnalysis,
    required this.rootCauses,
    required this.recommendations,
    required this.forecasting,
    required this.priorityLevel,
  });

  // Factory constructor to create an instance from JSON
  factory AIAnalysisResult.fromJson(Map<String, dynamic> json) {
    return AIAnalysisResult(
      performanceEvaluation: json['performanceEvaluation'] as String? ?? 'N/A',
      gapAnalysis: json['gapAnalysis'] as String? ?? 'N/A',
      // التعامل مع القوائم بطريقة أكثر أمانًا
      rootCauses: (json['rootCauses'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      recommendations: (json['recommendations'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      forecasting: json['forecasting'] as String? ?? 'N/A',
      priorityLevel: json['priorityLevel'] as String? ?? 'Faible Priorité',
    );
  }
}

// ====================================================================
// =================== KPI Performance Analyzer Screen ====================
// ====================================================================

class KPIPerformanceScreen extends StatefulWidget {
  const KPIPerformanceScreen({super.key});
  static const routeName = '/ai/kpi_performance';

  @override
  State<KPIPerformanceScreen> createState() => _KPIPerformanceScreenState();
}

class _KPIPerformanceScreenState extends State<KPIPerformanceScreen> {
  // القسم 1: متغيرات تعريف KPI (تم الاحتفاظ بالقيم التي قمت بتعديلها في الصورة)
  String kpiName = 'Mouh';
  double targetValue = 50.0; // %
  double currentValue = 25.0; // %
  String? selectedCategory = 'Approvisionnement';
  String description = 'problèmes dans la chaîne de gestion de stock';

  // متغير حالة التحليل
  AIAnalysisResult? aiResult;
  bool isAnalyzing = false;

  // تاريخ KPI وهمي للرسم البياني (تم تعديل هذه القيم أيضاً لتعكس الرسم البياني في الصور)
  final List<double> kpiHistoryValues = [88.0, 91.0, 88.0, 92.0, 94.0, 93.5, 95.0, 94.0];
  final List<String> kpiHistoryLabels = ['Sem 1', 'Sem 2', 'Sem 3', 'Sem 4', 'Sem 5', 'Sem 6', 'Sem 7', 'Sem 8'];

  // ====================================================================
  // القسم 3: دالة تحليل الذكاء الاصطناعي (AI Analyzer) - معالجة الأخطاء
  // ====================================================================

  Future<void> analyzeKPI() async {
    if (apiKey.isEmpty) {
      _showErrorDialog("Erreur API", "La clé API n'est pas configurée.");
      return;
    }

    setState(() {
      isAnalyzing = true;
      aiResult = null;
    });

    try {
      // تنفيذ 3 محاولات (Retry attempts) مع التراجع الأُسّي (Exponential Backoff)
      const int maxRetries = 3;
      for (int attempt = 1; attempt <= maxRetries; attempt++) {
        try {
          final userQuery = "Perform a detailed KPI analysis for: KPI Name: $kpiName, Target: $targetValue%, Current Value: $currentValue%, Category: $selectedCategory, Description: $description. Also consider the historical data: ${kpiHistoryValues.toString()}.";

          final systemPrompt = "You are a world-class Supply Chain and Operations analyst. Your task is to analyze the provided KPI data, calculate the gap, determine the priority level (Faible Priorité, Priorité Moyenne, or Priorité Élevée), and provide detailed root causes, recommendations, and future forecasting. All outputs must be in French and strictly follow the provided JSON schema.";

          final responseSchema = {
            "type": "OBJECT",
            "properties": {
              "performanceEvaluation": {"type": "STRING", "description": "Évaluation concise de la performance (e.g., Excellent, Bon, Nécessite amélioration)."},
              "gapAnalysis": {"type": "STRING", "description": "Analyse détaillée de l'écart entre l'objectif et la valeur actuelle."},
              "rootCauses": {"type": "ARRAY", "description": "Liste de 3 causes principales possibles de l'écart.", "items": {"type": "STRING"}},
              "recommendations": {"type": "ARRAY", "description": "Liste de 3 actions correctives claires et applicables.", "items": {"type": "STRING"}},
              "forecasting": {"type": "STRING", "description": "Prévisions de performance pour les 4 prochaines semaines."},
              "priorityLevel": {"type": "STRING", "description": "Niveau de priorité du problème (e.g., Priorité Élevée, Priorité Moyenne, Faible Priorité)."}
            },
            "required": ["performanceEvaluation", "gapAnalysis", "rootCauses", "recommendations", "forecasting", "priorityLevel"]
          };

          final payload = {
            'contents': [
              {'parts': [{'text': userQuery}]}
            ],
            'config': {
              'systemInstruction': systemPrompt,
              'responseMimeType': 'application/json',
              'responseSchema': responseSchema,
            },
          };

          final response = await http.post(
            // التأكد من أن مفتاح API يتم إرساله كمعامل استعلام
            Uri.parse('$apiUrl?key=$apiKey'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(payload),
          );

          if (response.statusCode == 200) {
            final jsonResponse = json.decode(response.body);

            final String? jsonString = jsonResponse['candidates'][0]['content']['parts'][0]['text'];

            if (jsonString != null && jsonString.isNotEmpty) {
              try {
                final Map<String, dynamic> parsedJson = json.decode(jsonString);
                setState(() {
                  aiResult = AIAnalysisResult.fromJson(parsedJson);
                });
                // إذا نجح التحليل، نخرج من حلقة المحاولات ومن الدالة بأكملها
                return;
              } catch (e) {
                // قد يفشل فك تشفير JSON حتى مع استجابة 200
                // لا نستخدم _showErrorDialog هنا لتجنب إظهار خطأ JSON Decoding للمستخدم في كل محاولة فاشلة، نكتفي بالتسجيل في Console إذا لزم الأمر
                // _showErrorDialog("Erreur de décodage JSON", "تعذر تحليل استجابة الذكاء الاصطناعي كـ JSON صالح. المحاولة: $attempt");
              }
            } else {
              // _showErrorDialog("Erreur de l'IA", "L'IA n'a pas retourné de contenu structuré. المحاولة: $attempt");
            }
          } else if (response.statusCode == 400) {
            // خطأ 400: مشكلة في المفتاح أو بنية الطلب
            // _showErrorDialog("Erreur API: ${response.statusCode}", "Erreur lors de l'appel API. Vérifiez votre clé. سيتم إعادة المحاولة...");
          } else {
            // أخطاء HTTP أخرى
            // _showErrorDialog("Erreur API: ${response.statusCode}", "Erreur HTTP inattendue: ${response.body}. المحاولة: $attempt");
          }

        } catch (e) {
          // التعامل مع الأخطاء العامة (مثل مشكلة الاتصال بالشبكة)
          if (attempt == maxRetries) {
            _showErrorDialog("Erreur Réseau", "Une erreur inattendue est survenue après $maxRetries tentatives: $e");
          }
        }

        // إذا لم تنجح المحاولة، ننتظر قبل المحاولة التالية (التراجع الأُسّي)
        if (attempt < maxRetries) {
          await Future.delayed(Duration(seconds: 1 << attempt)); // 2s, 4s
        }
      }
      // إذا وصل الكود إلى هنا، فهذا يعني أن جميع المحاولات فشلت
      if (aiResult == null) {
        _showErrorDialog("Échec de l'analyse", "تعذر الحصول على تحليل KPI من الذكاء الاصطناعي بعد محاولات متكررة.");
      }
    } finally {
      // ********* هذا هو التصحيح الرئيسي: تأكد من إيقاف حالة التحميل دائماً *********
      setState(() {
        isAnalyzing = false;
      });
    }
  }

  // دالة مساعدة لعرض رسائل الخطأ بدلاً من alert()
  void _showErrorDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title, style: const TextStyle(color: Colors.red)),
          content: Text(content),
          actions: <Widget>[
            TextButton(
              child: const Text("OK"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }


  // ====================================================================
  // دوال مساعدة للتصميم (لم تتغير)
  // ====================================================================

  // القسم 2: دالة لحساب حالة اللون والسهم
  Color getColorStatus() {
    double progress = currentValue / targetValue;
    if (progress >= 1.0) {
      return Colors.green.shade600; // فوق الهدف
    } else if (progress > 0.95) {
      return Colors.orange.shade600; // قريب من الهدف
    } else {
      return Colors.red.shade600; // بعيد جداً
    }
  }

  IconData getTrendIcon() {
    // محاكاة: إذا كانت القيمة الأخيرة أعلى من المتوسط
    double average = kpiHistoryValues.reduce((a, b) => a + b) / kpiHistoryValues.length;
    if (currentValue > average) {
      return Icons.trending_up; // في تحسن (⬆️)
    } else if (currentValue < average * 0.98) {
      return Icons.trending_down; // في تراجع (⬇️)
    } else {
      return Icons.trending_flat; // ثابت (➡️)
    }
  }

  String getTrendText() {
    IconData icon = getTrendIcon();
    if (icon == Icons.trending_up) return 'En hausse';
    if (icon == Icons.trending_down) return 'En baisse';
    return 'Stable';
  }

  // ويدجت لعرض المعلومات البصرية لـ KPI
  Widget _buildKpiVisualization() {
    double progress = currentValue / targetValue;
    Color statusColor = getColorStatus();
    double gap = targetValue - currentValue;
    IconData trendIcon = getTrendIcon();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Visualisation du KPI",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E88E5), // لون أزرق جذاب
              ),
            ),
            const SizedBox(height: 20),

            // 1. Gauge Indicator (مؤشر الدائرة)
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // محاكاة لـ Gauge Indicator باستخدام CircularProgressIndicator
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.0, end: progress.clamp(0.0, 1.0)),
                      duration: const Duration(milliseconds: 1000),
                      builder: (context, value, child) {
                        return CircularProgressIndicator(
                          value: value,
                          strokeWidth: 15,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                        );
                      },
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "${currentValue.toStringAsFixed(1)}%",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                      Text(
                        "sur ${targetValue.toStringAsFixed(1)}%",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // 2. Linear Progress Bar (شريط التقدم الخطي)
            Text(
              "Progression vers l'objectif",
              style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
              borderRadius: BorderRadius.circular(5),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                "${(progress * 100).toStringAsFixed(1)}%",
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 30),

            // 3 & 4. Color Status Indicator, Gap, and Trend Arrow (مؤشر الحالة، الفجوة، واتجاه السهم)
            Row(
              children: [
                Expanded(child: _buildStatusBox("Statut", statusColor, 'Nécessite attention')),
                const SizedBox(width: 10),
                Expanded(child: _buildStatusBox("Écart", Colors.blueGrey, "${gap.toStringAsFixed(1)}%", subTitle: gap > 0 ? "à atteindre" : "dépassé")),
                const SizedBox(width: 10),
                Expanded(child: _buildStatusBox("Tendance", statusColor, getTrendText(), icon: trendIcon)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBox(String title, Color color, String mainValue, {String? subTitle, IconData? icon}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 4),
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 5),
              ],
              Text(
                mainValue,
                style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          if (subTitle != null)
            Text(subTitle, style: TextStyle(color: Colors.grey.shade600, fontSize: 10)),
        ],
      ),
    );
  }

  // ويدجت عرض نتائج تحليل الذكاء الاصطناعي (AI Result Panel)
  Widget _buildAiResultPanel() {
    if (isAnalyzing) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 50.0),
          child: Column(
            children: [
              CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1E88E5))),
              SizedBox(height: 15),
              Text("Analyse en cours par l'IA...", style: TextStyle(fontSize: 16, color: Colors.blueGrey)),
            ],
          ),
        ),
      );
    }

    if (aiResult == null) {
      return const SizedBox.shrink();
    }

    Color priorityColor;
    switch (aiResult!.priorityLevel) {
      case 'Priorité Élevée':
        priorityColor = Colors.red.shade600;
        break;
      case 'Priorité Moyenne':
        priorityColor = Colors.orange.shade600;
        break;
      default:
        priorityColor = Colors.green.shade600;
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Analyse IA",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E88E5),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: priorityColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: priorityColor, width: 1.5),
                  ),
                  child: Text(
                    aiResult!.priorityLevel,
                    style: TextStyle(color: priorityColor, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
            const Divider(height: 25, thickness: 1),

            // 1. Évaluation de la Performance
            _buildAiSection(Icons.check_circle_outline, Colors.blue.shade600, "Évaluation de la Performance", aiResult!.performanceEvaluation),

            // 2. Analyse de l'Écart
            _buildAiSection(Icons.trending_down, Colors.orange.shade700, "Analyse de l'Écart", aiResult!.gapAnalysis),

            // 3. Analyse des Causes Racines
            _buildAiSection(Icons.warning_amber_rounded, Colors.red.shade600, "Analyse des Causes Racines", null, items: aiResult!.rootCauses),

            // 4. Recommandations
            _buildAiSection(Icons.lightbulb_outline, Colors.green.shade600, "Recommandations", null, items: aiResult!.recommendations),

            // 5. Prévisions
            _buildAiSection(Icons.calendar_today_outlined, Colors.purple.shade600, "Prévisions", aiResult!.forecasting),
          ],
        ),
      ),
    );
  }

  Widget _buildAiSection(IconData icon, Color color, String title, String? content, {List<String>? items}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (content != null)
            Padding(
              padding: const EdgeInsets.only(left: 32.0),
              child: Text(content, style: TextStyle(color: Colors.grey.shade800)),
            ),
          if (items != null)
            Padding(
              padding: const EdgeInsets.only(left: 32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check, size: 16, color: Colors.green),
                      const SizedBox(width: 8),
                      Expanded(child: Text(item, style: TextStyle(color: Colors.grey.shade800))),
                    ],
                  ),
                )).toList(),
              ),
            ),
        ],
      ),
    );
  }

  // ====================================================================
  // القسم 5: تاريخ KPI والرسم البياني
  // ====================================================================

  Widget _buildKpiHistory() {
    // محاكاة رسم بياني خطي بسيط باستخدام CustomPaint
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Historique du KPI",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E88E5),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              height: 200,
              padding: const EdgeInsets.only(right: 10, top: 10),
              child: CustomPaint(
                painter: LineChartPainter(kpiHistoryValues, kpiHistoryLabels),
                child: Container(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildHistoryStat('Min', kpiHistoryValues.reduce(min).toStringAsFixed(1), Colors.red),
                _buildHistoryStat('Moyenne', (kpiHistoryValues.reduce((a, b) => a + b) / kpiHistoryValues.length).toStringAsFixed(2), Colors.blue),
                _buildHistoryStat('Max', kpiHistoryValues.reduce(max).toStringAsFixed(1), Colors.green),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryStat(String title, String value, Color color) {
    return Column(
      children: [
        Text(title, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
        const SizedBox(height: 4),
        Text(
          "$value%",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  // ====================================================================
  // دالة البناء الرئيسية (build)
  // ====================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "KPI Performance Analyzer",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E88E5),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // عنوان فرعي جذاب
            const Text(
              "Analyse intelligente de vos indicateurs de performance",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // القسم 1: Définition du KPI
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              margin: const EdgeInsets.only(bottom: 20),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Définition du KPI",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E88E5),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // KPI Name
                    TextFormField(
                      initialValue: kpiName,
                      decoration: const InputDecoration(labelText: "Nom du KPI", border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)))),
                      onChanged: (value) => kpiName = value,
                    ),
                    const SizedBox(height: 15),
                    // Target & Current Value
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            initialValue: targetValue.toString(),
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: "Objectif (%)", border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)))),
                            onChanged: (value) => targetValue = double.tryParse(value) ?? targetValue,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: TextFormField(
                            initialValue: currentValue.toString(),
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: "Valeur actuelle (%)", border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)))),
                            onChanged: (value) => currentValue = double.tryParse(value) ?? currentValue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    // KPI Category
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(labelText: "Catégorie", border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)))),
                      items: <String>['Inventaire', 'Approvisionnement', 'Entrepôt', 'Transport', 'Service Client']
                          .map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          selectedCategory = newValue;
                        });
                      },
                    ),
                    const SizedBox(height: 15),
                    // Description
                    TextFormField(
                      initialValue: description,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: "Description", border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)))),
                      onChanged: (value) => description = value,
                    ),
                  ],
                ),
              ),
            ),

            // القسم 2: KPI Visualization
            _buildKpiVisualization(),

            // القسم 5: KPI History
            _buildKpiHistory(),

            // القسم 3: AI Analyzer Button
            ElevatedButton.icon(
              onPressed: isAnalyzing ? null : analyzeKPI,
              icon: isAnalyzing
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.auto_awesome_rounded, color: Colors.white),
              label: Text(
                isAnalyzing ? "Analyse en cours..." : "Analyser avec l'IA",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5), // أزرق جذاب
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 25),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 6,
              ),
            ),
            const SizedBox(height: 20),

            // القسم 4: AI Result Panel
            _buildAiResultPanel(),
          ],
        ),
      ),
    );
  }
}


// ====================================================================
// Custom Painter for Mock Line Chart (بديل لـ fl_chart)
// ====================================================================

class LineChartPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;

  LineChartPainter(this.values, this.labels);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final double maxVal = values.reduce(max);
    final double minVal = values.reduce(min);
    final double range = maxVal - minVal;
    final double paddingY = size.height * 0.1;
    final double chartHeight = size.height - 2 * paddingY;

    final paintLine = Paint()
      ..color = const Color(0xFF1E88E5)
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    final paintPoint = Paint()
      ..color = const Color(0xFF1E88E5)
      ..style = PaintingStyle.fill;

    final double xStep = size.width / (values.length - 1);

    // Grid (خطوط الشبكة الأفقية)
    final paintGrid = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1.0;

    for (int i = 0; i < 4; i++) {
      double y = paddingY + (chartHeight / 3) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paintGrid);
    }

    // رسم الخط والنقاط
    Path path = Path();
    for (int i = 0; i < values.length; i++) {
      // تحويل القيمة إلى إحداثيات Y على الرسم
      double normalizedValue = (values[i] - minVal) / range;
      double y = paddingY + chartHeight * (1 - normalizedValue);
      double x = xStep * i;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      canvas.drawCircle(Offset(x, y), 5.0, paintPoint);

      // رسم تسميات X
      final textSpan = TextSpan(
        text: labels[i],
        style: TextStyle(color: Colors.grey.shade700, fontSize: 10),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x - textPainter.width / 2, size.height - 15));
    }

    // رسم الخط
    canvas.drawPath(path, paintLine);

    // رسم تسميات Y (القيم القصوى والدنيا)
    // Max Value Label
    _drawYLabel(canvas, maxVal.toStringAsFixed(0), paddingY, Colors.black87);
    // Min Value Label
    _drawYLabel(canvas, minVal.toStringAsFixed(0), paddingY + chartHeight, Colors.black87);
  }

  void _drawYLabel(Canvas canvas, String text, double y, Color color) {
    final textSpan = TextSpan(
      text: text,
      style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(-textPainter.width - 5, y - textPainter.height / 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}