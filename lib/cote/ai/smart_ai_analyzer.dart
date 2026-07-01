// File: ai/smart_ai_analyzer.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 📦 استيراد جميع صفحات الأدوات
// 📦 Importation de toutes les pages d'outils
import 'tools/five_why_screen.dart';
import 'tools/fmea_screen.dart';
import 'tools/ishikawa_screen.dart';
import 'tools/kpi_performance_screen.dart';
import 'tools/lead_time_analyzer_screen.dart';
import 'tools/pareto_screen.dart';
import 'tools/risk_matrix_screen.dart';
import 'tools/stock_classifier_screen.dart';
import 'tools/swot_analyzer_screen.dart';

// ----------------------------------------------------------------------
// 🔑 Helper global — toutes les screens l'utilisent pour lire la clé
// 🔑 مساعد عام — كل الشاشات تستخدمه لقراءة مفتاح Gemini
// ----------------------------------------------------------------------
class GeminiKeyHelper {
  static const String _prefKey = 'gemini_api_key';

  /// Récupère la clé API Gemini depuis SharedPreferences.
  /// Retourne une chaîne vide si aucune clé n'est enregistrée.
  static Future<String> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefKey) ?? '';
  }
}

// ----------------------------------------------------------------------
// 💡 نموذج بيانات لأداة التحليل
// 💡 Modèle de données pour l'outil d'analyse
// ----------------------------------------------------------------------
class AnalyzerTool {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String routeName;
  final String category;

  const AnalyzerTool({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.routeName,
    this.category = '',
  });
}

// ----------------------------------------------------------------------
// 📋 بيانات الأدوات المقسمة حسب الفئة
// 📋 Données des outils classés par catégorie
// ----------------------------------------------------------------------
final Map<String, List<AnalyzerTool>> categorizedTools = const {
  // === القسم 1: تحليل إستراتيجي 🧭 ===
  "Analyse Stratégique (Strategic Analysis)": [
    AnalyzerTool(
      title: "SWOT Analyzer",
      description: "Forces, Faiblesses, Opportunités et Menaces. Analyse stratégique intégrée.",
      icon: Icons.lightbulb_outline,
      color: Color(0xFFE53935),
      routeName: '/ai/swot',
      category: 'strategic',
    ),
    AnalyzerTool(
      title: "Risk Matrix",
      description: "Évaluation et classification des risques selon la probabilité et l'impact.",
      icon: Icons.shield_outlined,
      color: Color(0xFFFB8C00),
      routeName: '/ai/risk_matrix',
      category: 'strategic',
    ),
    AnalyzerTool(
      title: "KPI Performance Analyzer",
      description: "Analyse des indicateurs clés de performance (KPI) et identification des écarts.",
      icon: Icons.show_chart,
      color: Color(0xFF4CAF50),
      routeName: '/ai/kpi_performance',
      category: 'strategic',
    ),
  ],

  // === القسم 2: تحليل الأسباب والجودة ⚙️ ===
  "Analyse des Causes et Qualité (Quality Tools)": [
    AnalyzerTool(
      title: "Ishikawa (Cause–Effect)",
      description: "Identification des causes profondes du problème (5M/Arête de poisson).",
      icon: Icons.device_hub_outlined,
      color: Color(0xFF03A9F4),
      routeName: '/ai/ishikawa',
      category: 'quality',
    ),
    AnalyzerTool(
      title: "5 Why Root-Cause Analyzer",
      description: "Atteindre l'origine du problème par des questions répétées.",
      icon: Icons.psychology_outlined,
      color: Color(0xFF673AB7),
      routeName: '/ai/five_why',
      category: 'quality',
    ),
    AnalyzerTool(
      title: "Pareto 80/20 Analyzer",
      description: "Concentrer les efforts sur les 20% des facteurs qui causent 80% des résultats.",
      icon: Icons.bar_chart,
      color: Color(0xFF00BCD4),
      routeName: '/ai/pareto',
      category: 'quality',
    ),
  ],

  // === القسم 3: تحليل العمليات والمخاطر 🛡️ ===
  "Analyse des Processus et des Risques (Process & Risk)": [
    AnalyzerTool(
      title: "AMDEC / FMEA AI",
      description: "Analyse des Modes de Défaillance, de leurs Effets et de leur Criticité (AMDEC).",
      icon: Icons.verified_user_outlined,
      color: Color(0xFF795548),
      routeName: '/ai/fmea',
      category: 'process',
    ),
    AnalyzerTool(
      title: "ABC / XYZ Stock Classifier",
      description: "Classification des stocks pour renforcer le contrôle et l'efficacité.",
      icon: Icons.inventory_2_outlined,
      color: Color(0xFFCDDC39),
      routeName: '/ai/stock_classifier',
      category: 'process',
    ),
    AnalyzerTool(
      title: "Lead Time Analyzer",
      description: "Mesure et amélioration du temps de cycle du processus/commande.",
      icon: Icons.schedule,
      color: Color(0xFFFF9800),
      routeName: '/ai/lead_time',
      category: 'process',
    ),
  ],
};

// ----------------------------------------------------------------------
// 🎨 الصفحة الرئيسية
// 🎨 Page Principale
// ----------------------------------------------------------------------
class SmartAIAnalyzer extends StatefulWidget {
  const SmartAIAnalyzer({super.key});

  @override
  State<SmartAIAnalyzer> createState() => _SmartAIAnalyzerState();
}

class _SmartAIAnalyzerState extends State<SmartAIAnalyzer>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  String _searchQuery = '';

  // ------------------------------------------------------------------
  // 🔑 API Key State
  // ------------------------------------------------------------------
  final TextEditingController _apiKeyController = TextEditingController();
  bool _isObscured = true;
  static const String _prefKey = 'gemini_api_key';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animationController.forward();
    _loadApiKey();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------
  // 💾 Charger la clé API depuis SharedPreferences
  // ------------------------------------------------------------------
  Future<void> _loadApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    final savedKey = prefs.getString(_prefKey) ?? '';
    if (savedKey.isNotEmpty) {
      setState(() {
        _apiKeyController.text = savedKey;
      });
    }
  }

  // ------------------------------------------------------------------
  // 💾 Sauvegarder la clé API dans SharedPreferences
  // ------------------------------------------------------------------
  Future<void> _saveApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, key);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        title: const Text(
          "Smart AI Analyzer",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        backgroundColor: const Color(0xFF000033),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Informations sur l\'application',
            onPressed: () => _showInfoDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔍 شريط البحث
          _buildSearchBar(),

          // 📜 المحتوى القابل للتمرير
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 📝 العنوان الرئيسي والوصف
                  _buildHeader(),
                  const Divider(height: 40, color: Colors.white24),

                  // 🏗️ بناء الأقسام والأدوات
                  ..._buildCategorizedTools(context),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showHelpDialog(context),
        backgroundColor: const Color(0xFF2196F3),
        icon: const Icon(Icons.help_outline),
        label: const Text('Aide'),
      ),
    );
  }

  // ----------------------------------------------------------------------
  // 🎯 شريط البحث
  // ----------------------------------------------------------------------
  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white24),
      ),
      child: TextField(
        onChanged: (value) {
          setState(() {
            _searchQuery = value.toLowerCase();
          });
        },
        style: const TextStyle(color: Colors.white),
        decoration: const InputDecoration(
          hintText: 'Rechercher un outil...',
          hintStyle: TextStyle(color: Colors.white54),
          prefixIcon: Icon(Icons.search, color: Colors.white54),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
      ),
    );
  }

  // ----------------------------------------------------------------------
  // 📋 العنوان الرئيسي — with Gemini API Key field on the right
  // ----------------------------------------------------------------------
  Widget _buildHeader() {
    return FadeTransition(
      opacity: _animationController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ─── Left: icon + text info ───────────────────────────
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2196F3).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.analytics_outlined,
                  color: Color(0xFF2196F3),
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Sélectionnez l'outil d'analyse",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "9 outils intelligents disponibles",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 20),

              // ─── Right: Gemini API Key input ──────────────────────
              _buildApiKeyField(),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            "Utilisez la puissance de l'IA pour appliquer efficacement les outils d'analyse commerciale et de qualité.",
            style: TextStyle(fontSize: 16, color: Colors.white70, height: 1.5),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------------
  // 🔑 Gemini API Key input widget
  // ----------------------------------------------------------------------
  Widget _buildApiKeyField() {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 200, maxWidth: 280),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Label
          Row(
            children: [
              const Icon(Icons.vpn_key_outlined, size: 13, color: Color(0xFF90CAF9)),
              const SizedBox(width: 5),
              Text(
                'Gemini API Key',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade200,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Input container
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _apiKeyController.text.isNotEmpty
                    ? const Color(0xFF2196F3).withOpacity(0.6)
                    : Colors.white.withOpacity(0.15),
                width: 1.2,
              ),
            ),
            child: TextField(
              controller: _apiKeyController,
              obscureText: _isObscured,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                letterSpacing: 1.2,
              ),
              onChanged: (value) {
                _saveApiKey(value);
                // Rebuild border color reactively
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'AIza••••••••••••••••',
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(0.25),
                  fontSize: 13,
                  letterSpacing: 0.5,
                ),
                prefixIcon: const Icon(
                  Icons.vpn_key_outlined,
                  color: Color(0xFF90CAF9),
                  size: 18,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isObscured ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: Colors.white38,
                    size: 18,
                  ),
                  tooltip: _isObscured ? 'Afficher la clé' : 'Masquer la clé',
                  onPressed: () {
                    setState(() {
                      _isObscured = !_isObscured;
                    });
                  },
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
            ),
          ),

          // Status indicator
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                _apiKeyController.text.isNotEmpty
                    ? Icons.check_circle_outline
                    : Icons.radio_button_unchecked,
                size: 11,
                color: _apiKeyController.text.isNotEmpty
                    ? Colors.greenAccent.shade400
                    : Colors.white24,
              ),
              const SizedBox(width: 4),
              Text(
                _apiKeyController.text.isNotEmpty
                    ? 'Clé configurée & sauvegardée'
                    : 'Clé non configurée',
                style: TextStyle(
                  fontSize: 10,
                  color: _apiKeyController.text.isNotEmpty
                      ? Colors.greenAccent.shade400
                      : Colors.white24,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------------
  // 🔨 دالة بناء الأقسام
  // ----------------------------------------------------------------------
  List<Widget> _buildCategorizedTools(BuildContext context) {
    List<Widget> sections = [];

    categorizedTools.forEach((sectionTitle, toolsList) {
      final filteredTools = toolsList.where((tool) {
        return tool.title.toLowerCase().contains(_searchQuery) ||
            tool.description.toLowerCase().contains(_searchQuery);
      }).toList();

      if (filteredTools.isEmpty && _searchQuery.isNotEmpty) return;

      sections.add(
        Padding(
          padding: const EdgeInsets.only(top: 20.0, bottom: 15.0),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFF2196F3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  sectionTitle,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${filteredTools.length} outil(s)',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

      sections.add(_buildToolsGrid(context, filteredTools));
      sections.add(const SizedBox(height: 20));
    });

    if (sections.isEmpty) {
      sections.add(
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.search_off, size: 64, color: Colors.white24),
              const SizedBox(height: 16),
              Text(
                'Aucun résultat pour la recherche de "$_searchQuery"',
                style: const TextStyle(color: Colors.white54, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return sections;
  }

  // ----------------------------------------------------------------------
  // 🏗️ شبكة الأدوات
  // ----------------------------------------------------------------------
  Widget _buildToolsGrid(BuildContext context, List<AnalyzerTool> toolsList) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 400.0,
        childAspectRatio: 3.5 / 2.5,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
      ),
      itemCount: toolsList.length,
      itemBuilder: (context, index) {
        return _buildToolCard(context, toolsList[index], index);
      },
    );
  }

  // ----------------------------------------------------------------------
  // 🃏 بطاقة الأداة
  // ----------------------------------------------------------------------
  Widget _buildToolCard(BuildContext context, AnalyzerTool tool, int index) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: tool.color.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _navigateToTool(context, tool),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white,
                    tool.color.withOpacity(0.05),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: tool.color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(tool.icon, size: 28, color: tool.color),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            tool.title,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: tool.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tool.description,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        height: 1.4,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: tool.color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tool.category.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: tool.color,
                            ),
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => _navigateToTool(context, tool),
                          icon: const Icon(Icons.arrow_forward, size: 16),
                          label: const Text(
                            "Démarrer",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: tool.color,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------------------
  // 🚀 دالة التنقل — passes apiKey to every screen
  // ----------------------------------------------------------------------
  void _navigateToTool(BuildContext context, AnalyzerTool tool) {
    final apiKey = _apiKeyController.text.trim();

    // Warn if key is empty
    if (apiKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Clé Gemini non configurée. Certaines fonctionnalités IA peuvent être indisponibles.',
                ),
              ),
            ],
          ),
          backgroundColor: Colors.orange.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 3),
        ),
      );
    }

    Widget? targetScreen;

    switch (tool.routeName) {
      case '/ai/swot':
        targetScreen = const SWOTAnalyzerScreen();
        break;
      case '/ai/risk_matrix':
        targetScreen = const RiskMatrixScreen();
        break;
      case '/ai/kpi_performance':
        targetScreen = const KPIPerformanceScreen();
        break;
      case '/ai/ishikawa':
        targetScreen = const IshikawaScreen();
        break;
      case '/ai/five_why':
        targetScreen = const FiveWhyScreen();
        break;
      case '/ai/pareto':
        targetScreen = const ParetoScreen();
        break;
      case '/ai/fmea':
        targetScreen = const FMEAScreen();
        break;
      case '/ai/stock_classifier':
        targetScreen = const StockClassifierScreen();
        break;
      case '/ai/lead_time':
        targetScreen = const LeadTimeAnalyzerScreen();
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Text("Page non disponible: ${tool.title}"),
              ],
            ),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
        return;
    }

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => targetScreen!,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;

          final tween = Tween(begin: begin, end: end).chain(
            CurveTween(curve: curve),
          );

          return SlideTransition(
            position: animation.drive(tween),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  // ----------------------------------------------------------------------
  // ℹ️ نافذة المعلومات
  // ----------------------------------------------------------------------
  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.info, color: Color(0xFF2196F3)),
            SizedBox(width: 12),
            Text('À propos de l\'application'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Smart AI Analyzer',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            SizedBox(height: 8),
            Text(
              "Une suite complète d'outils d'analyse alimentés par l'intelligence artificielle pour l'amélioration des affaires et de la qualité.",
              style: TextStyle(height: 1.5),
            ),
            SizedBox(height: 16),
            Text(
              '✓ 9 Outils d\'analyse professionnels\n'
                  '✓ Interface utilisateur simple\n'
                  '✓ Résultats instantanés et précis',
              style: TextStyle(height: 1.8),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('D\'accord'),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------------
  // ❓ نافذة المساعدة
  // ----------------------------------------------------------------------
  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.help, color: Color(0xFF2196F3)),
            SizedBox(width: 12),
            Text('Comment utiliser'),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '1. Configurer la clé Gemini',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('Entrez votre clé API Google Gemini dans le champ en haut à droite'),
              SizedBox(height: 12),
              Text(
                '2. Choisir l\'outil approprié',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('Cliquez sur la carte adaptée à votre besoin'),
              SizedBox(height: 12),
              Text(
                '3. Entrer les données',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('Remplissez les champs requis avec précision'),
              SizedBox(height: 12),
              Text(
                '4. Obtenir les résultats',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('Visualisez l\'analyse et les recommandations intelligentes'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('J\'ai compris'),
          ),
        ],
      ),
    );
  }
}