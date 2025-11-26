import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

void main() {
  runApp(const ComptabiliteScreen());
}

class ComptabiliteScreen extends StatelessWidget {
  const ComptabiliteScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion des Dépenses', // إِدارة المصاريف
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Cairo',
      ),
      home: const ExpenseHomePage(),
    );
  }
}

class ExpenseHomePage extends StatefulWidget {
  const ExpenseHomePage({Key? key}) : super(key: key);

  @override
  State<ExpenseHomePage> createState() => _ExpenseHomePageState();
}

class _ExpenseHomePageState extends State<ExpenseHomePage> {
  bool isDarkMode = false;
  String selectedPeriod = 'weekly';

  // ✅ Ajout des variables de recherche
  String searchCategory = 'all'; // Pour le filtrage par catégorie
  TextEditingController searchController = TextEditingController();

  // Les données d'exemple pour les budgets
  final List<Budget> budgets = [
    Budget(name: 'Nourriture', spent: 500, total: 1000, category: 'food'), // الطعام
    Budget(name: 'Divertissement', spent: 350, total: 500, category: 'entertainment'), // الترفيه
    Budget(name: 'Transport', spent: 320, total: 300, category: 'transportation'), // النقل
  ];

  // Les données d'exemple pour les dépenses
  final List<Expense> expenses = [
    Expense(date: '2025-03-01', category: 'Nourriture', amount: 120.00, categoryKey: 'food'), // الطعام
    Expense(date: '2025-02-28', category: 'Transport', amount: 45.00, categoryKey: 'transportation'), // النقل
    Expense(date: '2025-02-26', category: 'Divertissement', amount: 85.50, categoryKey: 'entertainment'), // الترفيه
    Expense(date: '2025-02-25', category: 'Nourriture', amount: 200.00, categoryKey: 'food'), // الطعام
    Expense(date: '2025-02-24', category: 'Services', amount: 150.00, categoryKey: 'utilities'), // المرافق
  ];

  // Forecast results (AR-like)
  List<ForecastPoint> forecastResults = [];

  // ✅ Fonction pour filtrer les dépenses par catégorie
  List<Expense> getFilteredExpenses() {
    if (searchCategory == 'all') {
      return expenses;
    }
    return expenses.where((expense) => expense.categoryKey == searchCategory).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // -----------------------------
  // AR(1)-like estimator (Simple et pratique en Dart)
  // -----------------------------

  /// Convertit les dépenses en une série quotidienne triée (valeur par jour)
  List<double> _buildDailySeries() {
    // Utiliser Map date -> somme des dépenses
    final Map<String, double> sums = {};
    for (var e in expenses) {
      sums[e.date] = (sums[e.date] ?? 0) + e.amount;
    }
    // Trier les dates par ordre croissant
    final dates = sums.keys.toList();
    dates.sort((a, b) => a.compareTo(b));
    return dates.map((d) => sums[d]!).toList();
  }

  /// Estime le coefficient AR(1) de manière simple
  double _estimateAR1Phi(List<double> series) {
    if (series.length < 2) return 0.0;
    final n = series.length - 1;
    double sumXY = 0.0;
    double sumX2 = 0.0;
    for (int t = 1; t < series.length; t++) {
      final x = series[t - 1];
      final y = series[t];
      sumXY += x * y;
      sumX2 += x * x;
    }
    if (sumX2 == 0) return 0.0;
    return sumXY / sumX2; // slope approx
  }

  /// Estime la constante c comme la moyenne des différences
  double _estimateConstant(List<double> series, double phi) {
    if (series.length < 2) return 0.0;
    double sum = 0.0;
    int count = 0;
    for (int t = 1; t < series.length; t++) {
      sum += (series[t] - phi * series[t - 1]);
      count++;
    }
    return count == 0 ? 0.0 : sum / count;
  }

  /// Fonction de prévision (steps = nombre de jours futurs)
  void generateForecast({int steps = 7}) {
    final series = _buildDailySeries();
    if (series.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pas assez de données pour la prévision')), // لا توجد بيانات كافية للتنبؤ
      );
      return;
    }

    final phi = _estimateAR1Phi(series);
    final c = _estimateConstant(series, phi);

    // Utiliser la dernière valeur comme point de départ
    double last = series.last;
    final List<ForecastPoint> preds = [];

    for (int i = 1; i <= steps; i++) {
      // x_{t+1} = c + phi * x_t
      final next = c + phi * last;
      final predictedDate = DateTime.now().add(Duration(days: i));
      preds.add(ForecastPoint(date: predictedDate, value: next < 0 ? 0 : next));
      last = next;
    }

    setState(() {
      forecastResults = preds;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Prévisions générées avec succès (Modèle AR(1) simplifié)')), // تم توليد التوقعات بنجاح
    );
  }

  // -----------------------------
  // Interface Utilisateur: Modification pour afficher les prévisions
  // -----------------------------

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl, // Maintenir la direction (RTL)
      child: Scaffold(
        backgroundColor: isDarkMode ? const Color(0xFF1F2937) : const Color(0xFFF3F4F6),
        appBar: AppBar(
          // ✅ Ajout du bouton de retour
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Retour au menu précédent')), // العودة إلى القائمة السابقة
              );
            },
            tooltip: 'Retour', // العودة
          ),
          title: const Text('Tableau de Bord des Dépenses Personnelles'), // لوحة إدارة المصاريف الشخصية
          backgroundColor: Colors.blue[600],
          elevation: 2,
          actions: [
            IconButton(
              icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
              onPressed: () {
                setState(() {
                  isDarkMode = !isDarkMode;
                });
              },
            ),
          ],
        ),
        body: Row(
          children: [
            // Sidebar pour les budgets
            Container(
              width: 280,
              color: isDarkMode ? const Color(0xFF111827) : Colors.white,
              child: _buildSidebar(),
            ),
            // Contenu principal
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTimeFilter(),
                    const SizedBox(height: 16),
                    _buildChartsSection(),
                    const SizedBox(height: 16),
                    _buildAddExpenseAndForecast(),
                    const SizedBox(height: 16),
                    // ✅ Ajout de la section de recherche
                    _buildSearchSection(),
                    const SizedBox(height: 16),
                    _buildRecentExpenses(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Budgets', // الميزانيات
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _showBudgetDialog,
            icon: const Icon(Icons.add),
            label: const Text('Ajouter un budget'), // إضافة ميزانية
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 45),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: budgets.length,
              itemBuilder: (context, index) {
                return _buildBudgetCard(budgets[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(Budget budget) {
    double percentage = (budget.spent / budget.total) * 100;
    Color progressColor;

    if (percentage < 70) {
      progressColor = Colors.green;
    } else if (percentage < 100) {
      progressColor = Colors.orange;
    } else {
      progressColor = Colors.red;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF374151) : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                budget.name,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              Text(
                '${budget.spent.toStringAsFixed(0)} / ${budget.total.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 12,
                  color: isDarkMode ? Colors.grey[300] : Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: budget.spent / budget.total,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeFilter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF374151) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Aperçu des Dépenses', // نظرة عامة على المصاريف
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildFilterButton('Hebdomadaire', 'weekly'), // أسبوعي
              const SizedBox(width: 8),
              _buildFilterButton('Mensuel', 'monthly'), // شهري
              const SizedBox(width: 8),
              _buildFilterButton('Annuel', 'yearly'), // سنوي
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String label, String period) {
    bool isSelected = selectedPeriod == period;
    return ElevatedButton(
      onPressed: () {
        setState(() {
          selectedPeriod = period;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.blue : Colors.grey[300],
        foregroundColor: isSelected ? Colors.white : Colors.grey[700],
        elevation: 0,
      ),
      child: Text(label),
    );
  }

  Widget _buildChartsSection() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildChartCard('Évolution des Dépenses', Icons.trending_up)), // تطور المصاريف
            const SizedBox(width: 16),
            Expanded(child: _buildChartCard('Comparaison des Catégories', Icons.bar_chart)), // مقارنة الفئات
          ],
        ),
        const SizedBox(height: 16),
        _buildChartCard('Répartition du Budget', Icons.pie_chart), // توزيع الميزانية
      ],
    );
  }

  Widget _buildChartCard(String title, IconData icon) {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF374151) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Center(
              child: Icon(
                icon,
                size: 80,
                color: Colors.blue.withOpacity(0.3),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddExpenseAndForecast() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildAddExpenseCard()),
        const SizedBox(width: 16),
        Expanded(child: _buildForecastCard()),
      ],
    );
  }

  Widget _buildAddExpenseCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF374151) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ajouter une Dépense', // إضافة مصروف
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Montant', // المبلغ
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            decoration: InputDecoration(
              labelText: 'Catégorie', // الفئة
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            items: const [
              DropdownMenuItem(value: 'food', child: Text('Nourriture')), // الطعام
              DropdownMenuItem(value: 'transportation', child: Text('Transport')), // النقل
              DropdownMenuItem(value: 'entertainment', child: Text('Divertissement')), // الترفيه
              DropdownMenuItem(value: 'utilities', child: Text('Services')), // المرافق
              DropdownMenuItem(value: 'shopping', child: Text('Achats')), // التسوق
              DropdownMenuItem(value: 'other', child: Text('Autre')), // أخرى
            ],
            onChanged: (value) {},
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              labelText: 'Date', // التاريخ
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              suffixIcon: const Icon(Icons.calendar_today),
            ),
            readOnly: true,
            onTap: () async {
              await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Dépense ajoutée avec succès !')), // تم إضافة المصروف بنجاح!
                    );
                  },
                  child: const Text('Ajouter'), // إضافة
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.upload_file),
                label: const Text('Importer CSV'), // استيراد CSV
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildForecastCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF374151) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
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
                'Prévisions des Dépenses Futures', // توقعات المصاريف المستقبلية
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => generateForecast(steps: 14),
                icon: const Icon(Icons.trending_up, size: 18),
                label: const Text('Générer les Prévisions'), // توليد التوقعات
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Si pas de prévisions, afficher le message, sinon afficher la liste
          forecastResults.isEmpty
              ? SizedBox(
            height: 160,
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.insert_chart,
                    size: 60,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Cliquez sur le bouton "Générer les Prévisions"\npour afficher les projections futures', // انقر على زر "توليد التوقعات"\nلعرض التوقعات المستقبلية
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          )
              : Column(
            children: forecastResults.map((f) {
              return ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text('${intl.DateFormat('yyyy-MM-dd').format(f.date)}'),
                trailing: Text(
                  f.value.toStringAsFixed(2),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ✅ Section de recherche nouvelle
  Widget _buildSearchSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF374151) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.search,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
              const SizedBox(width: 8),
              Text(
                'Recherche et Filtrage', // البحث والفلترة
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: searchCategory,
                  decoration: InputDecoration(
                    labelText: 'Filtrer par Catégorie', // فلترة حسب الفئة
                    prefixIcon: const Icon(Icons.filter_list),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: isDarkMode ? const Color(0xFF1F2937) : Colors.grey[50],
                  ),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Toutes les catégories')), // جميع الفئات
                    DropdownMenuItem(value: 'food', child: Text('Nourriture')), // الطعام
                    DropdownMenuItem(value: 'transportation', child: Text('Transport')), // النقل
                    DropdownMenuItem(value: 'entertainment', child: Text('Divertissement')), // الترفيه
                    DropdownMenuItem(value: 'utilities', child: Text('Services')), // المرافق
                    DropdownMenuItem(value: 'shopping', child: Text('Achats')), // التسوق
                    DropdownMenuItem(value: 'other', child: Text('Autre')), // أخرى
                  ],
                  onChanged: (value) {
                    setState(() {
                      searchCategory = value!;
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    searchCategory = 'all';
                  });
                },
                icon: const Icon(Icons.clear),
                label: const Text('Effacer le Filtre'), // مسح الفلتر
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                ),
              ),
            ],
          ),
          if (searchCategory != 'all') ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    '${getFilteredExpenses().length} dépenses trouvées dans la catégorie "${_getCategoryName(searchCategory)}"', // تم العثور على ${عدد} مصروف في فئة "${اسم الفئة}"
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ✅ Fonction utilitaire pour afficher le nom de la catégorie en français
  String _getCategoryName(String categoryKey) {
    final categories = {
      'food': 'Nourriture', // الطعام
      'transportation': 'Transport', // النقل
      'entertainment': 'Divertissement', // الترفيه
      'utilities': 'Services', // المرافق
      'shopping': 'Achats', // التسوق
      'other': 'Autre', // أخرى
    };
    return categories[categoryKey] ?? categoryKey;
  }

  Widget _buildRecentExpenses() {
    // ✅ Utilisation des dépenses filtrées
    List<Expense> filteredExpenses = getFilteredExpenses();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF374151) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dernières Dépenses', // أحدث المصاريف
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          // ✅ Afficher un message s'il n'y a pas de résultats
          if (filteredExpenses.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 60,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Aucune dépense dans cette catégorie', // لا توجد مصاريف في هذه الفئة
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Table(
              border: TableBorder.all(
                color: Colors.grey[300]!,
                borderRadius: BorderRadius.circular(8),
              ),
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(2),
                2: FlexColumnWidth(2),
                3: FlexColumnWidth(1.5),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                  ),
                  children: [
                    _buildTableHeader('Date'), // التاريخ
                    _buildTableHeader('Catégorie'), // الفئة
                    _buildTableHeader('Montant'), // المبلغ
                    _buildTableHeader('Actions'), // الإجراءات
                  ],
                ),
                ...filteredExpenses.map((expense) => _buildExpenseRow(expense)).toList(),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  TableRow _buildExpenseRow(Expense expense) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            expense.date,
            style: TextStyle(
              color: isDarkMode ? Colors.grey[300] : Colors.black87,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            expense.category,
            style: TextStyle(
              color: isDarkMode ? Colors.grey[300] : Colors.black87,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            expense.amount.toStringAsFixed(2),
            style: TextStyle(
              color: isDarkMode ? Colors.grey[300] : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.edit, size: 18),
                color: Colors.blue,
                onPressed: () {},
                tooltip: 'Modifier', // تعديل
              ),
              IconButton(
                icon: const Icon(Icons.delete, size: 18),
                color: Colors.red,
                onPressed: () {},
                tooltip: 'Supprimer', // حذف
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showBudgetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Définir un Budget'), // تعيين ميزانية
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Catégorie'), // الفئة
              items: const [
                DropdownMenuItem(value: 'food', child: Text('Nourriture')), // الطعام
                DropdownMenuItem(value: 'transportation', child: Text('Transport')), // النقل
                DropdownMenuItem(value: 'entertainment', child: Text('Divertissement')), // الترفيه
              ],
              onChanged: (value) {},
            ),
            const SizedBox(height: 12),
            TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Budget Mensuel'), // الميزانية الشهرية
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Période'), // الفترة
              items: const [
                DropdownMenuItem(value: 'weekly', child: Text('Hebdomadaire')), // أسبوعي
                DropdownMenuItem(value: 'monthly', child: Text('Mensuel')), // شهري
                DropdownMenuItem(value: 'yearly', child: Text('Annuel')), // سنوي
              ],
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'), // إلغاء
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Budget ajouté avec succès !')), // تم إضافة الميزانية بنجاح!
              );
            },
            child: const Text('Enregistrer'), // حفظ
          ),
        ],
      ),
    );
  }
}

// Models
class Budget {
  final String name;
  final double spent;
  final double total;
  final String category;

  Budget({
    required this.name,
    required this.spent,
    required this.total,
    required this.category,
  });
}

class Expense {
  final String date;
  final String category;
  final double amount;
  final String categoryKey;

  Expense({
    required this.date,
    required this.category,
    required this.amount,
    required this.categoryKey,
  });
}

class ForecastPoint {
  final DateTime date;
  final double value;
  ForecastPoint({required this.date, required this.value});
}