// lib/screens/quality/indicators_screen.dart
import 'package:flutter/material.dart';

class IndicatorsScreen extends StatefulWidget {
  const IndicatorsScreen({super.key});

  @override
  State<IndicatorsScreen> createState() => _IndicatorsScreenState();
}

class _IndicatorsScreenState extends State<IndicatorsScreen> {
  String selectedPeriod = 'شهري';
  final List<String> periods = ['يومي', 'أسبوعي', 'شهري', 'ربع سنوي', 'سنوي'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // العنوان الرئيسي
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "📊 مؤشرات الأداء الرئيسية (KPIs)",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      "متابعة شاملة لمؤشرات ISO 9001",
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF7F8C8D),
                      ),
                    ),
                  ],
                ),
                // أزرار التصدير
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('جاري تصدير PDF...'),
                            backgroundColor: Color(0xFFE74C3C),
                          ),
                        );
                      },
                      icon: const Icon(Icons.picture_as_pdf, size: 18),
                      label: const Text('PDF'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE74C3C),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('جاري تصدير Excel...'),
                            backgroundColor: Color(0xFF27AE60),
                          ),
                        );
                      },
                      icon: const Icon(Icons.table_chart, size: 18),
                      label: const Text('Excel'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF27AE60),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 25),

            // اختيار الفترة الزمنية
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.date_range, color: Color(0xFF3498DB), size: 22),
                      SizedBox(width: 10),
                      Text(
                        "اختر الفترة الزمنية:",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: periods.map((period) {
                      return ChoiceChip(
                        label: Text(period),
                        selected: selectedPeriod == period,
                        onSelected: (selected) {
                          setState(() {
                            selectedPeriod = period;
                          });
                        },
                        selectedColor: const Color(0xFF3498DB),
                        backgroundColor: Colors.grey[200],
                        labelStyle: TextStyle(
                          color: selectedPeriod == period
                              ? Colors.white
                              : const Color(0xFF2C3E50),
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // المؤشرات الرئيسية
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 15,
              crossAxisSpacing: 15,
              childAspectRatio: 1.3,
              children: [
                _buildIndicatorCard(
                  title: "معدل عودة العملاء",
                  subtitle: "Taux de retours clients",
                  value: "2.3%",
                  target: "< 3%",
                  icon: Icons.assignment_return_outlined,
                  color: const Color(0xFF27AE60),
                  trend: -0.5,
                  isGood: true,
                ),
                _buildIndicatorCard(
                  title: "العيوب لكل مليون",
                  subtitle: "DPMO (Six Sigma)",
                  value: "340",
                  target: "< 500",
                  icon: Icons.bug_report_outlined,
                  color: const Color(0xFFE74C3C),
                  trend: -15.0,
                  isGood: true,
                ),
                _buildIndicatorCard(
                  title: "وقت معالجة NC",
                  subtitle: "Lead Time",
                  value: "4.2 يوم",
                  target: "< 5 أيام",
                  icon: Icons.timer_outlined,
                  color: const Color(0xFFF39C12),
                  trend: -1.2,
                  isGood: true,
                ),
                _buildIndicatorCard(
                  title: "توافق الموردين",
                  subtitle: "Taux conformité fournisseur",
                  value: "96.8%",
                  target: "> 95%",
                  icon: Icons.verified_outlined,
                  color: const Color(0xFF9B59B6),
                  trend: 2.1,
                  isGood: true,
                ),
                _buildIndicatorCard(
                  title: "إغلاق التدقيق",
                  subtitle: "Audit Closure Rate",
                  value: "92%",
                  target: "> 90%",
                  icon: Icons.checklist_outlined,
                  color: const Color(0xFF3498DB),
                  trend: 5.0,
                  isGood: true,
                ),
                _buildIndicatorCard(
                  title: "التسليم في الموعد",
                  subtitle: "OTIF (On Time In Full)",
                  value: "89.5%",
                  target: "> 95%",
                  icon: Icons.local_shipping_outlined,
                  color: const Color(0xFF1ABC9C),
                  trend: 1.8,
                  isGood: false,
                ),
                _buildIndicatorCard(
                  title: "معدل الخردة",
                  subtitle: "Taux de rebuts / Scrap",
                  value: "1.8%",
                  target: "< 2%",
                  icon: Icons.delete_outline,
                  color: const Color(0xFFE67E22),
                  trend: -0.3,
                  isGood: true,
                ),
                _buildIndicatorCard(
                  title: "مستوى سيجما",
                  subtitle: "Six Sigma Level",
                  value: "4.2σ",
                  target: "> 4σ",
                  icon: Icons.show_chart,
                  color: const Color(0xFF34495E),
                  trend: 0.2,
                  isGood: true,
                ),
              ],
            ),
            const SizedBox(height: 30),

            // مخطط بياني لمعدل التوافق
            Container(
              height: 400,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "📈 تطور معدل التوافق",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                      Row(
                        children: [
                          _buildLegend(const Color(0xFF3498DB), "التوافق"),
                          const SizedBox(width: 15),
                          _buildLegend(const Color(0xFFE74C3C), "العيوب"),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.bar_chart,
                            size: 80,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 15),
                          Text(
                            "سيتم عرض مخطط بياني لمعدل التوافق هنا",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // تفاصيل المؤشرات
            const Text(
              "📋 تفاصيل المؤشرات",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 15),

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildTableHeader(),
                  _buildTableRow(
                    "Taux de retours clients",
                    "2.3%",
                    "< 3%",
                    true,
                  ),
                  _buildTableRow(
                    "DPMO (Six Sigma)",
                    "340",
                    "< 500",
                    true,
                  ),
                  _buildTableRow(
                    "Lead Time NC",
                    "4.2 يوم",
                    "< 5 أيام",
                    true,
                  ),
                  _buildTableRow(
                    "Taux conformité fournisseur",
                    "96.8%",
                    "> 95%",
                    true,
                  ),
                  _buildTableRow(
                    "Audit Closure Rate",
                    "92%",
                    "> 90%",
                    true,
                  ),
                  _buildTableRow(
                    "OTIF",
                    "89.5%",
                    "> 95%",
                    false,
                  ),
                  _buildTableRow(
                    "Taux de rebuts / Scrap",
                    "1.8%",
                    "< 2%",
                    true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // زر إنشاء Dashboard مخصص
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  _showCustomDashboardDialog(context);
                },
                icon: const Icon(Icons.dashboard_customize, size: 22),
                label: const Text(
                  "إنشاء Dashboard مخصص",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3498DB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicatorCard({
    required String title,
    required String subtitle,
    required String value,
    required String target,
    required IconData icon,
    required Color color,
    required double trend,
    required bool isGood,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 30),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isGood
                      ? const Color(0xFF27AE60).withOpacity(0.1)
                      : const Color(0xFFF39C12).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      isGood ? Icons.check_circle : Icons.warning,
                      color: isGood ? const Color(0xFF27AE60) : const Color(0xFFF39C12),
                      size: 14,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      "${trend.abs()}%",
                      style: TextStyle(
                        color: isGood ? const Color(0xFF27AE60) : const Color(0xFFF39C12),
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2C3E50),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF95A5A6),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                "الهدف: $target",
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF7F8C8D),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF7F8C8D),
          ),
        ),
      ],
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: const BoxDecoration(
        color: Color(0xFF34495E),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      child: const Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              "المؤشر",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              "القيمة",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              "الهدف",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildTableRow(
      String indicator,
      String value,
      String target,
      bool achieved,
      ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.shade200,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              indicator,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF2C3E50),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              target,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF7F8C8D),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Icon(
            achieved ? Icons.check_circle : Icons.warning,
            color: achieved
                ? const Color(0xFF27AE60)
                : const Color(0xFFF39C12),
            size: 20,
          ),
        ],
      ),
    );
  }

  void _showCustomDashboardDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        title: const Row(
          children: [
            Icon(Icons.dashboard_customize, color: Color(0xFF3498DB)),
            SizedBox(width: 10),
            Text("إنشاء Dashboard مخصص"),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "اختر المؤشرات التي تريد عرضها:",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 15),
              _buildCheckboxTile("معدل عودة العملاء", true),
              _buildCheckboxTile("DPMO", true),
              _buildCheckboxTile("Lead Time NC", false),
              _buildCheckboxTile("توافق الموردين", true),
              _buildCheckboxTile("Audit Closure Rate", false),
              _buildCheckboxTile("OTIF", true),
              _buildCheckboxTile("معدل الخردة", false),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("✅ تم إنشاء Dashboard المخصص بنجاح!"),
                  backgroundColor: Color(0xFF27AE60),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3498DB),
              foregroundColor: Colors.white,
            ),
            child: const Text("إنشاء"),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckboxTile(String title, bool value) {
    return CheckboxListTile(
      title: Text(
        title,
        style: const TextStyle(fontSize: 14),
      ),
      value: value,
      onChanged: (bool? newValue) {},
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
    );
  }
}